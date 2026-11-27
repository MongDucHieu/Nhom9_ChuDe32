# Kết quả kiểm thử

Thời điểm chạy: 27/11/2026, trên Windows, Flutter stable (lệnh lutter analyze và lutter test).

## Kết quả tổng

- lutter analyze: **No issues found** (0 lỗi, 0 cảnh báo).
- lutter test: **68 test, tất cả PASS** (All tests passed!).

## Nhóm test chính

| Nhóm | File tiêu biểu | Kiểm tra gì |
|---|---|---|
| Unit – Provider | 	est/unit/providers_test.dart, 	est/unit/wrong_repository_test.dart, 	est/unit/tv2_05_wrong_list_test.dart | Luyện tập, Thi thử, Làm lại câu sai; tự lưu/xóa câu sai khi chọn đáp án |
| Unit – Timer Thi thử | 	est/unit/tv2_04_timer_test.dart | Hết giờ tự nộp bài; pause/resume đếm giờ trong ExamProvider |
| Unit – Quiz, chấm điểm, lọc | 	est/unit/tv2_01_shuffle_test.dart đến 	v2_03_filter_block_test.dart, quiz_service_test.dart | Trộn đề, chấm điểm, lọc theo khối |
| Unit – Thống kê, Cài đặt, i18n | 	est/unit/tv3_01_stats_service_test.dart, 	v3_02_stats_provider_test.dart, 	v3_03_settings_provider_test.dart, i18n_test.dart | Thống kê 20 khối, xóa dữ liệu, chuyển ngôn ngứ |
| Widget | 	est/widget/wrong_retry_screen_test.dart, 	v2_03_wrong_empty_test.dart, 	v2_01_practice_flow_test.dart, 	v2_02_exam_submit_test.dart, home_screen*_test.dart, practice_*_test.dart | Trạng thái Loading/Empty/Error, luồng luyện tập và thi thử |
| Trợ năng | 	est/widget/tv3_04_accessibility_test.dart | Nhãn semantics, vùng chạm tối thiểu |
| Cài đặt | 	est/widget/tv3_05_settings_test.dart | Đủ 3 lựa chọn ngôn ngỮf, không che hiệu ứng ink splash |

## Thay đổi liên quan đến test trong đợt sửa này

- Xóa 	est/unit/exam_timer_test.dart cùng lib/logic/services/exam_timer.dart, vì ExamTimer không được dùng trong app. Timer thật nằm trong ExamProvider.
- Viết lại 	est/unit/tv2_04_timer_test.dart để kiểm tra trực tiếp ExamProvider.
- Cập nhật các test WrongProvider và widget WrongRetryScreen để truyền WrongRepository giả.
