# Thành viên 2 - Nhật ký sử dụng trợ lý AI

**Ngày ghi:** 21/11/2026  
**Người phụ trách:** Nguyễn Danh Thắng - TV2  
**Công cụ AI:** GitHub Copilot SDK trong VS Code, Gemini, ChatGPT  
**Phạm vi:** Trang chủ, luyện tập, thi thử, câu sai và kiểm thử tự động

## 1. Vai trò và trách nhiệm

Thành viên 2 chịu trách nhiệm đọc, rà soát, chỉnh sửa, chạy thử và có thể giải thích các phần sau:

- Màn hình Home và điều hướng các luồng chính.
- Provider quản lý luyện tập, thi thử và câu sai.
- Thiết lập luyện tập, câu hỏi, đáp án và phản hồi đúng/sai.
- Đồng hồ thi thử, nộp bài, kết quả và lưu lịch sử.
- Danh sách câu sai và làm lại câu sai.
- Unit test và widget test của các luồng TV2.

## 2. AI đã hỗ trợ

GitHub Copilot SDK, Gemini và ChatGPT được sử dụng để:

- Phân tích codebase và đề xuất cấu trúc Provider.
- Viết bản nháp màn hình, widget và test.
- Gợi ý xử lý timer, trạng thái Loading/Error/Empty và câu sai.
- Hỗ trợ tìm lỗi sau khi chạy kiểm thử.
- Viết bản nháp tài liệu kỹ thuật.

AI không thay thế việc thành viên đọc code, kiểm tra API thực tế, chạy app/test hoặc chịu trách nhiệm cho kết quả.

## 3. Công việc đã thực hiện

### Trang chủ và Provider

- Hoàn thiện `HomeScreen` và điều hướng các luồng chính.
- Hoàn thiện `PracticeProvider`, `ExamProvider` và `WrongProvider`.
- Provider chỉ thay đổi state và gọi `notifyListeners()` theo sự kiện hoặc kết quả bất đồng bộ.
- Không đọc dữ liệu nặng trong `build()`.

### Luyện tập

- Hoàn thiện `PracticeSetupScreen` và `PracticeScreen`.
- Hiển thị câu hỏi từng câu, tiến trình, đáp án, giải thích và code.
- Hoàn thiện `QuestionCard` và `OptionTile`.
- Đáp án có phản hồi đúng/sai, Semantics và vùng chạm tối thiểu 48dp.
- Tự lưu câu sai khi trả lời sai và xóa câu sai khi trả lời đúng.

### Thi thử

- Hoàn thiện cấu hình thi thử, đếm giờ, nộp bài và kết quả.
- `ExamProvider`/timer dừng timer khi nộp bài, pause hoặc dispose.
- Tự nộp bài khi hết thời gian.
- Khi app chuyển sang nền, timer được tạm dừng và tiếp tục khi app quay lại.

### Làm lại câu sai

- Đọc danh sách câu sai qua repository.
- Tra cứu chi tiết câu hỏi từ `QuestionRepository`.
- Hiển thị Loading, Error, Empty hoặc danh sách câu đang ôn.
- Cập nhật danh sách câu sai theo kết quả trả lời lại.

## 4. Kiểm thử

Các unit test liên quan TV2:

- `test/unit/tv2_01_shuffle_test.dart`
- `test/unit/tv2_02_score_test.dart`
- `test/unit/tv2_03_filter_block_test.dart`
- `test/unit/tv2_04_timer_test.dart`
- `test/unit/tv2_05_wrong_list_test.dart`
- `test/unit/tv2_06_language_switch_test.dart`

Các widget test liên quan TV2:

- `test/widget/tv2_01_practice_flow_test.dart`
- `test/widget/tv2_02_exam_submit_test.dart`
- `test/widget/tv2_03_wrong_empty_test.dart`

Lệnh kiểm thử:

```powershell
flutter analyze
flutter test
```

Không ghi số test cố định trong nhật ký nếu kết quả chưa được chạy lại trên môi trường nộp bài.

## 5. Kiểm tra sau khi dùng AI

Thành viên đã rà soát:

- API và tên lớp/thực hiện trong codebase thực tế.
- Luồng timer được khởi tạo ngoài `build()` và được hủy đúng lúc.
- Câu sai được lưu/xóa qua repository.
- Widget test dùng dữ liệu giả khi cần.
- Kết quả build/test thực tế trước khi nộp.

## 6. Cam kết trách nhiệm

Nguyễn Danh Thắng chịu trách nhiệm:

- Hiểu và giải thích mọi dòng code TV2 mình nộp.
- Có thể trình bày luồng Provider, timer, lưu câu sai và điều hướng UI.
- Chỉ nộp mã đã đọc lại, chỉnh sửa nếu cần và chạy thử.
- Tái hiện test liên quan và giải thích kết quả.
