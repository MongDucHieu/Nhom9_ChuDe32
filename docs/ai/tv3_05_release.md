# TV3.05 — Release APK

**Ngày:** 22/11/2026  
**Người:** Thành viên 3 / AI Agent  
**Công cụ AI:** AI Agent  
**Mục tiêu:** Chuẩn bị Android toolchain, ký và build APK release  
**Agent đã làm gì:** Cài command-line tools, tạo keystore ngoài repo, cấu hình Gradle, build/copy/verify APK  
**Áp dụng vào đâu:** cấu hình Android, `D:\bansubai\app-release-chude32.apk`, tài liệu release  

---

## Ký release

- Keystore release tạo riêng tại `C:\keys\chude32.jks`, nằm ngoài repository.
- `android/key.properties` chỉ giữ đường dẫn, alias và mật khẩu ở máy phát triển; file này bị ignore bởi `android/.gitignore` và `.gitignore` gốc.
- `android/app/build.gradle.kts` đọc properties và dùng signing config `release` cho `buildTypes.release`.

## Khả năng build

- Android Command-line Tools đã được cài vào Android SDK và các license đã được chấp nhận.
- Trong quá trình build, Flutter yêu cầu Android Gradle Plugin tối thiểu 9.1.1; cấu hình plugin được nâng từ 9.1.0 lên 9.1.1.
- Build release hoàn tất: `build/app/outputs/flutter-apk/app-release.apk` (47.5 MB), sau đó copy đến `D:\\bansubai\\app-release-chude32.apk`; chỉ APK được đưa vào thư mục nộp bài.
- `apksigner verify --verbose --print-certs` xác nhận APK dùng Signature Scheme v2, một signer, certificate `CN=chude32`, RSA 2048-bit.

## Kiểm chứng thiết bị

- `adb devices` không trả về máy thật nào ở thời điểm build; do đó APK chưa được cài/chạy trên máy thật hoặc emulator trong phiên này.
- Bước còn lại cho TV3: kết nối điện thoại bật USB debugging hoặc khởi động AVD `Medium_Phone`, rồi cài `D:\\bansubai\\app-release-chude32.apk` bằng `adb install -r` và mở app để kiểm chứng thủ công.

## Tài liệu bàn giao

- `docs/build_release.md`: cài APK lên điện thoại thật và kiểm tra nhanh sau cài.
- `docs/user_feedback.md`: biểu mẫu phản hồi thật; không bịa nội dung khi chưa phỏng vấn người dùng.