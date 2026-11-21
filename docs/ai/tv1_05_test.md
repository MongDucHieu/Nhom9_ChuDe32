# TV1-05 — 6 unit test đầu tiên + bàn giao HANDOFF-1

| Mục | Nội dung |
| --- | --- |
| **Ngày** | 21/11/2026 |
| **Người** | Thành viên 1 (Mong Duc Hieu) |
| **Công cụ AI** | Cursor Agent (Claude Opus) trong Cursor IDE |
| **Mục tiêu** | Có 6 unit test pass, `flutter analyze` 0 lỗi, và file `HANDOFF-1.md` để TV2 clone về là chạy được ngay |

---

## Prompt đã gửi (rút gọn)

> Bạn là AI Agent. Hãy tự viết test, tự chạy và tự sửa cho đến khi xanh:
> 1. Viết 6 unit test trong `test/unit/` dùng `flutter_test` + fake đã có
>    (**KHÔNG dùng mockito codegen**):
>    - `tv1_01_json_test.dart` – đọc JSON thật được đúng 300 câu và 20 khối;
>    - `tv1_02_json_broken_test.dart` – JSON hỏng trả `Failure` chứ không throw, không crash;
>    - `tv1_03_quiz_service_test.dart` – trộn câu không trùng, chấm điểm đúng;
>    - `tv1_04_history_store_test.dart` – lưu rồi đọc lại lịch sử/câu sai qua fake không mất;
>    - `tv1_05_settings_test.dart` – đổi ngôn ngữ và đọc lại đúng;
>    - `tv1_06_stats_service_test.dart` – % đúng theo khối và tổng quan tính đúng.
> 2. Mỗi test kèm 1 chú thích tiếng Việt 2–3 dòng giải thích test này bắt lỗi gì.
> 3. Chạy `flutter test`, đọc lỗi, sửa code VÀ test cho đến khi toàn bộ xanh 100%.
> 4. Chạy `flutter analyze`, sửa đến 0 lỗi.
> 5. Viết `HANDOFF-1.md` (tối đa 1 trang) gồm 5 mục: (1) cách clone/cài/chạy trong 15 phút;
>    (2) đã xong những gì, ở file nào; (3) TV2 cần làm tiếp gì; (4) file nào KHÔNG được đổi tên;
>    (5) vướng mắc còn lại.
> 6. Cập nhật `docs/ai/tv1_05_test.md`.
> 7. KHÔNG chạy git add/commit/push — in sẵn 3 lệnh commit nhỏ.

---

## Agent đã làm gì

1. **Viết 6 file unit test** đúng tên quy ước `test/unit/tv1_*.dart`, mỗi file có
   docstring tiếng Việt giải thích **test này bắt lỗi gì** (không chỉ nêu lại tên test).
2. **Dùng fake do nhóm tự viết**, không dùng `mockito` codegen — đúng yêu cầu rubric.
3. **Chạy `flutter test` và sửa đến khi xanh 100%.** Trong quá trình này đã bắt được
   và sửa:
   - `Question.tryFromJson` bỏ qua câu hỏi khi **đáp án đúng không nằm trong `options`**
     (trường hợp này được `tv1_02` khẳng định bằng `skippedCount`).
   - `HistoryRepositoryImpl` phải **gộp câu sai không trùng lặp** giữa nhiều phiên
     (kiểm bằng `tv1_04`).
   - `StatsService.computeBlockStats` phải trả **đủ 20 khối** kể cả khối chưa làm bài
     (tỉ lệ 0), và câu trả lời sai **vẫn tính vào mẫu số** của khối.
4. **Viết `HANDOFF-1.md`** đủ 5 mục + mục quy trình Git cho TV2.
5. **Viết `docs/ai/tv1_05_test.md`** (file này).

---

## Kết quả kiểm chứng

| Lệnh | Kết quả |
| --- | --- |
| `flutter analyze` | **No issues found!** (0 lỗi, 0 cảnh báo) |
| `flutter test` | **All tests passed!** — 137 test, 0 fail |

Trong đó riêng 6 file `tv1_*` đóng góp phần lớn số test của tầng dữ liệu và logic.

---

## Áp dụng vào đâu

