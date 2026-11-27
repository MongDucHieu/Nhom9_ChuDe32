# Thành viên 3 - Nhật ký sử dụng trợ lý AI

**Ngày ghi:** 22/11/2026  
**Người phụ trách:** Nguyễn Trọng Đạt - TV3  
**Công cụ AI:** GitHub Copilot SDK trong VS Code, Gemini, ChatGPT  
**Phạm vi:** Thống kê, cài đặt, kiểm thử, trợ năng, CI và release

## 1. Vai trò và trách nhiệm

Thành viên 3 chịu trách nhiệm đọc, rà soát, chỉnh sửa, chạy thử và có thể giải thích các phần sau:

- Tính toán thống kê từ lịch sử 20 khối.
- Cài đặt ngôn ngữ, mặc định thi thử và dữ liệu cục bộ.
- Unit test, widget test và kiểm tra trợ năng.
- GitHub Actions và kiểm tra không lộ bí mật.
- Cấu hình ký, build và kiểm tra APK release.

## 2. AI đã hỗ trợ

GitHub Copilot SDK, Gemini và ChatGPT được sử dụng để:

- Phân tích codebase và đề xuất cấu trúc thống kê/cài đặt.
- Viết bản nháp Provider, màn hình và test.
- Hỗ trợ xử lý CI, quét bảo mật và build release.
- Viết bản nháp tài liệu kiểm thử và hướng dẫn release.
- Gợi ý cách kiểm tra lỗi sau khi chạy analyzer/test/build.

AI không thay thế việc thành viên đọc code, xác minh dữ liệu, chạy lệnh, kiểm tra kết quả trên máy hoặc chịu trách nhiệm cho phần nộp.

## 3. Thống kê theo 20 khối

Các file chính:

- `lib/logic/services/stats_service.dart`
- `lib/logic/providers/stats_provider.dart`
- `lib/ui/screens/stats_screen.dart`
- `test/unit/tv3_01_stats_service_test.dart`
- `test/unit/tv3_02_stats_provider_test.dart`

Đã hoàn thiện:

- Tổng số bài, tổng câu đã làm và điểm trung bình.
- Tính số câu đúng/sai trong từng khối từ lịch sử làm bài.
- Hiển thị khối chưa làm bằng `—`; thanh tiến trình có màu theo mức độ đạt.
- Gợi ý khối cần ôn dựa trên độ chính xác thấp nhất.
- Loading, Empty và Error cùng các lối ra rõ ràng.

Công thức điểm trung bình là trung bình `correct * 10 / total` của từng lượt. Tỷ lệ đúng khối là số câu đúng thuộc khối chia cho số câu đã làm thuộc khối.

AI hỗ trợ viết nháp service/provider/UI và test. Thành viên đã rà soát công thức, tra range câu hỏi theo JSON 20 khối, kiểm tra trạng thái rỗng/lỗi và chạy lại test.

## 4. Cài đặt và dữ liệu cục bộ

Các file chính:

- `lib/logic/providers/settings_provider.dart`
- `lib/ui/screens/settings_screen.dart`
- `lib/data/datasources/local_store.dart`
- `lib/ui/screens/exam_screen.dart`

Đã hoàn thiện:

- Chuyển ngôn ngữ Tiếng Việt, English hoặc Song ngữ.
- Lưu số câu và thời gian mặc định của Thi thử.
- Đếm lịch sử, câu sai và trạng thái cài đặt.
- Xác nhận bằng dialog trước khi xóa lịch sử, câu sai hoặc reset.
- UI Loading/Error và vùng chạm lớn, bố cục cuộn được.

Các key storage thực tế gồm `history_list`, `wrong_question_codes` và `settings`. Ngân hàng câu hỏi chỉ đọc tại `assets/data/flutter_300_questions.json`.

