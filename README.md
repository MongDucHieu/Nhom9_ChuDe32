# Ôn tập trắc nghiệm song ngữ (Flutter)

Đồ án môn INT1449 – Lập trình di động, Chủ đề 32. Nhóm 9.
Kho mã nguồn: https://github.com/MongDucHieu/Nhom9_ChuDe32.git

## 1. Mục đích

Ứng dụng hỗ trợ ôn tập Flutter/Dart bằng ngân hàng 300 câu hỏi song ngữ Việt – Anh. Người dùng có thể luyện tập theo khối kiến thức, thi thử có đếm giờ, làm lại câu sai, xem thống kê 20 khối và lưu tiến độ cục bộ.

## 2. Cài đặt

1. Cài Flutter stable và Android Studio (kèm Android SDK), sau đó kiểm tra:
   `powershell
   flutter doctor
   `
2. Clone mã nguồn và đi vào thư mục dự án:
   `powershell
   git clone https://github.com/MongDucHieu/Nhom9_ChuDe32.git
   cd Nhom9_ChuDe32
   `
3. Cài dependency và chạy trên emulator hoặc điện thoại đã bật USB debugging:
   `powershell
   flutter pub get
   flutter run
   `

## 3. Cấu hình

- Dự án **không dùng khóa API**, không cần .env hay biến môi trường bắt buộc để chạy.
- ANDROID_HOME hoặc ANDROID_SDK_ROOT chỉ cần khi Flutter không tự nhận Android SDK.
- Khi build APK release, tạo ndroid/key.properties cục bộ trỏ tới keystore đặt ngoài repository. Không commit file này, .jks hoặc .keystore.

## 4. Cách chạy app

`powershell
flutter pub get
flutter devices
flutter run -d <device-id>
`

Build APK release:

`powershell
flutter build apk --release
`

File APK nằm tại uild/app/outputs/flutter-apk/app-release.apk. Hướng dẫn cài APK lên điện thoại nằm tại docs/build_release.md.

## 5. Kiểm thử và phân tích

`powershell
flutter analyze
flutter test
`

Kết quả chi tiết nằm tại docs/test_results.md. Bộ test hiện có 67 test gồm unit test, widget test và kiểm tra trợ năng.

## 6. Dữ liệu lưu ở đâu

- Ngân hàng câu hỏi JSON (chỉ đọc, đóng gói trong app): ssets/data/flutter_300_questions.json.
- Dữ liệu cục bộ trên máy, lưu bằng shared_preferences:
  - history_list: lịch sử các lượt làm bài;
  - wrong_question_codes: danh sách số thứ tự câu sai cần ôn;
  - settings: ngôn ngữ và cấu hình mặc định của Thi thử.

## 7. Dùng AI

Thành viên 2 sử dụng GitHub Copilot SDK trong VS Code, Gemini và ChatGPT để hỗ trợ phân tích codebase, viết nháp mã/tài liệu, tìm lỗi và đề xuất test. Thành viên 3 sử dụng cùng các công cụ này cho thống kê, cài đặt, trợ năng, CI và release.

Tất cả nội dung do AI hỗ trợ đã được thành viên đọc lại, chỉnh sửa và chạy thử trước khi nộp. Nhật ký nằm tại [docs/ai/tv2.md](docs/ai/tv2.md) và [docs/ai/tv3.md](docs/ai/tv3.md).

## 8. Link APK / Release

Link APK nộp bài: [điền link Release hoặc file APK sau khi nhóm build xong].
