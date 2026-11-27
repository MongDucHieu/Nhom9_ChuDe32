# Hướng dẫn cài APK release trên máy Android

## File cần cài

- APK release được tạo bằng `flutter build apk --release` tại `build/app/outputs/flutter-apk/app-release.apk` (khoảng 47.5 MB). Chưa có file APK trong repo; nhóm cần tự build trước khi nộp.
- Chép file APK sang điện thoại bằng USB, Drive, email hoặc ứng dụng nhắn tin nội bộ.

## Cài đặt

1. Trên điện thoại Android, mở **Cài đặt** → **Bảo mật/Quyền riêng tư** → **Cài ứng dụng không rõ nguồn gốc**.
2. Cho phép ứng dụng dùng để mở APK (ví dụ Files, Chrome hoặc Drive) được cài ứng dụng từ nguồn này.
3. Mở `app-release.apk`, chọn **Cài đặt / Install** và chờ hoàn tất.
4. Chọn **Mở / Open**, kiểm tra Trang chủ, Luyện tập, Thi thử, Thống kê và Cài đặt.
5. Sau khi cài xong có thể tắt lại quyền cài ứng dụng không rõ nguồn gốc nếu không còn cần dùng.

## Kiểm tra tối thiểu sau cài

- Đổi ngôn ngữ Việt / English / Song ngữ và đóng/mở lại app để kiểm tra lưu cài đặt.
- Làm một bài Luyện tập, nộp bài và mở Thống kê để kiểm tra lịch sử.
- Mở Thi thử để xác nhận số câu và số phút mặc định.

## Lưu ý bảo mật

- APK release đã được xác minh bằng `apksigner`: APK Signature Scheme v2 hợp lệ, certificate `CN=chude32`.
- APK release đã được ký bằng keystore riêng đặt ngoài repository.
- Không đưa file `.jks`, `.keystore`, `android/key.properties` hoặc mật khẩu ký APK vào Git hay thư mục nộp bài.