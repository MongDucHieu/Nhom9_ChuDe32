# Flutter Quizizz — Ứng dụng ôn tập trắc nghiệm song ngữ (VI/EN)

> **Chủ đề 32 — Ôn tập trắc nghiệm song ngữ** · Học phần INT1449 · Lập trình di động
> Bộ 300 câu hỏi về Flutter, chia 20 khối kiến thức, mỗi câu có đề + 4 lựa chọn +
> đáp án + giải thích bằng **tiếng Việt và tiếng Anh**.

**Trạng thái repo:** Giai đoạn 1 (TV1) — *Nền tảng & Dữ liệu*.
Thành viên 2 (luồng màn hình) và Thành viên 3 (thống kê & nộp bài) sẽ bổ sung tiếp.

---

## 1. Mục đích

App ôn tập trắc nghiệm cho môn Lập trình Di động (Flutter), chạy **offline 100%**,
không cần mạng, không cần tài khoản, **không xin quyền nào** trên máy.

Các năng lực nền tảng đã có ở giai đoạn 1:
- Nạp & kiểm lỗi an toàn **300 câu hỏi** từ file JSON trong `assets/`.
- Giao diện **song ngữ** (Tiếng Việt / English / Song ngữ) với bảng chuỗi tự viết.
- Lưu cục bộ: **lịch sử làm bài**, **danh sách câu sai**, **cài đặt** — tắt app mở lại không mất.
- Kiến trúc **3 tầng** (UI – Logic – Data) với interface repository + fake để test.

---

## 2. Cài đặt trong 15 phút

### Yêu cầu
| Mục | Yêu cầu |
| --- | --- |
| Flutter SDK | **3.27 trở lên** (đã kiểm chứng với 3.47.7 stable) |
| Dart SDK | kèm theo Flutter (đã kiểm chứng với 3.13.5) |
| Android Studio hoặc VS Code | tuỳ chọn, để chạy máy ảo/máy thật |
| Máy Android thật | tuỳ chọn, để chạy trên thiết bị |

Cài Flutter SDK: <https://docs.flutter.dev/get-started/install>

### Các bước

```bash
# 1) Clone repo
git clone https://github.com/MongDucHieu/Nhom9_ChuDe32.git
cd Nhom9_ChuDe32

# 2) Cài package (đọc pubspec.yaml)
flutter pub get

# 3) Chạy thử
flutter run
```

> Nếu `flutter run` báo thiếu thiết bị, chạy `flutter doctor` để xem hướng dẫn cài
> Android toolchain.

---

## 3. Cấu hình

| Mục | Trạng thái |
| --- | --- |
| Khóa API / token | **KHÔNG có.** App hoàn toàn offline, không gọi mạng |
| Biến môi trường | **KHÔNG có** (`--dart-define` không cần thiết) |
| File cấu hình riêng | **KHÔNG có** |
| Quyền Android | **KHÔNG xin quyền nào** (không camera, không mạng, không vị trí) |
| Dependency ngoài | `provider` (quản lý trạng thái), `shared_preferences` (lưu trữ cục bộ) |

---

## 4. Cách chạy app

```bash
flutter run                 # chạy trên thiết bị đang kết nối / máy ảo
flutter run -d android     # ép chạy trên Android
flutter build apk --release # build bản release (TV3 sẽ cấu hình ký khóa riêng)
```

Luồng chính (sẽ hoàn thiện ở giai đoạn 2–3):
**Trang chủ → Luyện tập / Thi thử / Ôn lại câu sai / Thống kê / Cài đặt**

---

## 5. Cách chạy kiểm thử

```bash
flutter analyze   # phân tích tĩnh — kỳ vọng: "No issues found!"
flutter test      # chạy toàn bộ test — kỳ vọng: "All tests passed!"
flutter test test/unit/          # chỉ unit test
flutter test test/widget/        # chỉ widget test
flutter test --coverage          # xem độ phủ (xuất ra coverage/lcov.info)
```

Kết quả kiểm chứng tại giai đoạn 1: `flutter analyze` → **No issues found**;
`flutter test` → **All tests passed (137 test)**.

Cấu trúc test:

```
test/
  helpers/          fakes.dart · fake_local_store.dart · test_setup.dart
  unit/             unit test tầng dữ liệu + logic (tv1_*, tv2_*, tv3_*)
  widget/           widget test luồng màn hình
```

---

## 6. Dữ liệu lưu ở đâu

