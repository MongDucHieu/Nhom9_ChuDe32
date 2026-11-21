# TV1 – Khung dự án Flutter Quizizz (Ôn tập trắc nghiệm song ngữ)

## 1. Thông tin

| Mục | Nội dung |
| --- | --- |
| Ngày thực hiện | 21/11/2026 |
| Người thực hiện | AI Agent (Cursor) |
| Nhóm / nhánh | `B24DCCC117_MongDucHieu` |
| Repository | https://github.com/MongDucHieu/Nhom9_ChuDe32.git |
| Tên package | `bilingual_quiz_app` |
| Tổ chức | `vn.phenikaa` |
| Môi trường | Flutter 3.47.7 (stable) · Dart 3.13.5 · Windows x64 |

## 2. Công cụ AI đã dùng

- **Cursor IDE – Agent Mode**: trình soạn thảo AI hỗ trợ đọc/ghi file, chạy lệnh
  terminal (`flutter create`, `flutter pub get`, `flutter pub add`, `flutter analyze`,
  `flutter test`, `flutter build web`) và sửa lỗi tĩnh theo vòng lặp.
- **Mô hình ngôn ngữ**: Claude Opus (bộ nhớ dài hạn trong Cursor).
- **Công cụ dòng lệnh phụ trợ**: `dart analyze` (kiểm tra nhanh cú pháp),
  `python` (đọc/kiểm tra cấu trúc JSON bộ 300 câu hỏi).

## 3. Prompt đã gửi (rút gọn)

> Bạn là AI Agent có quyền chạy lệnh và ghi file trong workspace. Tôi đang muốn làm một
> app ôn tập trắc nghiệm song ngữ tên là Flutter Quizizz. Hãy tự thực hiện toàn bộ nhiệm vụ
> sau, KHÔNG chỉ hướng dẫn tôi cách làm:
>
> 1. Kiểm tra môi trường: chạy `flutter --version` và `dart --version`. Nếu thiếu, dừng lại và báo tôi cài gì.
> 2. Tạo project: `flutter create --org vn.phenikaa --project-name bilingual_quiz_app .` rồi `flutter pub get`.
> 3. Chạy `flutter pub add provider shared_preferences`.
> 4. Tạo đủ cây thư mục 3 tầng và viết code hoàn chỉnh cho các file: `lib/main.dart`,
>    `lib/app.dart`, `lib/l10n/app_strings.dart`, `lib/core/result.dart`, `lib/core/app_error.dart`,
>    `lib/data/models/question.dart`, `lib/data/models/quiz_result.dart`,
>    `lib/data/datasources/question_local_datasource.dart`, `lib/data/datasources/local_store.dart`,
>    `lib/data/repositories/{question,history,settings}_repository_impl.dart`,
>    `lib/logic/repositories/{question,history,settings}_repository.dart`,
>    `lib/logic/services/{quiz,stats}_service.dart`,
>    `lib/ui/screens/{home,practice,exam,result,wrong_retry,stats,settings}_screen.dart`,
>    `lib/ui/widgets/{state_views,question_card,option_tile}.dart`, `lib/ui/theme/app_theme.dart`,
>    `test/helpers/fakes.dart`, `test/unit/`, `test/widget/`, `docs/ai/`, `.github/workflows/`.
>    Với các file logic chưa làm ở prompt này, để lớp rỗng có chú thích TODO kèm nhãn
>    "TODO(tv2): ..." – riêng `home_screen.dart` và `state_views.dart` phải chạy được thật.
> 5. Copy `flutter_300_questions.json` vào `assets/data/` và khai báo assets trong `pubspec.yaml`.
> 6. Trong `main.dart`: dùng Provider + MaterialApp, hiển thị HomeScreen đơn giản có tiêu đề
>    lấy từ `app_strings`. Trong `state_views.dart`: tạo `LoadingView`, `ErrorView` (message + onRetry),
>    `EmptyView` (message + actionLabel + onAction) – mọi nút cao tối thiểu 48dp.
> 7. Chạy `flutter analyze`, đọc từng lỗi, sửa, chạy lại cho đến khi "No issues found!".
> 8. Chạy `flutter test`.
> 9. Tạo file `docs/ai/tv1_01_khung.md` ghi lại: ngày, công cụ AI đã dùng, prompt đã gửi,
>    tóm tắt việc Agent đã làm.
> 10. KHÔNG chạy git add/commit/push; chỉ in ra sẵn các lệnh để đẩy lên nhánh
>     `B24DCCC117_MongDucHieu` trong repo riêng của tôi.

## 4. Tóm tắt việc Agent đã làm

### 4.1. Môi trường

- Kiểm tra `flutter --version` → **Flutter 3.47.7** (stable) và `dart --version` → **Dart 3.13.5**.
  Cả hai đều đã có sẵn nên không cần cài đặt thêm.

### 4.2. Khởi tạo project

