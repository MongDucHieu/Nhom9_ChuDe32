# Checklist 8 mục nộp bài

| # | Hạng mục | Trạng thái | Bằng chứng / việc còn thiếu |
|---|---|---|---|
| 1 | Mã nguồn Flutter | [x] | Có `lib/`, `test/`, `pubspec.yaml`. |
| 2 | README chạy trong 15 phút | [x] | `README.md` có cài đặt, chạy Android, test, lưu trữ và AI. |
| 3 | APK release | [ ] | Chưa có file APK trong repo. Chạy `flutter build apk --release` và kiểm tra file `build/app/outputs/flutter-apk/app-release.apk`. |
| 4 | Kiểm thử tự động | [x] | `flutter test` 67/67 pass; báo cáo `docs/test_results.md`. |
| 5 | CI và quét bảo mật | [x] | `.github/workflows/ci.yml`, `docs/ai/tv3_04_ci.md`. |
| 6 | Nhật ký AI và tài liệu kỹ thuật | [x] | `docs/ai/README.md`, log TV1/TV2/TV3, build/test docs. |
| 7 | Slide/báo cáo/phân công | [ ] | Cần hoàn thiện slide `.pptx` hoặc PDF từ `docs/presentation_outline.md`, và điền tên thật trong `docs/team_contributions.md`. |
| 8 | Video demo và phản hồi người dùng thật | [ ] | Cần quay video theo `docs/video_script.md`, cài APK trên máy thật và điền phản hồi thật vào `docs/user_feedback.md`. |

> Không tự đánh dấu hoàn thành mục 7–8 khi chưa có tệp slide/video và dữ liệu người thử thật.