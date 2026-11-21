# HANDOFF-1 — Bàn giao từ Thành viên 1 (TV1) sang Thành viên 2 (TV2)

> Ngày bàn giao: 21/11/2026 · Giai đoạn: **TV1 — Nền tảng & Dữ liệu**
> Bàn giao cho: Thành viên 2 (luồng màn hình) → sau đó Thành viên 3 (thống kê & nộp bài)

---

## 1. Cách chạy trong 15 phút

```bash
# 1) Clone repo (đã có sẵn remote: https://github.com/MongDucHieu/Nhom9_ChuDe32.git)
git clone https://github.com/MongDucHieu/Nhom9_ChuDe32.git
cd Nhom9_ChuDe32

# 2) Cài package
flutter pub get

# 3) Chạy app (máy ảo hoặc máy thật Android)
flutter run

# 4) Chạy kiểm chứng (phải xanh hết)
flutter analyze
flutter test
```

Môi trường đã dùng và kiểm chứng: **Flutter 3.47.7 (stable) · Dart 3.13.5**.
Ứng dụng chạy offline 100%, **không xin quyền nào**, không cần API key.

---

## 2. TV1 đã xong gì (ở file nào)

| Hạng mục | File sở hữu của TV1 |
| --- | --- |
| Khung app + Provider + theme | `lib/main.dart`, `lib/app.dart`, `lib/ui/theme/app_theme.dart` |
| Bảng chuỗi song ngữ VI/EN | `lib/l10n/app_strings.dart` (80 khoá × 3 bản ánh xạ) |
| `Result` / `AppError` | `lib/core/result.dart`, `lib/core/app_error.dart` |
| Model câu hỏi | `lib/data/models/question.dart` (`Question`, `QuestionOption`, `BlockInfo`, `QuestionBank`) |
| Model kết quả + cấu hình | `lib/data/models/quiz_result.dart` (`QuizResult`, `AppSettings`) |
| Đọc & kiểm lỗi JSON 300 câu | `lib/data/datasources/question_local_datasource.dart` |
| Lưu trữ cục bộ | `lib/data/datasources/local_store.dart`, `lib/data/datasources/local_storage_backend.dart` |
| 3 repository thật | `lib/data/repositories/{question,history,settings}_repository_impl.dart` |
| 3 interface repository | `lib/logic/repositories/{question,history,settings}_repository.dart` |
| Dịch vụ logic | `lib/logic/services/quiz_service.dart`, `lib/logic/services/stats_service.dart` |
| Provider ngôn ngữ | `lib/logic/providers/language_provider.dart` |
| Widget trạng thái dùng chung | `lib/ui/widgets/state_views.dart` (`LoadingView`, `ErrorView`, `EmptyView`) |
| Màn hình Home (chạy được thật) | `lib/ui/screens/home_screen.dart` |
| Fake cho test | `test/helpers/fakes.dart`, `test/helpers/fake_local_store.dart`, `test/helpers/test_setup.dart` |
| 6 unit test TV1 | `test/unit/tv1_01_json_test.dart` … `test/unit/tv1_06_stats_service_test.dart` |
| Dữ liệu 300 câu | `assets/data/flutter_300_questions.json` |

Trạng thái kiểm chứng tại thời điểm bàn giao: `flutter analyze` → **No issues found**;
`flutter test` → **All tests passed** (137 test).

---

## 3. TV2 cần làm tiếp gì

TV2 nhận phần **luồng màn hình**. Phần nền (data + logic) đã xong, TV2 chỉ cần bổ sung:

1. Tạo các provider trạng thái trong `lib/logic/providers/`:
   `practice_provider.dart`, `exam_provider.dart`, `wrong_provider.dart`
   (dùng `ChangeNotifier`, dùng đúng interface repository sẵn có, có `dispose()`).
2. Hoàn thiện các màn hình trong `lib/ui/screens/`:
   `practice_screen.dart`, `exam_screen.dart`, `result_screen.dart`,
   `wrong_retry_screen.dart`, `stats_screen.dart`, `settings_screen.dart`.
3. Tạo `lib/ui/widgets/question_card.dart` và `option_tile.dart` (đã có sẵn khung, cần
   hoàn thiện theo yêu cầu chạm ≥ 48dp + hiện đáp án đúng/sai + giải thích song ngữ).
