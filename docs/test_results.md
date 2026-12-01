# Kết quả kiểm thử

| Tên test | Kiểm tra cái gì | Kết quả |
|---|---|---|
| `test/unit/exam_timer_test.dart` | Timer đếm ngược, pause/resume, callback hết giờ và dispose | PASS |
| `test/unit/i18n_test.dart` | Bảng chuỗi 3 ngôn ngữ và lưu/đọc LanguageProvider | PASS |
| `test/unit/providers_test.dart` | Luồng Provider Luyện tập, Thi thử và Làm lại câu sai | PASS |
| `test/unit/tv2_01_shuffle_test.dart` đến `tv2_06_language_switch_test.dart` | Trộn/chấm/lọc theo khối/timer/câu sai/đổi ngôn ngữ giữa bài | PASS |
| `test/unit/tv3_01_stats_service_test.dart` | Gom lịch sử theo 20 `question_range`, tổng quan và khối yếu | PASS |
| `test/unit/tv3_02_stats_provider_test.dart` | Empty/Error và xóa lịch sử hỏng của thống kê | PASS |
| `test/unit/tv3_03_settings_provider_test.dart` | Lưu mặc định Thi thử, reset lịch sử/câu sai/cài đặt | PASS |
| `test/widget/home_screen_states_test.dart` và `home_screen_test.dart` | Menu Trang chủ, i18n và 3 trạng thái UI | PASS |
| `test/widget/practice_screen_test.dart`, `practice_widgets_test.dart`, `tv2_01_practice_flow_test.dart` | Thiết lập/làm bài, OptionTile, phản hồi và giải thích | PASS |
| `test/widget/tv2_02_exam_submit_test.dart` | Luồng thi thử, nộp bài và kết quả | PASS |
| `test/widget/tv2_03_wrong_empty_test.dart`, `wrong_retry_screen_test.dart` | Empty/Loading/Error và ôn câu sai | PASS |
| `test/widget/tv3_04_accessibility_test.dart` | Nhãn semantics, tương phản màu và vùng chạm Android cho Home/Luyện tập | PASS |

## Tổng kết

- `flutter analyze`: **No issues found**.
- `flutter test`: **79 tests passed** sau khi bổ sung hai test trợ năng TV3.
- Hai test trợ năng chạy đúng theme `AppTheme.light` trong `MaterialApp`, không dùng theme giả.