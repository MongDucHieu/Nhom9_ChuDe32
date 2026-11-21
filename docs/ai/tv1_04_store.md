# TV1-04 — Lưu trữ cục bộ: lịch sử, câu sai, cài đặt

| Mục | Nội dung |
| --- | --- |
| **Ngày** | 21/11/2026 |
| **Người** | Thành viên 1 (Mong Duc Hieu) |
| **Công cụ AI** | Cursor Agent (Claude Opus) trong Cursor IDE |
| **Mục tiêu** | Lưu được lịch sử làm bài + danh sách câu sai + cài đặt (ngôn ngữ, số câu, số phút thi) vào máy; tắt app mở lại không mất; mọi lỗi ghi/đọc đều bắt và trả lỗi thân thiện |

---

## Prompt đã gửi (rút gọn)

> Bạn là AI Agent. Hãy tự viết code hoàn chỉnh và tự chạy kiểm tra:
> 1. Đọc cấu trúc `lib/` hiện tại để nối tiếp đúng interface đã có.
> 2. Tạo `lib/data/datasources/local_store.dart`: đọc/ghi shared_preferences với các key rõ ràng —
>    `history_list` (danh sách `QuizResult`), `wrong_question_codes` (list mã câu `K..`),
>    `settings` (ngôn ngữ, `exam_question_count`, `exam_duration_minutes`).
>    Mọi hàm ghi có try/catch, lỗi trả `Failure` thân thiện.
> 3. Hoàn thiện interface + bản impl `history_repository` và `settings_repository`.
> 4. Thêm `FakeHistoryRepository`/`FakeSettingsRepository` vào `test/helpers/fakes.dart`.
> 5. Tạo `lib/logic/services/quiz_service.dart` hoàn chỉnh: shuffle câu không trùng, chấm điểm,
>    tính tổng, lọc câu theo mã khối, lấy câu sai từ kho.
>    Tạo `lib/logic/services/stats_service.dart` với khung: % đúng theo 20 khối, tổng quan.
> 6. `flutter analyze` 0 lỗi; `flutter test` xanh.
> 7. Tạo `docs/ai/tv1_04_store.md`, trong đó LIỆT KÊ BẢNG: tên key — dữ liệu lưu — kiểu dữ liệu.
> 8. KHÔNG chạy git add/commit/push.

---

## Agent đã làm gì

1. **Tách tầng lưu trữ thành 2 tầng** để test được mà không cần plugin native:
   - `lib/data/datasources/local_storage_backend.dart` — interface `LocalStorageBackend`
     (getString/setString/getBool/setBool/getInt/setInt/getStringList/setStringList/remove/clear)
     + bản hiện thực `InMemoryStorageBackend`.
   - `lib/data/datasources/local_store.dart` — lớp `LocalStore` bọc backend, mặc định dùng
     `SharedPreferencesAsync` của `shared_preferences`.
   → Nhờ vậy unit test tiêm `FakeLocalStore` (bộ nhớ `Map`) để mô phỏng
   "tắt app rồi mở lại" mà **không chạm vào máy thật**.
2. **Đặt rõ 3 khoá lưu trữ** (hằng số trong `LocalStore`):
   `historyKey = 'history_list'`, `wrongQuestionCodesKey = 'wrong_question_codes'`,
   `settingsKey = 'settings'`.
3. **Viết `HistoryRepositoryImpl`** — đọc/ghi lịch sử (giới hạn 100 phiên gần nhất để
   tránh phình to), **tự gộp câu sai của phiên mới** vào danh sách câu sai tích luỹ
   (không trùng lặp), xoá lịch sử / câu sai / xoá một câu sai riêng lẻ.
4. **Viết `SettingsRepositoryImpl`** — lưu cài đặt, đổi ngôn ngữ, đổi số câu / số phút
   thi (có **kiểm tra khoảng hợp lệ**: 1–300 câu, 1–180 phút, sai thì trả `Failure`),
   đặt lại cài đặt.
5. **Viết `QuizService`** — `buildPracticeSet`, `buildExamSet`, `buildBlockSet`,
   `buildMultiBlockSet`, `buildWrongRetrySet`, `shuffleQuestions` (không trùng),
   `shuffleOptions` (giữ nguyên đáp án đúng), `grade` (chấm điểm), `finalize` (chấm +
   lưu lịch sử), `markWrongQuestionResolved`.
