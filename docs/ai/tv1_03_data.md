# TV1-03 — Tầng dữ liệu: đọc + kiểm lỗi an toàn 300 câu JSON

| Mục | Nội dung |
| --- | --- |
| **Ngày** | 21/11/2026 |
| **Người** | Thành viên 1 (Mong Duc Hieu) |
| **Công cụ AI** | Cursor Agent (Claude Opus) trong Cursor IDE |
| **Mục tiêu** | Đọc được đúng 300 câu từ assets, có repository thật + fake, JSON hỏng/thiếu field không làm app crash mà trả về lỗi thân thiện, widget 3 trạng thái dùng chung hoàn chỉnh |

---

## Prompt đã gửi (rút gọn)

> Bạn là AI Agent. Hãy tự viết code và tự kiểm tra trong workspace:
> 1. Đọc file `assets/data/flutter_300_questions.json` để xác định **CHÍNH XÁC cấu trúc thật**
>    (meta, levels, blocks, questions; mỗi câu có `vi_question`, `en_question`, `code`,
>    options A–D {vi, en}, `code_id`, `level`, `block`, `topic_vi`, `topic_en`, `answer`,
>    `answer_text_vi`, `explanation_vi`, `explanation_en`, `source`).
> 2. Tạo `lib/data/models/question.dart`: model `Question`, `QuestionOption`, `QuizResult`,
>    `BlockInfo` với `fromJson` xử lý null an toàn và hàm `toJson`.
> 3. Tạo `lib/data/datasources/question_local_datasource.dart`: đọc asset qua `rootBundle`,
>    decode JSON trong try/catch, JSON hỏng/thiếu field bắt buộc thì **BỎ QUA câu đó và ghi log**,
>    hỏng nặng thì trả `Failure` với thông điệp tiếng Việt thân thiện (KHÔNG throw lỗi thô ra UI).
> 4. Tạo interface `question_repository.dart` và bản impl `question_repository_impl.dart`.
> 5. Tạo fake trong `test/helpers/fakes.dart`: `FakeQuestionRepository` (3 câu giả),
>    `FakeHistoryRepository`, `FakeSettingsRepository`.
> 6. Hoàn thiện `lib/ui/widgets/state_views.dart` với nút hành động ≥ 48dp.
> 7. Sửa `home_screen.dart` gọi repository trong `initState` (**KHÔNG gọi trong `build()`**),
>    hiển thị đúng 3 trạng thái Loading / Error / Empty.
> 8. `flutter analyze` 0 lỗi; `flutter test` xanh.
> 9. Tạo `docs/ai/tv1_03_data.md`.

---

## Agent đã làm gì

1. **Đọc JSON thật** — xác nhận cấu trúc: `meta` (12 trường), `levels` (3 mục),
   `blocks` (20 khối, mỗi khối có `block`, `title_vi`, `title_en`, `count`, `question_range`),
   `questions` (300 mục, 19 trường mỗi câu).
2. **Viết model** — `QuestionOption` (nhãn A–D + nội dung VI/EN + cờ `en_is_translation`),
   `Question` (đầy đủ 19 trường + các getter `questionText()`, `explanation()`, `topic()`),
   `BlockInfo` (khối + `question_range`), `QuizResult` (kết quả 1 bài làm),
   `QuestionBank` (bộ câu hỏi + metadata + `skippedCount`).
   - `Question.tryFromJson()` là hàm then chốt: **trả `null` cho câu thiếu field bắt buộc**
     (`vi_question`, `en_question`, `code_id`, `answer`, `options` không rỗng, và đáp án
     đúng phải nằm trong danh sách lựa chọn).
3. **Viết data source** — đọc qua `rootBundle.loadString`, có **tham số `loader`** để unit
   test tiêm JSON hỏng mà không cần file thật; cache trong RAM (`_cache`);
   bắt riêng `FlutterError` (thiếu asset) và `FormatException` (JSON hỏng) trả về
   `Failure` với `code` ổn định (`question_asset_not_found`, `question_invalid_json`,
   `question_bank_empty`, ...).
4. **Viết repository thật + interface** — `loadQuestions`, `refreshQuestions`,
   `loadQuestionByCode`, `getQuestionByCode`, `getQuestionsByLevel`, `getRandomQuestions`,
   `searchQuestions`.
5. **Viết fake** — 3 fake lưu trong bộ nhớ, **thực thi đúng interface** nên thay thế
   được repository thật trong test.
6. **Sửa `home_screen.dart`** — nạp dữ liệu trong `initState()`, có `RefreshIndicator`,
   và hiển thị đúng 3 trạng thái `LoadingView` / `ErrorView` (có nút Thử lại) /
   `EmptyView`.

---

## Áp dụng vào đâu

| File | Vai trò |
| --- | --- |
| `lib/data/models/question.dart` | Model `Question`, `QuestionOption`, `BlockInfo`, `QuestionBank` |
| `lib/data/models/quiz_result.dart` | Model `QuizResult`, `AppSettings` |
| `lib/data/datasources/question_local_datasource.dart` | Đọc + kiểm lỗi an toàn JSON |
| `lib/logic/repositories/question_repository.dart` | Interface (hợp đồng) |
| `lib/data/repositories/question_repository_impl.dart` | Hiện thực đọc asset |
| `test/helpers/fakes.dart` | 3 fake repository lưu trong RAM |
| `lib/ui/widgets/state_views.dart` | 3 widget trạng thái dùng chung |
| `lib/ui/screens/home_screen.dart` | Hiển thị 3 trạng thái |

---

## Ba câu hỏi vấn đáp quan trọng

**1. Vì sao KHÔNG đọc file trong `build()`?**
`build()` được Flutter gọi **rất nhiều lần** — mỗi lần `setState`, mỗi lần cuộn,
mỗi lần xoay máy. Nếu đọc file trong đó thì: (a) app giật vì đọc file là thao tác
bất đồng bộ; (b) đọc lặp lại vô nghĩa; (c) dễ gây "setState called during build".
Chuẩn là đọc **một lần** trong `initState()` (hoặc trong Provider), lưu kết quả vào
biến trạng thái, rồi `build()` chỉ đọc biến — thuần túy "vẽ".

**2. Vì sao cần fake repository?**
Vì repository thật đọc **asset** và ghi **shared_preferences** — cần môi trường native
và file thật. Nếu test phụ thuộc vào điều đó thì: chạy chậm, không ổn định, và không
kiểm tra được những trường hợp hỏng (JSON hỏng, lưu trữ lỗi). Fake là lớp giả do
nhóm tự viết **thực thi đúng interface**, nên test chạy nhanh, xác định, và chính xác
đây là loại "thay được bằng fake" mà rubric yêu cầu.

**3. `Result`/`Success`/`Failure` dùng để làm gì?**
Đây là **kết quả trả về có kiểu** thay cho exception. Vì sao? Vì "đọc JSON hỏng"
hay "ghi bộ nhớ lỗi" là những tình huống **có thể xảy ra bình thường** (user gỡ
file, bộ nhớ đầy), không phải lỗi lập trình. Với `Result`:
- Tầng `data` trả `Failure(AppError(code: ...))` — **không throw thô ra UI**.
- Tầng `logic` xử lý và quyết định trả lại gì.
- Tầng `ui` chỉ cần `if (result.isFailure) showErrorView(...)` — không cần `try/catch`
  rải rác khắp màn hình.
Nhờ vậy **JSON hỏng không bao giờ làm app crash**, mà ra màn hình Lỗi thân thiện
kèm nút "Thử lại" — đúng rubric mục "Dữ liệu & lỗi".