4. Tạo `lib/logic/services/exam_timer.dart` (bọc `Timer` trong `ChangeNotifier`,
   **bắt buộc hủy timer trong `dispose()`**).
5. Viết 6 unit test `test/unit/tv2_*.dart` + 3 widget test `test/widget/tv2_*.dart`.
6. Viết `HANDOFF-2.md`.

**Lưu ý quan trọng:** các màn hình hiện có là *khung tối thiểu biên dịch được*.
TV2 **được toàn quyền sửa nội dung** các file trong `lib/ui/screens/`, `lib/ui/widgets/`
(bổ sung), `lib/logic/providers/` — nhưng **không được đổi tên lớp/hàm/khoá** đã có.

---

## 4. File KHÔNG được đổi tên

| File | Vì sao |
| --- | --- |
| `lib/core/result.dart` | `Success`/`Failure` được dùng xuyên suốt 3 tầng |
| `lib/core/app_error.dart` | Mã lỗi ổn định (`code`) được UI dịch đa ngôn ngữ |
| `lib/logic/repositories/*.dart` | 3 interface là hợp đồng giữa logic ↔ data |
| `lib/data/models/question.dart` | Tên lớp `Question`, `QuestionOption`, `BlockInfo`, `QuestionBank` |
| `lib/data/models/quiz_result.dart` | Tên lớp `QuizResult`, `AppSettings` |
| `lib/l10n/app_strings.dart` | 80 khoá chuỗi, dùng chung VI/EN; người sau chỉ **thêm**, không xoá |
| `lib/data/datasources/local_store.dart` | 3 khoá lưu trữ: `history_list`, `wrong_question_codes`, `settings` |
| `assets/data/flutter_300_questions.json` | Nguồn dữ liệu 300 câu — không chỉnh sửa |

File giao nhau duy nhất giữa 3 thành viên là **`README.md`** và
**`lib/l10n/app_strings.dart`** — người sau chỉ **thêm đoạn mới**, không xoá đoạn cũ.

---

## 5. Vướng mắc còn lại & cách liên lạc

1. **`lib/ui/screens/result_screen.dart` còn 1 dòng `// TODO(tv2)`** — thuộc phạm vi
   TV2 (thêm biểu đồ phân bố điểm / nút chia sẻ). TV1 không tự làm để tránh lấn
   phạm vi. Khi TV2 làm xong thì **xoá hẳn dòng TODO** để không còn nợ kỹ thuật.
2. **Chưa có `exam_timer.dart`** — TV2 tạo mới trong `lib/logic/services/`.
3. **`docs/ai/`** đã có 5 file log TV1 (`tv1_01`…`tv1_05`). TV2 thêm `tv2_*.md`,
   TV3 thêm `tv3_*.md`; TV3 sẽ tổng hợp thêm `docs/ai/README.md`.
4. **`flutter_300_questions.json` ở gốc repo** là file gốc do giáo viên cung cấp;
   bản dùng chạy thật nằm ở `assets/data/flutter_300_questions.json` (giống nhau,
   kiểm tra bằng hash). Giữ cả hai để đối chiếu.
5. **Liên lạc:** Thành viên 1 — `Mong Duc Hieu` (`mdhieu2006@gmail.com`).

---

## 6. Quy trình Git dành cho TV2

```bash
git checkout -b tv2-screens
flutter pub get && flutter analyze && flutter test   # chạy được bản của TV1 trước khi code

# chia nhỏ commit, mỗi commit một việc
git add lib/logic/providers/ && git commit -m "feat(state): provider luyen tap, thi thu, cau sai"
git add lib/ui/screens/ lib/ui/widgets/ && git commit -m "feat(ui): man hinh Home + dieu huong 4 luong"
git add test/ && git commit -m "test: 6 unit + 3 widget test cho luong chinh"
git add HANDOFF-2.md docs/ai/ && git commit -m "docs: ban giao HANDOFF-2 + log AI"

git checkout main && git merge tv2-screens && git push
```

> Lưu ý: `Agent` (AI) **không** chạy `git add/commit/push` — các lệnh trên do sinh viên
> tự chạy để lịch sử commit đều đặn và đúng tay từng thành viên.