6. **Viết `StatsService`** — `computeStats` (tổng quan), `computeBlockStats` (% đúng theo
   20 khối), `computeStatsWithBlocks` (gộp cả hai).
7. **Bọc try/catch mọi hàm ghi/đọc** trong repository, trả `Failure` với `AppError.storage`
   có thông điệp tiếng Việt thân thiện.

---

## BẢNG KHOÁ LƯU TRỮ (đưa vào README mục "Dữ liệu lưu ở đâu")

| Tên key | Dữ liệu lưu | Kiểu dữ liệu |
| --- | --- | --- |
| `history_list` | Danh sách kết quả các bài đã làm (mỗi phần tử là 1 `QuizResult`: id, timestamp, tổng số câu, số câu đúng, chế độ, thời gian, danh sách mã câu sai, bản đáp án đã chọn) | `String` (JSON array) |
| `wrong_question_codes` | Danh sách mã câu sai tích luỹ, ví dụ `["K01-002","K07-120"]` | `List<String>` |
| `settings` | Cấu hình ứng dụng: `languageCode` (ngôn ngữ), `showEnglish`, `showExplanations`, `shuffleOptions`, `examTimerEnabled`, `examQuestionCount` (số câu thi), `examDurationMinutes` (số phút thi) | `String` (JSON object) |
| *(không phải shared_preferences)* | Bộ 300 câu hỏi — nằm **trong chính file APK**, đóng gói ở `assets/data/flutter_300_questions.json` | file asset (read-only) |

---

## Áp dụng vào đâu

| File | Vai trò |
| --- | --- |
| `lib/data/datasources/local_storage_backend.dart` | Interface backend lưu trữ + bản in-memory |
| `lib/data/datasources/local_store.dart` | Lớp `LocalStore` bọc shared_preferences, định nghĩa 3 khoá |
| `lib/data/repositories/history_repository_impl.dart` | Lịch sử + câu sai tích luỹ |
| `lib/data/repositories/settings_repository_impl.dart` | Cài đặt (ngôn ngữ, số câu, số phút) |
| `lib/logic/services/quiz_service.dart` | Trộn câu, chấm điểm, lưu kết quả |
| `lib/logic/services/stats_service.dart` | Tổng quan + % đúng 20 khối |
| `test/helpers/fake_local_store.dart` | Fake backend in-memory cho test |

---

## Ba câu hỏi vấn đáp

**1. `shared_preferences` dùng cho dữ liệu gì?**
Cho dữ liệu **nhỏ, đơn giản, cần đọc nhanh**: lịch sử làm bài, danh sách mã câu sai,
và cài đặt. Tất cả đều serialize thành chuỗi JSON rồi ghi vào một file key-value
do hệ điều hành quản lý. Tổng dung lượng của app chỉ vài chục KB.

**2. Vì sao đủ cho quy mô app này?**
Vì app này chỉ cần lưu **3 loại dữ liệu nhỏ**: tối đa 100 phiên làm bài (mỗi phiên
~200 byte → ~20 KB), danh sách mã câu sai (vài trăm mã → ~3 KB), và 7 trường cài đặt
(< 1 KB). Tổng dưới 30 KB — rất nhỏ so với giới hạn hàng chục MB của cơ chế lưu trữ
key-value. Thêm nữa, phần lớn nội dung câu hỏi **không lưu ở đây** mà nằm sẵn trong
`assets/`.

**3. Khác gì với SQLite?**
SQLite là **cơ sở dữ liệu quan hệ đầy đủ**: có bảng, có index, có truy vấn SQL,
có transaction phức tạp, hỗ trợ dữ liệu lớn và nhiều người dùng cùng lúc. Cái giá
là phải thêm dependency, phải quản lý schema, phải viết câu lệnh SQL, và app phải
chờ thao tác mở cơ sở dữ liệu — nặng hơn nhiều so với nhu cầu hiện tại.
Với app chỉ lưu vài chục KB dữ liệu đơn giản, `shared_preferences` **đơn giản hơn,
nhẹ hơn, ít khái niệm hơn, dễ dispose, dễ test hơn** — đúng tiêu chí chọn công nghệ
của nhóm: "ít khái niệm nhất, dễ test, dễ giải thích".