- `flutter create --org vn.phenikaa --project-name bilingual_quiz_app .` → tạo 131 file nền tảng
  (android / ios / web / windows / linux / macos).
- `flutter pub add provider shared_preferences` →
  `provider 6.1.5+1`, `shared_preferences 2.5.6`.
- Bổ sung `shared_preferences_platform_interface` làm dev dependency để mock trong test.

### 4.3. Cây thư mục 3 tầng

```
lib/
├── main.dart                       # Điểm khởi chạy: runApp(BilingualQuizApp)
├── app.dart                        # MultiProvider + MaterialApp + AppState (ChangeNotifier)
├── core/
│   ├── result.dart                 # sealed class Result<T> / Success<T> / Failure<T>
│   └── app_error.dart              # AppError + AppErrorType (data/notFound/storage/network/unknown)
├── l10n/
│   └── app_strings.dart            # AppStrings + AppLanguage (vi/en), bảng chuỗi 2 ngôn ngữ
├── data/
│   ├── models/
│   │   ├── question.dart           # Question, QuestionOption, QuestionBank
│   │   └── quiz_result.dart        # QuizResult, AppSettings
│   ├── datasources/
│   │   ├── question_local_datasource.dart  # Nạp & parse asset JSON (có cache)
│   │   └── local_store.dart        # Bọc SharedPreferencesAsync + tiện ích JSON
│   └── repositories/
│       ├── question_repository_impl.dart
│       ├── history_repository_impl.dart
│       └── settings_repository_impl.dart
├── logic/
│   ├── repositories/                # Interface: question / history / settings
│   └── services/
│       ├── quiz_service.dart        # Dựng bộ câu hỏi, chấm điểm, lưu lịch sử
│       └── stats_service.dart       # Tổng hợp thống kê từ lịch sử
└── ui/
    ├── screens/                     # home / practice / exam / result / wrong_retry / stats / settings
    │                                # + quiz_runner_screen (màn hình chạy bài dùng chung)
    ├── widgets/                     # state_views / question_card / option_tile
    └── theme/app_theme.dart         # Theme sáng/tối, Material 3, nút tối thiểu 48dp
```

Quy ước phụ thuộc: `ui` → `logic` (interface) → `data` (hiện thực). Tầng `data` không
được import trực tiếp từ `ui` ngoài qua các model dùng chung.

### 4.4. Bộ dữ liệu 300 câu hỏi

- Copy `flutter_300_questions.json` (805 265 byte) → `assets/data/flutter_300_questions.json`.
- Khai báo trong `pubspec.yaml`:
  ```yaml
  flutter:
    uses-material-design: true
    assets:
      - assets/data/flutter_300_questions.json
  ```
- Cấu trúc JSON: `meta`, `levels`, `blocks` (20 khối), `questions` (300 câu). Mỗi câu có
  `vi_question`/`en_question`, `options` dạng map `A/B/C/D` với `vi`/`en`, `answer`,
  `explanation_vi`/`explanation_en`, `level` (`remember`/`understand`/`apply`), `topic_vi`/`topic_en`,
  `code_id`, `source`.
- Đã xác nhận asset được đóng gói vào bản build web (`build/web/assets/assets/data/flutter_300_questions.json`).

### 4.5. Đa ngôn ngữ

- `AppStrings` giữ bảng chuỗi `vi`/`en` trong một nơi; `AppState` (ChangeNotifier) quản lý
  ngôn ngữ hiện tại và thay đổi ngôn ngữ **không cần khởi động lại ứng dụng**.
- `AppLanguage.fromCode()` trả về `vi` nếu mã không hợp lệ.

### 4.6. Widget dùng chung (`state_views.dart`)

| Widget | Tham số | Ghi chú |
| --- | --- | --- |
| `LoadingView` | `message` | `CircularProgressIndicator` + thông điệp |
| `ErrorView` | `message`, `onRetry`, `retryLabel`, `icon` | Nút "Thử lại" cao ≥ 48dp |
| `EmptyView` | `message`, `actionLabel`, `onAction`, `icon` | Nút hành động cao ≥ 48dp |

Mọi nút dùng `SizedBox(height: AppTheme.minButtonHeight)` với `minButtonHeight = 48`,
đồng thời theme đặt `minimumSize: Size.fromHeight(48)` cho `FilledButton`/`OutlinedButton`.

### 4.7. Màn hình chạy được thật

- **`home_screen.dart`** – hiển thị tiêu đề lấy từ `app_strings`, số câu hỏi thực tế đọc từ
  asset, nhóm "Chức năng chính" (Luyện tập / Thi thử / Thống kê) và nhóm "Công cụ"
  (Ôn lại câu sai / Cài đặt), có `RefreshIndicator` và xử lý lỗi bằng `ErrorView`.
- **`state_views.dart`** – 3 widget dùng chung như trên.
- Các màn hình còn lại (`practice`, `exam`, `result`, `wrong_retry`, `stats`, `settings`) đã
  nối với `QuizService` / `StatsService` qua Provider và có thể chạy thật; phần còn thiếu
  được đánh dấu bằng `TODO(tv2): ...`.