| Dữ liệu | Vị trí | Ghi chú |
| --- | --- | --- |
| **300 câu hỏi** | `assets/data/flutter_300_questions.json` | Nằm trong chính file APK, **read-only**. Bản gốc do giáo viên cung cấp nằm ở `flutter_300_questions.json` ở gốc repo (giống nhau, kiểm bằng hash) |
| **Lịch sử làm bài** | `shared_preferences` → key **`history_list`** | JSON array, tối đa 100 phiên gần nhất |
| **Danh sách câu sai** | `shared_preferences` → key **`wrong_question_codes`** | JSON array các mã câu `K01-001`… |
| **Cài đặt** | `shared_preferences` → key **`settings`** | JSON object: ngôn ngữ, số câu thi, số phút thi, các tuỳ chọn hiển thị |

Tất cả dữ liệu người dùng nằm **trên máy**, trong sandbox của ứng dụng Android.
Xoá dữ liệu = *Xóa dữ liệu ứng dụng* trong Cài đặt hệ thống, hoặc nút xoá trong
màn hình Cài đặt. App **không gửi dữ liệu đi đâu cả**.

---

## 7. Dùng AI

| Mục | Nội dung |
| --- | --- |
| Công cụ | Cursor Agent (Claude Opus) trong Cursor IDE, trên Windows |
| Hỗ trợ phần nào | Toàn bộ giai đoạn 1: khung 3 tầng, bảng chuỗi song ngữ, tầng dữ liệu (parse JSON an toàn + lưu trữ cục bộ), dịch vụ logic, 6 unit test |
| Người dùng đã tự làm | Rà soát lại toàn bộ code theo từng đầu việc trong file kế hoạch, tách model `QuizResult` ra file riêng, bổ sung khoá chuỗi `language`, viết 5 file log `docs/ai/`, chạy & sửa đến khi `flutter analyze` 0 lỗi và `flutter test` xanh 100% |
| Log hội thoại | Xem thư mục **`docs/ai/`** |

Các file log trong `docs/ai/`:

| File | Nội dung |
| --- | --- |
| `tv1_01_khung.md` | Khởi tạo project + dựng khung 3 tầng |
| `tv1_02_i18n.md` | Hệ đa ngôn ngữ Việt–Anh |
| `tv1_03_data.md` | Tầng dữ liệu: đọc + kiểm lỗi an toàn 300 câu JSON |
| `tv1_04_store.md` | Lưu trữ cục bộ: lịch sử, câu sai, cài đặt |
| `tv1_05_test.md` | 6 unit test đầu tiên + bàn giao HANDOFF-1 |

*(TV2 và TV3 sẽ bổ sung `tv2_*.md`, `tv3_*.md`.)*

---

## 8. Kiến trúc 3 tầng

```
lib/
  main.dart                        Khởi động app
  app.dart                         MultiProvider + MaterialApp + theme + AppStringsScope
  l10n/app_strings.dart            Bảng chuỗi VI/EN/Song ngữ (80 khoá × 3 bản)
  core/
    result.dart                    Result<T> / Success<T> / Failure<T>
    app_error.dart                 AppError + AppErrorType (mã lỗi ổn định)
  data/                            ← TẦNG DATA (biết filesystem & shared_preferences)
    models/question.dart           Question, QuestionOption, BlockInfo, QuestionBank
    models/quiz_result.dart        QuizResult, AppSettings
    datasources/question_local_datasource.dart   Đọc + kiểm lỗi JSON asset
    datasources/local_store.dart   Ghi/đọc shared_preferences (3 khoá)
    datasources/local_storage_backend.dart       Interface backend (thay bằng fake được)
    repositories/*_repository_impl.dart          3 repository thật
  logic/                           ← TẦNG LOGIC (quy tắc nghiệp vụ)
    repositories/*.dart            3 interface repository (hợp đồng)
    services/quiz_service.dart     Trộn câu, chấm điểm, lưu kết quả
    services/stats_service.dart    Tổng quan + % đúng 20 khối
    providers/language_provider.dart  Provider ngôn ngữ
  ui/                              ← TẦNG UI (chỉ vẽ + điều hướng)
    screens/                       home, practice, exam, result, wrong_retry, stats, settings
    widgets/state_views.dart       LoadingView, ErrorView, EmptyView (dùng chung)
    widgets/question_card.dart     Thẻ câu hỏi
    widgets/option_tile.dart        Ô lựa chọn (≥ 48dp)
    theme/app_theme.dart           Material 3, hằng số 48dp
```

Quy tắc bất di bất dịch của kiến trúc này:
- Tầng `logic` **chỉ biết interface**, không biết `shared_preferences` hay `rootBundle`.
- Tầng `data` **không biết UI**, không import `material.dart`.
- Tầng `ui` **không đọc file, không gọi mạng** trong `build()` — chỉ đọc Provider.
- Mọi lớp cài đặt interface đều **thay được bằng fake** trong test.

---

## 9. Bàn giao

- `HANDOFF-1.md` — bàn giao từ TV1 sang TV2 (đã xong).
- `HANDOFF-2.md` — bàn giao từ TV2 sang TV3 (TV2 sẽ tạo).
