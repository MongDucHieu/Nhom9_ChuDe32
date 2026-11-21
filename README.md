# Trắc nghiệm Flutter song ngữ

## 1. Mục đích

Ứng dụng hỗ trợ ôn tập Flutter/Dart bằng ngân hàng 300 câu song ngữ. Người dùng có thể luyện tập theo khối, thi thử có đếm giờ, làm lại câu sai, xem thống kê 20 khối và lưu tiến độ cục bộ.

## 2. Cài đặt trong 15 phút

1. Cài Flutter stable và Android Studio/Android SDK, sau đó kiểm tra:
   ```powershell
   flutter doctor
   ```
2. Clone mã nguồn và đi vào thư mục dự án:
   ```powershell
   git clone <URL_REPOSITORY> bilingual_quiz_app
   cd bilingual_quiz_app
   ```
3. Cài dependency và chạy trên Android emulator hoặc điện thoại đã bật USB debugging:
   ```powershell
   flutter pub get
   flutter run
   ```

## 3. Cấu hình

- Dự án **không dùng khóa API**, không cần `.env` hay biến môi trường bắt buộc để chạy ứng dụng.
- `ANDROID_HOME` và `ANDROID_SDK_ROOT` chỉ cần khi máy chưa được Android Studio/Flutter tự nhận diện.
- Khi tạo APK release, dùng `android/key.properties` cục bộ trỏ tới keystore ngoài repository; không commit file này, `.jks` hoặc `.keystore`.

## 4. Cách chạy app

```powershell
flutter pub get
flutter devices
flutter run -d <device-id>
```

APK release đã build trong môi trường bàn giao: `D:\bansubai\app-release-chude32.apk`. Hướng dẫn cài máy thật nằm tại `docs/build_release.md`.

## 5. Kiểm thử và phân tích

```powershell
flutter analyze
flutter test
```

Kết quả chi tiết ở `docs/test_results.md`. Suite hiện có 79 test gồm unit, widget và kiểm tra trợ năng.

## 6. Dữ liệu lưu ở đâu

- Ngân hàng câu hỏi JSON: `assets/data/flutter_300_questions.json`.
- Dữ liệu cục bộ dùng `shared_preferences`:
  - `history_list`: lịch sử các lượt làm bài;
  - `wrong_question_codes`: danh sách số câu sai cần ôn;
  - `settings`: ngôn ngữ và cấu hình mặc định Thi thử.

## 7. Dùng AI

AI Agent được dùng để đọc codebase, phân tích kiến trúc, triển khai Statistics/Cài đặt/CI/release, tạo test và chạy kiểm tra chất lượng. AI chỉ hỗ trợ kỹ thuật; nội dung dữ liệu, quyết định nghiệp vụ và kiểm thử người dùng phải được nhóm rà soát. Nhật ký theo giai đoạn nằm tại `docs/ai/`.