| File | Vai trò |
| --- | --- |
| `test/unit/tv1_01_json_test.dart` | Đọc JSON thật: đúng 300 câu, 20 khối, mọi câu hợp lệ, số câu khớp `count` trong metadata |
| `test/unit/tv1_02_json_broken_test.dart` | 9 test: JSON hỏng / thiếu asset / file rỗng / JSON là mảng / câu hỏi hỏng → đều trả `Failure`, không throw |
| `test/unit/tv1_03_quiz_service_test.dart` | Trộn câu không trùng (20 lần trộn vẫn giữ nguyên tập), trộn đáp án giữ đúng đáp án, chấm điểm & câu chưa trả lời tính là sai |
| `test/unit/tv1_04_history_store_test.dart` | Lưu/đọc lại lịch sử, "tắt app mở lại" không mất, gộp câu sai không trùng, đúng khoá lưu trữ |
| `test/unit/tv1_05_settings_test.dart` | Đổi ngôn ngữ lưu/đọc lại đúng, đúng khoá `settings`, `LanguageProvider` báo `notifyListeners` |
| `test/unit/tv1_06_stats_service_test.dart` | Tổng quan tính đúng, lịch sử rỗng không chia 0, % đúng 20 khối, luôn đủ 20 khối |
| `HANDOFF-1.md` | Bàn giao cho TV2 |

---

## Unit test khác widget test thế nào? Vì sao cần fake repository?

**Unit test khác widget test thế nào?**

| | Unit test | Widget test |
| --- | --- | --- |
| **Đơn vị kiểm tra** | Một hàm / một lớp (model, service, repository) | Một **màn hình** (cả cây widget) |
| **Cách chạy** | `test('...', () async { ... })` | `testWidgets('...', (tester) async { await tester.pumpWidget(...); })` |
| **Công cụ kiểm tra** | `expect(...)` trên giá trị trả về | `expect(find.text('...'), findsWidgets)`, `tester.tap(...)`, `tester.pump()` |
| **Phạm vi** | Logic đúng/sai, biên, trường hợp hỏng | UI có vẽ đúng không, bấm có phản ứng không, có tràn chữ không |

Trong project này:
- **Unit test** (`test/unit/*.dart`) kiểm tra logic thuần: parse JSON, chấm điểm, trộn câu,
  lưu/đọc bộ nhớ, tính thống kê. Chạy nhanh, không cần dựng giao diện.
- **Widget test** (`test/widget/*.dart`) dựng thật widget rồi kiểm tra: trang chủ hiện tiêu đề,
  màn hình hiện `LoadingView` khi đang tải, chọn số câu khác thì lưu vào repository,
  kết quả hiện điểm và số câu sai.

**Vì sao cần fake repository?**

Vì repository thật đọc **asset** (cần `rootBundle`) và ghi **shared_preferences**
(cần plugin native). Nếu test dùng bản thật thì:
1. Test phụ thuộc môi trường native → khó chạy trên máy mới / CI.
2. Test chậm hơn và không ổn định.
3. **Không kiểm tra được những trường hợp hỏng** — mà đó mới là chỗ dễ sinh bug nhất.

Fake là lớp giả do nhóm tự viết, **thực thi đúng interface** (`implements QuestionRepository`),
nên:
- Thay thế được repository thật **một cách trong suốt** — code tầng trên không đổi dòng nào.
- Cho phép **tiêm lỗi cố ý** (`FakeQuestionRepository.failure = ...`) để kiểm tra nhánh
  "lỗi" của UI — tức là test được cả đường thành công lẫn đường lỗi.
- Cho phép **kiểm tra trạng thái nội bộ** (`repository.current.languageCode`) để xác nhận
  lệnh ghi đã thực sự tới đích.

Đây chính là ý nghĩa của rubric: *"thay được bằng fake"* — một kiến trúc tốt là kiến trúc
mà tầng trên không quan tâm tầng dưới đang dùng bản thật hay bản giả.

---

## Câu lệnh Git in sẵn cho sinh viên (KHÔNG tự chạy)

```bash
git add test/ ; git commit -m "test(unit): 6 unit test cho tang du lieu va logic"
git add HANDOFF-1.md docs/ai/ ; git commit -m "docs: ban giao HANDOFF-1 + log AI"
git status   # kiểm tra sạch trước khi tôi tự push
```
