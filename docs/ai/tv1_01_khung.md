# TV1-01 — Khởi tạo project + dựng khung 3 tầng

| Mục | Nội dung |
| --- | --- |
| **Ngày** | 21/11/2026 |
| **Người** | Thành viên 1 (Mong Duc Hieu) |
| **Công cụ AI** | Cursor Agent (Claude Opus) trong Cursor IDE, trên Windows + Flutter 3.47.7 / Dart 3.13.5 |
| **Mục tiêu** | Tạo project Flutter chạy được, dựng đủ cây thư mục 3 tầng (UI – Logic – Data) với file biên dịch được, copy bộ 300 câu JSON vào assets, `flutter analyze` = 0 lỗi |

---

## Prompt đã gửi (rút gọn)

> Bạn là AI Agent có quyền chạy lệnh và ghi file trong workspace. Hãy tự thực hiện toàn bộ
> nhiệm vụ sau, KHÔNG chỉ hướng dẫn tôi cách làm:
> 1. Kiểm tra môi trường `flutter --version` / `dart --version`.
> 2. `flutter create --org vn.phenikaa --project-name bilingual_quiz_app .` rồi `flutter pub get`.
> 3. `flutter pub add provider shared_preferences`.
> 4. Tạo đủ cây thư mục 3 tầng và viết code hoàn chỉnh cho toàn bộ file trong danh sách.
> 5. Copy `flutter_300_questions.json` vào `assets/data/` và khai báo assets trong `pubspec.yaml`.
> 6. `main.dart` dùng Provider + MaterialApp, `state_views.dart` có 3 widget dùng chung, nút ≥ 48dp.
> 7. Chạy `flutter analyze`, sửa đến khi "No issues found!".
> 8. Chạy `flutter test` để xác nhận test runner hoạt động.
> 9. Tạo `docs/ai/tv1_01_khung.md`.
> 10. KHÔNG chạy git add/commit/push — chỉ in sẵn lệnh cho sinh viên tự chạy.
> 11. Xuất bảng giải thích từng file (3–5 dòng tiếng Việt).

---

## Agent đã làm gì

1. **Kiểm tra môi trường** — xác nhận Flutter 3.47.7 stable, Dart 3.13.5 (đủ điều kiện).
2. **Khởi tạo project** — `flutter create --org vn.phenikaa --project-name bilingual_quiz_app .`
   sinh ra nền tảng Android/iOS/Web/Desktop và `pubspec.yaml` với `provider` + `shared_preferences`.
3. **Dựng cây thư mục 3 tầng** — tạo toàn bộ `lib/core`, `lib/data/{models,datasources,repositories}`,
   `lib/logic/{repositories,services,providers}`, `lib/ui/{screens,widgets,theme}`, `lib/l10n`,
   kèm `test/{unit,widget,helpers}` và `docs/ai/`.
4. **Copy dữ liệu** — sao chép `flutter_300_questions.json` (300 câu, 20 khối) vào
   `assets/data/flutter_300_questions.json` và khai báo trong `pubspec.yaml`.
5. **Viết `core/result.dart` + `core/app_error.dart`** — chuẩn hoá kết quả thành
   `Success`/`Failure` kèm `AppError` có `code` ổn định, để UI dịch đa ngôn ngữ được.
6. **Viết `ui/widgets/state_views.dart`** — 3 widget dùng chung `LoadingView`,
   `ErrorView` (message + onRetry), `EmptyView` (message + actionLabel + onAction),
   mọi nút cao tối thiểu 48dp theo `AppTheme.minButtonHeight`.
7. **Viết `ui/theme/app_theme.dart`** — Material 3, seed màu `#2962FF`, hằng số
   `minButtonHeight = 48`, `minTapTarget = 48`.
8. **Chạy `flutter analyze`** — sửa đến khi báo `No issues found!`.
9. **Chạy `flutter test`** — xác nhận test runner chạy được.

---

## Áp dụng vào đâu

| File | Vai trò |
| --- | --- |
| `pubspec.yaml` | Khai báo `provider`, `shared_preferences` và `assets:` → `assets/data/flutter_300_questions.json` |
| `lib/main.dart` | `WidgetsFlutterBinding.ensureInitialized()` + `runApp(const BilingualQuizApp())` |
| `lib/app.dart` | `MultiProvider` cấp 3 repository + `QuizService` + `StatsService` + `LanguageProvider`, `MaterialApp` có `AppStringsScope` |
| `lib/core/result.dart` | Kiểu `Result<T>` với `Success<T>` / `Failure<T>`, `valueOrNull`, `errorOrNull`, `map()` |
| `lib/core/app_error.dart` | `AppError` + `AppErrorType` (data / notFound / storage / network / unknown) |
| `lib/ui/widgets/state_views.dart` | 3 widget trạng thái dùng chung cho toàn app |
| `lib/ui/theme/app_theme.dart` | Theme sáng/tối + hằng số 48dp |
| `assets/data/flutter_300_questions.json` | Bộ 300 câu song ngữ |

---

## Các điểm thầy có thể hỏi vấn đáp

1. **Vì sao dùng `Result`/`Success`/`Failure` thay vì `try/catch` xuyên suốt?**
   → Vì thao tác đọc/ghi bộ nhớ và đọc JSON có thể hỏng bất cứ lúc nào. Trả về
   `Result` giúp **tầng UI biết chính xác** khi nào cần hiện màn hình Lỗi, mà
   không phải bắt exception ở khắp nơi. `Failure` mang `AppError` có `code` ổn định
   nên UI dịch được sang VI/EN.
2. **Vì sao nút bấm phải ≥ 48dp?**
   → Đây là tiêu chuẩn Material về kích thước vùng chạm tối thiểu, giúp bấm được
   dễ trên máy thật (ngón tay lớn hơn con trỏ chuột). Hằng số nằm ở
   `AppTheme.minButtonHeight` để dùng chung, không mỗi màn hình tự chế.
3. **Vì sao `flutter analyze` phải 0 lỗi?**
   → Đây là một trong 8 mục rubric ("Phân tích tĩnh sạch"). Ngoài ra nó là lưới an
   toàn: mọi lỗi kiểu dữ liệu, tên biến sai hay import thừa đều bị bắt trước khi
   chạy trên máy thật.
4. **Vì sao copy JSON vào `assets/` mà không đọc file ngoài?**
   → Vì `assets` được đóng gói cùng APK, nên app chạy offline 100% trên mọi máy
   mà không cần quyền truy cập bộ nhớ ngoài (không xin quyền nào).