AI hỗ trợ đề xuất luồng provider và dialog. Thành viên đã đối chiếu storage key thực tế, kiểm tra fallback dữ liệu cũ, ghi mặc định Thi thử và chạy test reset/cài đặt.

## 5. Kiểm thử và trợ năng

Các file chính:

- `test/unit/tv3_01_stats_service_test.dart`
- `test/unit/tv3_02_stats_provider_test.dart`
- `test/unit/tv3_03_settings_provider_test.dart`
- `test/widget/tv3_04_accessibility_test.dart`
- `test/widget/tv3_05_settings_test.dart`

Đã hoàn thiện:

- Test thống kê, lọc khối, reset và lưu cài đặt.
- Test đổi ngôn ngữ và trạng thái màn Cài đặt.
- Test `labeledTapTargetGuideline`, `androidTapTargetGuideline` và `textContrastGuideline`.
- Kiểm tra control có nhãn, vùng chạm tối thiểu 48dp và độ tương phản chữ.

AI hỗ trợ lập danh sách test và viết nháp test. Thành viên đã kiểm tra test chạy thật, fixture bám API thực tế và kết quả analyzer/test được ghi đầy đủ.

## 6. CI và bảo mật

Các file chính:

- `.github/workflows/ci.yml`
- `.gitignore`
- `docs/test_results.md`

CI chạy trên `ubuntu-latest` cho mọi `push` và `pull_request`, dùng Flutter `stable`, sau đó chạy:

```powershell
flutter pub get
flutter analyze
flutter test
```

Đã bổ sung ignore cho `.dart_tool/`, `build/`, `.idea/`, `.env`, `android/key.properties`, `*.jks`, `*.keystore` và các file tương tự.

Đã quét working tree và lịch sử Git theo các từ khóa bí mật như `api_key`, `secret`, `password`, `token`, `bearer`, `AIza` và `sk-`. Các chuỗi khớp trong asset câu hỏi hoặc lịch sử patch chỉ là placeholder minh họa hoặc dữ liệu học thuật, không phải credential thật.

Không commit keystore, key properties, API key hoặc khóa ký vào repository.

## 7. Release APK

Các file/tài liệu liên quan:

- Cấu hình Android trong `android/app/build.gradle.kts`
- `docs/build_release.md`
- `docs/user_feedback.md`
- APK build tại `build/app/outputs/flutter-apk/app-release.apk`

Đã thực hiện:

- Tạo keystore release ngoài repository.
- Cấu hình Gradle đọc `android/key.properties`.
- Chấp nhận Android SDK licenses.
- Nâng Android Gradle Plugin lên 9.1.1 khi build yêu cầu.
- Build APK release và kiểm tra bằng `apksigner`.

`apksigner verify --verbose --print-certs` xác nhận APK có một signer, RSA 2048-bit và sử dụng Signature Scheme v2.

Trong phiên build không phát hiện thiết bị Android hoặc emulator, nên chưa xác nhận cài/chạy APK trên thiết bị thật. Chỉ ghi kết quả đã kiểm tra thực tế và không mô tả đã chạy trên điện thoại khi chưa có bằng chứng.

## 8. Kiểm tra sau thay đổi

Lệnh bắt buộc:

```powershell
flutter analyze
flutter test
flutter build apk --release
```

Kết quả kiểm thử được ghi tại [test_results.md](../test_results.md). Hướng dẫn build được ghi tại [build_release.md](../build_release.md).

## 9. Cam kết trách nhiệm

Nguyễn Trọng Đạt chịu trách nhiệm:

- Hiểu và giải thích mọi dòng code TV3 mình nộp.
- Có thể trình bày công thức thống kê, lưu cài đặt, CI, trợ năng và quy trình release.
- Chỉ nộp mã đã đọc lại, chỉnh sửa nếu cần và chạy/kiểm tra thực tế.
- Tái hiện test và lệnh build liên quan khi được hỏi.
- Không mô tả APK đã chạy trên thiết bị khi chưa kiểm chứng.
