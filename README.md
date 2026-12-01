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

## 3. Cấu hình Supabase

Ứng dụng dùng Supabase Auth và Postgres khi cấu hình backend. Nếu chưa cấu hình, màn hình khởi động sẽ hướng dẫn và vẫn cho phép học offline; tài khoản offline không được giả lập.

1. Tạo một project Supabase.
2. Chạy các migration trong `supabase/migrations/` theo thứ tự bằng Supabase CLI (`supabase db push`). Nếu dùng SQL Editor, chạy lần lượt từng file migration chưa áp dụng. Migration `20261130023200_students_read_class_exams.sql` cấp quyền đọc bài thi cho học sinh thuộc lớp tương ứng qua RLS.
3. Nạp ngân hàng câu hỏi hiện có vào bảng server. Dùng service-role key chỉ trong shell quản trị, không đưa key này vào app, Git hoặc log:
   ```powershell
   $env:SUPABASE_URL = "https://<project-ref>.supabase.co"
   $env:SUPABASE_SERVICE_ROLE_KEY = "<service-role-key>"
   dart run scripts/seed_question_bank.dart
   Remove-Item Env:SUPABASE_SERVICE_ROLE_KEY
   ```
4. Chạy app với URL và **publishable/anon key** (được phép nằm trong client; quyền dữ liệu vẫn do RLS kiểm soát):
   ```powershell
   flutter run `
     --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co `
     --dart-define=SUPABASE_ANON_KEY=<publishable-or-anon-key>
   ```
5. Cấu hình xác nhận email/redirect trong Supabase Auth theo môi trường triển khai.

- Không có API key của nhà cung cấp AI trong ứng dụng Flutter. Câu trả lời offline chỉ dùng FAQ/cache đã lưu; không tìm thấy nội dung phù hợp thì app yêu cầu kết nối mạng.
- Supabase Edge Function `supabase/functions/ai-tutor/index.ts` gọi API tương thích OpenAI của [Vilao AI](https://vilao.ai/vi/docs/api-keys) cho câu hỏi văn bản và ảnh:
  - Thêm `VILAO_API_KEY` trong Supabase Edge Function Secrets; tùy chọn `VILAO_MODEL` mặc định là `gpt-4o`. Tên model phải khớp model/alias đã subscribe cho API key.
  - Mỗi API key Vilao cần subscribe ít nhất một model; để hỏi bằng ảnh, chọn model/subscription hỗ trợ vision.
  - Triển khai bằng `supabase functions deploy ai-tutor`, rồi chạy app với `--dart-define=AI_PROXY_URL=https://<project-ref>.supabase.co/functions/v1/ai-tutor`.
  - Function xác thực JWT, giới hạn 10 yêu cầu/phút qua Postgres và không gửi nội dung/ảnh đề thi đang hoạt động đến Vilao. Không lưu key trong repo hoặc Flutter.
- Các bảng chính gồm `profiles`, `classes`, `class_members`, `knowledge_sections`, `questions`, `question_answers`, `exams`, `exam_questions`, `exam_rooms`, `room_participants`, `attempts`, `attempt_answers` và `attempt_exit_events`. Quyền truy cập dữ liệu được thực thi bằng RLS và RPC; answer key không được đọc trực tiếp từ client.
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
- Cấu hình và lịch sử offline dùng `shared_preferences`:
  - `history_list`: lịch sử các lượt làm bài;
  - `wrong_question_codes`: danh sách số câu sai cần ôn;
  - `settings`: ngôn ngữ và cấu hình mặc định Thi thử.
- Khi đăng nhập có Supabase, hồ sơ, lớp, phòng thi và bài làm được lưu trên Postgres. Lịch sử cục bộ cũ không có user ID nên được giữ nguyên, không tự gán vào tài khoản mới.

## 7. Dùng AI

Thành viên 3 sử dụng GitHub Copilot SDK trong VS Code, Gemini và ChatGPT để phân tích codebase, viết nháp mã/tài liệu, tạo test, tìm lỗi và hỗ trợ CI/release.

Tất cả nội dung do AI hỗ trợ đã được thành viên đọc lại, chỉnh sửa và chạy thử trước khi nộp. Nhật ký minh bạch nằm tại [docs/ai/tv3.md](docs/ai/tv3.md).