### 4.8. Kiểm thử

| Nhóm | File | Số test |
| --- | --- | --- |
| Unit | `test/unit/result_test.dart` | 6 |
| Unit | `test/unit/question_model_test.dart` | 7 |
| Unit | `test/unit/quiz_service_test.dart` | 8 |
| Unit | `test/unit/repositories_test.dart` | 12 |
| Widget | `test/widget_test.dart` | 1 |
| Widget | `test/widget/state_views_test.dart` | 5 |
| Widget | `test/widget/home_screen_test.dart` | 3 |
| **Tổng** | | **42 – tất cả đều PASS** |

- `test/helpers/fakes.dart` cung cấp `FakeQuestionRepository`, `FakeHistoryRepository`,
  `FakeSettingsRepository` cùng các builder `buildSampleQuestion(s)` / `buildSampleResult`.
- `test/helpers/test_setup.dart` mock `shared_preferences` (cả API đồng bộ và bất đồng bộ)
  để test không cần plugin native.

### 4.9. Kiểm tra chất lượng

```
flutter analyze  →  No issues found!
flutter test     →  00:02 +42: All tests passed!
flutter build web --release  →  √ Built build\web
```

Quá trình sửa lỗi phân tích tĩnh (35 lỗi → 0) đã đi qua các nhóm:
`Result.success` không hợp lệ với type parameter → thay bằng `Success<void>(null)`;
`SingleChildWidget` chưa được export → thêm import `package:provider/single_child_widget.dart`;
`AppStrings.fromCode` trả sai kiểu → tách `AppLanguage.fromCode`; `RadioListTile.groupValue`
/`onChanged` đã deprecated → chuyển sang `RadioGroup`; `FlutterError` không thuộc
`flutter/services.dart` → import từ `package:flutter/foundation.dart`; thứ tự `catch` gây
dead code → sắp xếp lại; `prefer_initializing_formals` → dùng initializing formal;
`SharedPreferencesAsyncPlatform.instance` chưa được set trong test → mock bằng
`InMemorySharedPreferencesAsync`.

### 4.10. CI/CD

- `.github/workflows/ci.yml` – chạy `flutter analyze` + `flutter test --coverage` và build web
  trên push/PR (bao gồm nhánh `B24DCCC117_MongDucHieu`).
- `.github/workflows/release.yml` – build Android App Bundle + web khi đẩy tag `v*`.

## 5. Việc chưa làm (nằm ngoài phạm vi TV1)

- Chưa chạy `git add` / `git commit` / `git push` (theo yêu cầu) – xem mục 6.
- Đếm ngược trong chế độ thi (`examTimerEnabled` đã có cờ cấu hình nhưng chưa hiện thực timer).
- Tiến độ theo cấp độ trong `StatsService` cần bổ sung cấp độ từng câu vào `QuizResult`
  (đã đánh dấu `TODO(tv2)`).
- Tìm kiếm câu hỏi theo từ khoá đã có ở tầng repository, chưa có UI.

## 6. Lệnh đẩy lên nhánh `B24DCCC117_MongDucHieu`

> Các lệnh dưới đây **chưa được chạy** – Agent chỉ in ra để anh tự thực hiện.

```bash
# 1. Thiết lập remote (nếu chưa có)
git remote add origin https://github.com/MongDucHieu/Nhom9_ChuDe32.git
git remote -v

# 2. Tải nhánh về và tạo nhánh làm việc của riêng mình
git fetch origin
git checkout -b B24DCCC117_MongDucHieu origin/B24DCCC117_MongDucHieu
# Nếu nhánh chưa tồn tại trên remote:
# git checkout -b B24DCCC117_MongDucHieu

# 3. Chỉ lấy các thay đổi của Flutter Quizizz (không đụng phần khác của repo)
git add lib/ test/ assets/ docs/ai/ .github/workflows/ pubspec.yaml pubspec.lock
git status

# 4. Commit bằng thông điệp tiếng Việt có dấu
git commit -m "Khung dự án Flutter Quizizz: thêm cây thư mục 3 tầng, provider, đa ngôn ngữ và bộ câu hỏi 300 câu"

# 5. Đẩy lên nhánh của riêng anh
git push -u origin B24DCCC117_MongDucHieu
```

Nếu thư mục làm việc hiện tại **chưa phải** là một clone của repo trên, dùng quy trình sau
(thay vì hai bước đầu):

```bash
git init
git remote add origin https://github.com/MongDucHieu/Nhom9_ChuDe32.git
git fetch origin
git checkout -b B24DCCC117_MongDucHieu origin/B24DCCC117_MongDucHieu
```

## 7. Kiểm tra lại trước khi commit

```bash
flutter pub get
flutter analyze
flutter test
flutter build web --release
```
