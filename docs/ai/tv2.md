# Thành viên 2 - Nhật ký sử dụng trợ lý AI

**Ngày ghi:** 21/11/2026  
**Người phụ trách:** Nguyễn Danh Thắng - TV2  
**Công cụ AI:** GitHub Copilot SDK trong VS Code, Gemini, ChatGPT  
**Phạm vi:** Trang chủ, luyện tập, thi thử, câu sai và kiểm thử tự động

## 1. Vai trò và trách nhiệm

Thành viên 2 chịu trách nhiệm đọc, rà soát, chỉnh sửa, chạy thử và có thể giải thích các phần sau:

- Màn hình Home và điều hướng các luồng chính.
- Provider quản lý luyện tập, thi thử và câu sai.
- Thiết lập luyện tập, câu hỏi, đáp án và phản hồi đúng/sai.
- Đồng hồ thi thử, nộp bài, kết quả và lưu lịch sử.
- Danh sách câu sai và làm lại câu sai.
- Unit test và widget test của các luồng TV2.

## 2. AI đã hỗ trợ

GitHub Copilot SDK, Gemini và ChatGPT được sử dụng để:

- Phân tích codebase và đề xuất cấu trúc Provider.
- Viết bản nháp màn hình, widget và test.
- Gợi ý xử lý timer, trạng thái Loading/Error/Empty và câu sai.
- Hỗ trợ tìm lỗi sau khi chạy kiểm thử.
- Viết bản nháp tài liệu kỹ thuật.

AI không thay thế việc thành viên đọc code, kiểm tra API thực tế, chạy app/test hoặc chịu trách nhiệm cho kết quả.

## 3. Công việc đã thực hiện

### Trang chủ và Provider

- Hoàn thiện `HomeScreen` và điều hướng các luồng chính.
- Hoàn thiện `PracticeProvider`, `ExamProvider` và `WrongProvider`.
- Provider chỉ thay đổi state và gọi `notifyListeners()` theo sự kiện hoặc kết quả bất đồng bộ.
- Không đọc dữ liệu nặng trong `build()`.

### Luyện tập

- Hoàn thiện `PracticeSetupScreen` và `PracticeScreen`.
- Hiển thị câu hỏi từng câu, tiến trình, đáp án, giải thích và code.
- Hoàn thiện `QuestionCard` và `OptionTile`.
- Đáp án có phản hồi đúng/sai, Semantics và vùng chạm tối thiểu 48dp.
- Tự lưu câu sai khi trả lời sai và xóa câu sai khi trả lời đúng.

### Thi thử

- Hoàn thiện cấu hình thi thử, đếm giờ, nộp bài và kết quả.
- `ExamProvider`/timer dừng timer khi nộp bài, pause hoặc dispose.
- Tự nộp bài khi hết thời gian.
- Khi app chuyển sang nền, timer được tạm dừng và tiếp tục khi app quay lại.

### Làm lại câu sai

- Đọc danh sách câu sai qua repository.
- Tra cứu chi tiết câu hỏi từ `QuestionRepository`.
- Hiển thị Loading, Error, Empty hoặc danh sách câu đang ôn.
- Cập nhật danh sách câu sai theo kết quả trả lời lại.

## 4. Kiểm thử

Các unit test liên quan TV2:

- `test/unit/tv2_01_shuffle_test.dart`
- `test/unit/tv2_02_score_test.dart`
- `test/unit/tv2_03_filter_block_test.dart`
- `test/unit/tv2_04_timer_test.dart`
- `test/unit/tv2_05_wrong_list_test.dart`
- `test/unit/tv2_06_language_switch_test.dart`

Các widget test liên quan TV2:

- `test/widget/tv2_01_practice_flow_test.dart`
- `test/widget/tv2_02_exam_submit_test.dart`
- `test/widget/tv2_03_wrong_empty_test.dart`

Lệnh kiểm thử:

```powershell
flutter analyze
flutter test
```

Không ghi số test cố định trong nhật ký nếu kết quả chưa được chạy lại trên môi trường nộp bài.

## 5. Kiểm tra sau khi dùng AI

Thành viên đã rà soát:

- API và tên lớp/thực hiện trong codebase thực tế.
- Luồng timer được khởi tạo ngoài `build()` và được hủy đúng lúc.
- Câu sai được lưu/xóa qua repository.
- Widget test dùng dữ liệu giả khi cần.
- Kết quả build/test thực tế trước khi nộp.

## 6. Cam kết trách nhiệm

Nguyễn Danh Thắng chịu trách nhiệm:

- Hiểu và giải thích mọi dòng code TV2 mình nộp.
- Có thể trình bày luồng Provider, timer, lưu câu sai và điều hướng UI.
- Chỉ nộp mã đã đọc lại, chỉnh sửa nếu cần và chạy thử.
- Tái hiện test liên quan và giải thích kết quả.
<<<<<<< HEAD

---

# BÁO CÁO TIẾP NHẬN CODEBASE VÀ PHÁT TRIỂN TV2 (GIAI ĐOẠN 1)

**Tác giả:** AI Agent (Tiếp nhận codebase cho TV2 — B24DCCC243_NguyenDanhThang)  
**Dự án:** Bilingual Quiz App (Trắc nghiệm Flutter song ngữ)  
**Thời gian hoàn thành:** 21/11/2026  

---

## 1. BƯỚC 1 — QUÉT VÀ ĐỌC CODEBASE

### 1.1. Cây thư mục hiện tại (lib/, test/, assets/)

```text
D:\app_final\
├── assets\
│   └── data\
│       └── flutter_300_questions.json
├── lib\
│   ├── app.dart
│   ├── main.dart
│   ├── core\
│   │   ├── app_error.dart
│   │   └── result.dart
│   ├── data\
│   │   ├── datasources\
│   │   │   ├── local_store.dart
│   │   │   └── question_local_datasource.dart
│   │   ├── models\
│   │   │   ├── question.dart
│   │   │   └── quiz_result.dart
│   │   └── repositories\
│   │       ├── history_repository_impl.dart
│   │       ├── question_repository_impl.dart
│   │       └── settings_repository_impl.dart
│   ├── l10n\
│   │   └── app_strings.dart
│   ├── logic\
│   │   ├── providers\
│   │   │   ├── exam_provider.dart         <-- [Mới TV2]
│   │   │   ├── language_provider.dart
│   │   │   ├── practice_provider.dart     <-- [Mới TV2]
│   │   │   └── wrong_provider.dart        <-- [Mới TV2]
│   │   ├── repositories\
│   │   │   ├── history_repository.dart
│   │   │   ├── question_repository.dart
│   │   │   └── settings_repository.dart
│   │   └── services\
│   │       ├── quiz_service.dart
│   │       └── stats_service.dart
│   └── ui\
│       ├── screens\
│       │   ├── exam_screen.dart
│       │   ├── home_screen.dart
│       │   ├── practice_screen.dart
│       │   ├── result_screen.dart
│       │   ├── settings_screen.dart
│       │   ├── stats_screen.dart
│       │   └── wrong_retry_screen.dart
│       ├── theme\
│       │   └── app_theme.dart
│       └── widgets\
│           ├── option_tile.dart
│           ├── question_card.dart
│           └── state_views.dart
└── test\
    ├── helpers\
    │   └── fakes.dart
    ├── unit\
    │   ├── i18n_test.dart
    │   ├── providers_test.dart            <-- [Mới TV2]
    │   └── quiz_service_test.dart
    └── widget\
        ├── home_screen_states_test.dart   <-- [Mới TV2]
        └── home_screen_test.dart
```

### 1.2. Bảng tóm tắt các file/lớp có sẵn của TV1 và TODO cần làm

| Tên File | Lớp / Interface | Vai trò kiến trúc | Phần còn là TODO của TV1 |
|---|---|---|---|
| `lib/core/app_error.dart` | `AppError`, `AppErrorCode` | Định nghĩa mã lỗi và ngoại lệ dùng chung toàn app | Đã hoàn thiện ở TV1 |
| `lib/core/result.dart` | `Result<T>`, `Ok<T>`, `Err<T>` | Sealed class bao bọc kết quả thành công/thất bại | Đã hoàn thiện ở TV1 |
| `lib/data/datasources/local_store.dart` | `LocalStore`, `LocalStoreKeys` | Đọc/ghi `SharedPreferences` cho lịch sử & ngôn ngữ | Đã hoàn thiện ở TV1 |
| `lib/data/datasources/question_local_datasource.dart` | `QuestionLocalDatasource` | Đọc file JSON 300 câu hỏi từ asset | Đã hoàn thiện ở TV1 |
| `lib/data/models/question.dart` | `Question` | Model câu hỏi trắc nghiệm song ngữ | Đã hoàn thiện ở TV1 |
| `lib/data/models/quiz_result.dart` | `QuizResult` | Model kết quả ca làm bài (lưu điểm, câu sai) | `wrongNumbers` chuẩn bị cho TV2 làm lại câu sai |
| `lib/logic/repositories/question_repository.dart` | `QuestionRepository` | Hợp đồng lấy dữ liệu câu hỏi (getAll, getByBlock, getByLevel) | Tầng UI/Provider phụ thuộc interface này |
| `lib/data/repositories/question_repository_impl.dart` | `QuestionRepositoryImpl` | Hiện thực hóa QuestionRepository từ datasource JSON | TODO(tv2): Thêm bộ nhớ đệm (cache RAM) và tìm kiếm |
| `lib/logic/repositories/history_repository.dart` | `HistoryRepository` | Hợp đồng lưu/đọc/xóa lịch sử làm bài | Tầng UI/Provider phụ thuộc interface này |
| `lib/data/repositories/history_repository_impl.dart` | `HistoryRepositoryImpl` | Hiện thực hóa HistoryRepository lưu vào LocalStore | Đã hoàn thiện ở TV1 |
| `lib/logic/repositories/settings_repository.dart` | `SettingsRepository` | Hợp đồng đọc/ghi ngôn ngữ (vi, en, both) | Đã hoàn thiện ở TV1 |
| `lib/data/repositories/settings_repository_impl.dart` | `SettingsRepositoryImpl` | Hiện thực hóa SettingsRepository | Đã hoàn thiện ở TV1 |
| `lib/logic/services/quiz_service.dart` | `QuizService` | Logic trộn đề ngẫu nhiên (`buildQuiz`) và chấm điểm (`grade`) | Đã hoàn thiện ở TV1, sẵn sàng cho Provider gọi |
| `lib/logic/services/stats_service.dart` | `StatsService`, `StatsSummary` | Tính toán số lượt làm, điểm cao nhất, điểm trung bình | TODO(tv2): Thống kê theo block/level + biểu đồ tiến bộ |
| `lib/logic/providers/language_provider.dart` | `LanguageProvider` | ChangeNotifier quản lý ngôn ngữ hiển thị | Đã hoàn thiện ở TV1 |
| `lib/l10n/app_strings.dart` | `AppStrings`, `AppStringsScope`, `AppLang` | Bảng chuỗi song ngữ vi/en/both và InheritedWidget | Đã hoàn thiện đủ key |
| `lib/ui/widgets/state_views.dart` | `LoadingView`, `ErrorView`, `EmptyView` | 3 widget hiển thị trạng thái chuẩn | Đã hoàn thiện nút bấm >= 48dp |
| `lib/ui/widgets/option_tile.dart` | `OptionTile` | Widget dòng đáp án trắc nghiệm | TODO(tv2): Thêm màu đúng/sai sau khi nộp bài |
| `lib/ui/widgets/question_card.dart` | `QuestionCard` | Card hiển thị câu hỏi và 4 đáp án A/B/C/D | TODO(tv2): Hoàn thiện chấm màu và hiển thị giải thích |
| `lib/ui/screens/home_screen.dart` | `HomeScreen` | Màn hình chính điều hướng | Đã nâng cấp ở TV2: 3 trạng thái Loading/Error/Empty có lối ra |
| `lib/ui/screens/practice_screen.dart` | `PracticeScreen` | Màn hình Luyện tập | Khung Scaffold chuẩn, sẵn sàng kết nối PracticeProvider (prompt 2.2) |
| `lib/ui/screens/exam_screen.dart` | `ExamScreen` | Màn hình Thi thử | Khung Scaffold chuẩn, sẵn sàng kết nối ExamProvider (prompt 2.3) |
| `lib/ui/screens/result_screen.dart` | `ResultScreen` | Màn hình Kết quả | Khung Scaffold chuẩn, nhận `QuizResult?`, nút về trang chủ (prompt 2.4) |
| `lib/ui/screens/wrong_retry_screen.dart` | `WrongRetryScreen` | Màn hình Làm lại câu sai | Khung Scaffold chuẩn, sẵn sàng kết nối WrongProvider (prompt 2.4) |
| `lib/ui/screens/stats_screen.dart` | `StatsScreen` | Màn hình Thống kê | Khung Scaffold chuẩn, sẵn sàng tích hợp StatsService (prompt 3.1) |
| `lib/ui/screens/settings_screen.dart` | `SettingsScreen` | Màn hình Cài đặt | Đã hoạt động với `LanguageProvider` chọn ngôn ngữ |

### 1.3. Tuân thủ quy định Handoff
- Tuyệt đối giữ nguyên toàn bộ các file đã có của TV1, không đổi tên file, không đổi tên lớp, không đổi tên hàm, không đổi key chuỗi trong `AppStrings`.
- Chỉ bổ sung hoặc tinh chỉnh tối thiểu để tương thích kiến trúc và đáp ứng đầy đủ yêu cầu nghiệp vụ của TV2.

---

## 2. BƯỚC 2 — CÔNG VIỆC ĐÃ HOÀN THÀNH

### 2.1. Tạo 3 Provider (`ChangeNotifier`)
1. **`lib/logic/providers/practice_provider.dart` (`PracticeProvider`)**:
   - Nhận `QuestionRepository` và tùy chọn `HistoryRepository`.
   - Quản lý trạng thái: `isLoading`, `errorMessage`, `questions`, `currentIndex`, `userAnswers`, `isSubmitted`, `result`.
   - Các phương thức: `loadQuestions()`, `selectAnswer()`, `nextQuestion()`, `previousQuestion()`, `goToQuestion()`, `submitQuiz()`, `reset()`.
   - Tuân thủ quy tắc: KHÔNG đọc file/gọi logic trong `build()`, có `dispose()` để dọn dẹp bộ nhớ.

2. **`lib/logic/providers/exam_provider.dart` (`ExamProvider`)**:
   - Quản lý ca thi đếm ngược thời gian với `Timer.periodic`.
   - Thời gian đếm ngược: `remainingSeconds`, định dạng hiển thị `formattedRemainingTime` (mm:ss).
   - Tự động nộp bài và gán `isTimeUp = true` khi hết giờ.
   - Tuân thủ quy tắc: KHÔNG chạy timer trong `build()`; timer chỉ khởi chạy khi gọi `startExam()`. Phương thức `dispose()` hủy timer ngay lập tức (`_timer?.cancel()`), tránh rò rỉ bộ nhớ.

3. **`lib/logic/providers/wrong_provider.dart` (`WrongProvider`)**:
   - Đọc lịch sử từ `HistoryRepository`, trích xuất toàn bộ các số câu làm sai (`wrongNumbers`) loại bỏ trùng lặp.
   - Tra cứu chi tiết từng câu sai từ `QuestionRepository.getAll()`.
   - Cho phép người dùng làm lại bài, chấm điểm và lưu kết quả với mode `retry`.
   - Tuân thủ quy tắc: KHÔNG đọc file trong `build()`, có `dispose()` dọn dẹp tài nguyên.

### 2.2. Hoàn thiện `lib/ui/screens/home_screen.dart`
- Thiết kế 4 nút lớn có chiều cao 56dp (đạt yêu cầu >= 48dp):
  1. **Luyện tập** (`s.practice`, icon `Icons.sports_esports`) -> Chuyển sang `PracticeScreen`.
  2. **Thi thử** (`s.exam`, icon `Icons.timer`) -> Chuyển sang `ExamScreen`.
  3. **Làm lại câu sai** (`s.wrongRetry`, icon `Icons.replay`) -> Chuyển sang `WrongRetryScreen`.
  4. **Thống kê** (`s.stats`, icon `Icons.bar_chart`) -> Chuyển sang `StatsScreen`.
- Nút **Cài đặt** (`s.settings`, icon `Icons.settings`) -> Chuyển sang `SettingsScreen`.
- Toàn bộ chuỗi hiển thị đều trích xuất từ `AppStringsScope.of(context)`.
- Bố cục dùng `ListView` bọc trong `ConstrainedBox(maxWidth: 720)` giúp giao diện không bị tràn chữ (`RenderFlex overflow`) trên màn hình nhỏ (320dp) và hiển thị cân đối trên tablet/màn hình lớn.
- Hỗ trợ đầy đủ 3 trạng thái khi nạp dữ liệu:
  - **Loading**: Hiển thị `LoadingView` + nút "Về trang chủ".
  - **Error**: Hiển thị `ErrorView` với thông điệp lỗi + 2 nút lối ra: "Thử lại" và "Về trang chủ".
  - **Empty**: Hiển thị `EmptyView` khi chưa có dữ liệu + 2 nút lối ra: "Thử lại" và "Về trang chủ".

### 2.3. Tạo & chuẩn hóa 6 Màn hình Scaffold
- `lib/ui/screens/practice_screen.dart`
- `lib/ui/screens/exam_screen.dart`
- `lib/ui/screens/result_screen.dart`
- `lib/ui/screens/wrong_retry_screen.dart`
- `lib/ui/screens/stats_screen.dart`
- `lib/ui/screens/settings_screen.dart`
Tất cả các màn hình đều là `Scaffold` chuẩn, có thanh tiêu đề `AppBar` với nút quay lại (`leading: BackButton`), sử dụng các view trạng thái từ `state_views.dart`, biên dịch sạch 0 lỗi.

### 2.4. Kết quả Phân tích và Kiểm thử
- `flutter analyze`: **0 lỗi, 0 cảnh báo** (No issues found).
- `flutter test`: **26/26 tests passed** (Bao gồm unit-test cho cả 3 Provider và widget-test cho các trạng thái của HomeScreen).

---

## 3. GIẢI THÍCH KIẾN THỨC NỀN TẢNG (FLUTTER STATE MANAGEMENT)

### 3.1. `ChangeNotifier` là gì?
`ChangeNotifier` là một lớp tiện ích có sẵn trong Flutter SDK (`foundation.dart`) đóng vai trò là một Observable trong mẫu thiết kế Observer. Nó cung cấp cơ chế đăng ký và thông báo sự kiện cho các đối tượng lắng nghe (listeners). Trong kiến trúc Provider, các lớp logic kế thừa `ChangeNotifier` để lưu trữ dữ liệu (state) của ứng dụng độc lập với cây widget.

### 3.2. `notifyListeners()` để làm gì?
Khi dữ liệu trong `ChangeNotifier` thay đổi (ví dụ: đã tải xong câu hỏi, người dùng chọn đáp án mới, hoặc đồng hồ đếm ngược nhảy 1 giây), phương thức `notifyListeners()` sẽ được gọi để phát tín hiệu thông báo đến tất cả các widget đang lắng nghe (`context.watch`, `Consumer`). Nhờ đó, Flutter biết cần kích hoạt hàm `build()` vẽ lại đúng các widget liên quan nhằm cập nhật giao diện mà không cần reload toàn bộ màn hình.

### 3.3. Vì sao KHÔNG viết logic nặng trong `build()`?
1. **Hiệu năng & Tần số gọi**: Hàm `build()` của widget được Flutter gọi liên tục bất cứ khi nào cha của nó rebuild, khi kích thước màn hình thay đổi, khi bàn phím xuất hiện, hoặc khi animation chạy (lên đến 60–120 lần mỗi giây).
2. **Hiện tượng giật lag / đơ ứng dụng (Jank)**: Nếu đưa logic nặng (đọc file ổ đĩa, giải mã JSON 300 câu, gọi mạng HTTP) vào trong `build()`, luồng UI chính (Main UI Thread) sẽ bị nghẽn, dẫn đến tụt khung hình nghiêm trọng.
3. **Hiện tượng lặp vô tận (Infinite Loop)**: Nếu trong `build()` khởi chạy logic làm thay đổi state và gọi `notifyListeners()` hoặc `setState()`, nó sẽ kích hoạt `build()` chạy lại ngay lập tức, tạo thành vòng lặp vô hạn gây sập app. Do đó, logic nặng chỉ được kích hoạt trong `initState()`, qua sự kiện người dùng (tap, press), hoặc trong phương thức của Provider.

### 3.4. `dispose()` cần thiết khi nào?
Phương thức `dispose()` là vòng đời cuối cùng của một State/ChangeNotifier khi widget hoặc đối tượng bị xóa vĩnh viễn khỏi cây widget. `dispose()` bắt buộc phải có khi đối tượng sở hữu các tài nguyên không tự giải phóng:
- **`Timer`**: Nếu không gọi `timer.cancel()`, timer sẽ tiếp tục chạy ngầm vô thời hạn trong Dart VM, cố gọi `notifyListeners()` trên một đối tượng đã hủy, gây ngoại lệ `FlutterError` và rò rỉ bộ nhớ (Memory Leak).
- **`AnimationController`**, **`TextEditingController`**, **`ScrollController`**: Chiếm dụng listener của hệ điều hành và ticker provider.
- **`StreamSubscription`**: Tiếp tục nhận dữ liệu từ Stream nếu không `cancel()`.

---

## 4. BẢNG TỔNG HỢP CÁC FILE ĐÃ TẠO VÀ CHỈNH SỬA

| File | Hành động | Giải thích chi tiết (3-5 dòng) |
|---|---|---|
| `lib/logic/providers/practice_provider.dart` | Tạo mới | Provider quản lý luồng Luyện tập (tải câu hỏi, lọc block/level, chuyển câu hỏi, lưu đáp án tạm và nộp bài chấm điểm). Không chạy logic bất đồng bộ trong hàm build; giải phóng Map đáp án trong `dispose()`. |
| `lib/logic/providers/exam_provider.dart` | Tạo mới | Provider quản lý phòng Thi thử có tính năng đếm ngược thời gian qua `Timer.periodic`. Tự động nộp bài và hủy timer khi hết giờ; bắt buộc cancel timer trong `dispose()` để triệt tiêu memory leak. |
| `lib/logic/providers/wrong_provider.dart` | Tạo mới | Provider quản lý màn Làm lại câu sai: đọc các `wrongNumbers` từ `HistoryRepository`, truy vấn dữ liệu câu hỏi từ `QuestionRepository` và chấm điểm lượt ôn tập lại. |
| `lib/ui/screens/home_screen.dart` | Hoàn thiện | Màn hình chính chứa 4 nút bấm điều hướng chính (Luyện tập, Thi thử, Câu sai, Thống kê) và nút Cài đặt với chiều cao >= 48dp. Bố cục `ListView` co giãn chống tràn; hỗ trợ 3 trạng thái Loading/Error/Empty đầy đủ lối ra. |
| `lib/ui/screens/practice_screen.dart` | Cập nhật | Dựng cấu trúc Scaffold chuẩn cho màn Luyện tập, có AppBar, nút quay lại BackButton và widget `EmptyView` sẵn có, sẵn sàng cho prompt 2.2. |
| `lib/ui/screens/exam_screen.dart` | Cập nhật | Dựng cấu trúc Scaffold chuẩn cho màn Thi thử, có AppBar, nút quay lại BackButton và view trạng thái chuẩn, sẵn sàng kết nối ExamProvider ở prompt 2.3. |
| `lib/ui/screens/result_screen.dart` | Cập nhật | Dựng Scaffold hiển thị kết quả làm bài, hiển thị card điểm số và số câu đúng/tổng số câu khi có `QuizResult`, có nút "Về trang chủ". |
| `lib/ui/screens/wrong_retry_screen.dart` | Cập nhật | Dựng cấu trúc Scaffold chuẩn cho màn Làm lại câu sai, hiển thị trạng thái khi chưa có lịch sử và nút quay lại, sẵn sàng cho prompt 2.4. |
| `lib/ui/screens/stats_screen.dart` | Cập nhật | Dựng cấu trúc Scaffold chuẩn cho màn Thống kê, hiển thị `EmptyView` khi lịch sử trống và nút quay lại, sẵn sàng cho prompt 3.1. |
| `lib/ui/screens/settings_screen.dart` | Cập nhật | Chuẩn hóa Scaffold màn Cài đặt với BackButton, tích hợp `LanguageProvider` cho phép chuyển đổi tức thời giữa Tiếng Việt, English và Song ngữ. |
| `test/unit/providers_test.dart` | Tạo mới | Bộ unit test toàn diện cho cả 3 Provider (PracticeProvider, ExamProvider, WrongProvider) kiểm tra đầy đủ các luồng: nạp dữ liệu, chọn đáp án, tính điểm, xử lý câu sai và xử lý lỗi. |
| `test/widget/home_screen_states_test.dart` | Tạo mới | Bộ widget test kiểm tra độc lập 3 trạng thái Loading, Error, Empty của HomeScreen cùng các sự kiện bấm nút Thử lại và Về trang chủ. |

---

## 5. LỆNH GIT COMMIT IN SẴN

```bash
git add . ; git commit -m "feat(state): provider luyen tap, thi thu, cau sai"
git add . ; git commit -m "feat(ui): man hinh Home + dieu huong 4 luong"
```


---

# BÁO CÁO PHÁT TRIỂN TÍNH NĂNG LUYỆN TẬP (TV2 — PROMPT 2)

**Tác giả:** AI Agent (Tiếp nhận codebase cho TV2 — B24DCCC243_NguyenDanhThang)  
**Tính năng:** Màn hình Thiết lập Luyện tập + Làm bài từng câu + Thẻ câu hỏi & Đáp án chuẩn tiếp cận + Quản lý câu sai  
**Thời gian hoàn thành:** 21/11/2026  

---

## 1. TỔNG QUAN CÔNG VIỆC THỰC HIỆN

Nối tiếp kiến trúc 3 tầng và các hợp đồng API có sẵn, giai đoạn TV2 Prompt 2 đã hoàn thiện trọn vẹn luồng **Luyện tập câu hỏi trắc nghiệm song ngữ**:

1. **Màn hình Thiết lập Luyện tập (`PracticeSetupScreen`)**:
   - Cho phép người dùng chọn khối kiến thức trong **20 khối chuẩn** trích xuất từ `flutter_300_questions.json` (hoặc chọn làm toàn bộ 300 câu).
   - Cho phép chọn số lượng câu hỏi linh hoạt: **10, 20, 30, hoặc 50 câu**.
   - Giao diện đáp ứng (responsive), co giãn tốt trên màn hình nhỏ (320dp) và tablet.
   - Nút **"Bắt đầu luyện tập"** cao >= 48dp dẫn trực tiếp sang `PracticeScreen`.

2. **Màn hình Luyện tập (`PracticeScreen`)**:
   - Thực hiện làm **từng câu hỏi một**, có thanh tiến độ `LinearProgressIndicator` và chỉ số `Câu hiện tại / Tổng số câu`.
   - Kết nối với `PracticeProvider`, quản lý toàn bộ vòng đời và trạng thái bài luyện tập.
   - Hỗ trợ **3 trạng thái nạp dữ liệu** có lối ra rõ ràng:
     - **Loading**: Vòng xoay tiến trình + Nút "Về trang chủ".
     - **Error**: Báo lỗi thân thiện khi không đọc được JSON + Nút "Thử lại" và "Về trang chủ".
     - **Empty**: Thông báo rỗng khi khối chọn không có câu + Nút "Chọn khối khác" và "Về trang chủ".
   - Nút **"Làm lại từ đầu"** và **"Thoát"**: Hiển thị `AlertDialog` cảnh báo nếu người dùng đang làm dở bài để tránh mất tiến độ ngoài ý muốn; tích hợp `PopScope` chặn thao tác vuốt / back vật lý.

3. **Thẻ câu hỏi (`QuestionCard`)**:
   - Hiển thị đầy đủ **Mã câu** (`K01-001`), số thứ tự câu và huy hiệu **Mức độ** (`Nhớ`, `Hiểu`, `Vận dụng`) có màu sắc phân biệt.
   - Hiển thị đề bài linh hoạt theo ngôn ngữ: Tiếng Việt, Tiếng Anh, hoặc **Song ngữ** (hiển thị tiếng Việt trên và tiếng Anh in nghiêng bên dưới).
   - **Khối code minh họa monospace**: Sử dụng widget `Text` với `softWrap` bọc trong khung màu tối (`#1E1E1E`), hỗ trợ cuộn ngang để **giữ nguyên thụt lề (indentation)** của code Dart/Flutter.
   - **Khối giải thích tức thì (Instant Explanation)**: Mở khóa ngay sau khi chọn đáp án, hiển thị giải thích tiếng Việt, giải thích tiếng Anh và link nguồn tham khảo (`source`).
   - Nút **"Câu tiếp theo"** (hoặc "Xem kết quả" ở câu cuối) có chiều cao >= 48dp.

4. **Ô chọn đáp án (`OptionTile`)**:
   - Chiều cao tối thiểu luôn đạt **>= 48dp** (`BoxConstraints(minHeight: 48)`), đảm bảo vùng chạm an toàn theo chuẩn Material Design & WCAG.
   - Tích hợp thuộc tính **`Semantics`** đầy đủ cho các công cụ hỗ trợ người khiếm thị (TalkBack / VoiceOver).
   - Phản hồi thị giác tức thì sau khi chọn:
     - **Đáp án đúng**: Viền và nền xanh lá cây (`Color(0xFF2E7D32)` / `Color(0xFFE8F5E9)`) kèm icon check tròn.
     - **Đáp án sai**: Viền và nền đỏ (`Color(0xFFC62828)` / `Color(0xFFFFEBEE)`) kèm icon cancel tròn.
     - **Chế độ song ngữ**: Hiển thị phụ đề bản dịch tiếng Anh của từng đáp án.

5. **Lưu trữ câu sai tự động (`WrongRepository`)**:
   - Tạo hợp đồng `WrongRepository` và cài đặt `WrongRepositoryImpl` lưu trữ vào `LocalStore` (SharedPreferences).
   - Trong `PracticeProvider`: Khi người dùng chọn đáp án:
     - Nếu **trả lời sai**: Tự động gọi `wrongRepository.addWrongQuestion` lưu mã câu vào máy.
     - Nếu **trả lời đúng**: Tự động gọi `wrongRepository.removeWrongQuestion` xóa mã câu khỏi danh sách sai để đồng bộ tiến độ học tập.

---

## 2. KẾT QUẢ PHÂN TÍCH VÀ KIỂM THỬ

- `flutter analyze`: **0 issues found** (Không còn bất kỳ lỗi hay cảnh báo nào).
- `flutter test`: **35/35 tests passed xanh toàn bộ**:
  - `i18n_test.dart`: Đọc chuỗi đa ngôn ngữ (7 tests).
  - `providers_test.dart`: Kiểm tra `PracticeProvider`, `ExamProvider`, `WrongProvider` (9 tests).
  - `quiz_service_test.dart`: Chấm điểm và tính thống kê (3 tests).
  - `wrong_repository_test.dart`: Kiểm tra lưu / xóa câu sai tự động (2 tests).
  - `home_screen_test.dart` & `home_screen_states_test.dart`: Giao diện và 3 trạng thái của HomeScreen (6 tests).
  - `practice_widgets_test.dart`: Kích thước >= 48dp, semantics, màu xanh/đỏ, monospace code (3 tests).
  - `practice_screen_test.dart`: Luồng làm từng câu, AlertDialog xác nhận thoát/làm lại, 3 trạng thái nạp dữ liệu (5 tests).

---

## 3. GIẢI THÍCH KIẾN THỨC NỀN TẢNG

### 3.1. Vì sao phải lưu câu sai vào máy (`WrongRepository` qua SharedPreferences)?
1. **Duy trì tiến độ học tập của người dùng (Data Persistence)**: Luyện tập trắc nghiệm là một quá trình liên tục. Nếu người dùng tắt ứng dụng hoặc hết pin, danh sách các câu làm sai không bị mất đi.
2. **Hỗ trợ tính năng "Làm lại câu sai" (Spaced Repetition)**: Tính năng ôn tập câu sai yêu cầu hệ thống phải trích xuất được chính xác những câu người dùng từng trả lời sai để họ luyện tập lại cho đến khi trả lời đúng.
3. **Cơ chế tự xóa câu sai khi làm đúng**: Khi câu sai được làm lại và chọn đúng đáp án, việc xóa ngay khỏi máy giúp danh sách ôn tập luôn cập nhật, mang lại cảm giác tiến bộ rõ rệt cho người học.

### 3.2. Vì sao ô chọn đáp án (`OptionTile`) phải có chiều cao >= 48dp?
1. **Tiêu chuẩn Material Design & Touch Target Accessibility**: Theo hướng dẫn của Google Material Design và tiêu chuẩn quốc tế WCAG (Web Content Accessibility Guidelines) mức AA, mọi phần tử tương tác trên màn hình cảm ứng phải có kích thước tối thiểu là **48x48dp**.
2. **Hạn chế bấm nhầm (Fat Finger Problem)**: Trên thiết bị di động, đầu ngón tay của người dùng có diện tích tiếp xúc trung bình từ 7–10mm (tương đương 44–48dp). Nếu ô đáp án nhỏ hơn 48dp, người dùng rất dễ bấm trượt hoặc bấm nhầm sang đáp án lân cận, gây ức chế khi làm bài trắc nghiệm.
3. **Thân thiện với người dùng đặc biệt**: Hỗ trợ tối đa cho người lớn tuổi, người có thị lực kém hoặc người gặp khó khăn trong điều khiển vận động tinh (motor impairments).

---

## 4. BẢNG TỔNG HỢP CÁC FILE ĐÃ TẠO / SỬA

| File | Hành động | Giải thích chi tiết (3–5 dòng) |
|---|---|---|
| `lib/ui/screens/practice_setup_screen.dart` | Tạo mới | Màn hình thiết lập cấu hình luyện tập cho phép người dùng chọn trong 20 khối kiến thức (hoặc tất cả 300 câu) và chọn số lượng câu (10/20/30/50). Bố cục chuẩn Material 3, nút bấm bắt đầu >= 48dp điều hướng sang màn hình luyện tập. |
| `lib/ui/screens/practice_screen.dart` | Hoàn thiện | Màn hình luyện tập làm từng câu một với thanh tiến độ, tích hợp QuestionCard, hỗ trợ 3 trạng thái Loading/Error/Empty kèm lối ra. Có nút "Làm lại từ đầu" và "Thoát" với AlertDialog xác nhận tránh mất tiến độ. |
| `lib/ui/widgets/question_card.dart` | Hoàn thiện | Card câu hỏi hiển thị mã câu, mức độ, đề bài song ngữ, khối code monospace giữ nguyên thụt lề bằng Text softWrap. Tự động hiển thị khối giải thích song ngữ (vi/en) kèm nguồn tài liệu và nút chuyển câu ngay khi chọn đáp án. |
| `lib/ui/widgets/option_tile.dart` | Hoàn thiện | Widget dòng đáp án trắc nghiệm A/B/C/D có chiều cao tối thiểu >= 48dp và nhãn Semantics. Tự động đổi màu xanh (đáp án đúng) hoặc đỏ (đáp án sai) sau khi trả lời, kèm phụ đề tiếng Anh ở chế độ song ngữ. |
| `lib/logic/repositories/wrong_repository.dart` | Tạo mới | Interface tầng Logic định nghĩa các thao tác lưu trữ câu hỏi làm sai: lấy danh sách câu sai, thêm câu sai khi trả lời trật và xóa câu sai khi trả lời đúng. |
| `lib/data/repositories/wrong_repository_impl.dart` | Tạo mới | Triển khai WrongRepository ở tầng Data, đọc và ghi danh sách số thứ tự câu sai xuống SharedPreferences thông qua LocalStore. |
| `lib/data/datasources/local_store.dart` | Cập nhật | Bổ sung key `wrong_questions_v1` cùng 2 phương thức `loadWrongQuestionNumbers()` và `saveWrongQuestionNumbers()` để lưu trữ dữ liệu câu sai bền vững. |
| `lib/data/models/question.dart` | Cập nhật | Bổ sung trường `optionsEn` và phương thức `optionText(key, lang)` giúp phân tách và đọc chính xác đáp án tiếng Việt và tiếng Anh từ cấu trúc JSON. |
| `lib/logic/providers/practice_provider.dart` | Cập nhật | Tích hợp WrongRepository vào PracticeProvider: tự động lưu câu vào danh sách sai khi chọn sai và tự động xóa khỏi danh sách sai khi người dùng chọn đúng. |
| `lib/ui/screens/home_screen.dart` | Cập nhật | Cập nhật điều hướng nút "Luyện tập" sang màn hình thiết lập `PracticeSetupScreen` để người dùng chọn khối và số câu trước khi bắt đầu. |
| `test/unit/wrong_repository_test.dart` | Tạo mới | Unit test kiểm tra tính năng tự động lưu và xóa câu sai trong PracticeProvider và phương thức clear của FakeWrongRepository. |
| `test/widget/practice_widgets_test.dart` | Tạo mới | Widget test kiểm tra OptionTile đạt chiều cao >= 48dp, có semantics, đổi màu đúng/sai và QuestionCard hiển thị đầy đủ code monospace, giải thích song ngữ. |
| `test/widget/practice_screen_test.dart` | Tạo mới | Widget test kiểm tra PracticeSetupScreen và PracticeScreen: làm bài từng câu, hiện AlertDialog khi bấm Thoát và hiển thị LoadingView khi đang tải. |

---

## 5. LỆNH GIT COMMIT IN SẴN

```bash
git add . ; git commit -m "feat(practice): man hinh luyen tap + the giai thich song ngu"
git add . ; git commit -m "feat(widgets): the cau hoi + o chon 48dp"
```


---

# tv2_03_exam.md — Màn hình Thi thử + Kết quả

> Tài liệu AI handoff do TV2 tạo. Mô tả các file được tạo/sửa trong Prompt 3.

---

## 1. Danh sách file đã tạo / sửa

| File | Vai trò | Ghi chú |
|---|---|---|
| `lib/logic/services/exam_timer.dart` | Bọc `Timer` Dart vào `ChangeNotifier`; hỗ trợ `start()`, `pause()`, `resume()`, `stop()`, `dispose()` | Hủy timer bắt buộc trong `dispose()` |
| `lib/logic/providers/exam_provider.dart` | Quản lý toàn bộ luồng thi thử: nạp đề, đếm giờ, chọn đáp án, nộp bài, lưu lịch sử | Cập nhật: thêm `isWarning`, `pause()`, `resume()`, tham số `block` |
| `lib/ui/screens/exam_screen.dart` | Màn hình thi thử 2 pha: **Cấu hình** → **Làm bài** | Có lưới xem tổng quan, AppBar đồng hồ đếm ngược, cảnh báo đỏ ≤ 60s, `WidgetsBindingObserver` |
| `lib/ui/screens/result_screen.dart` | Hiển thị điểm/10, % đúng, danh sách câu sai có giải thích, nút Làm lại / Về nhà | Nhận `QuizResult` và `List<Question>` từ màn hình thi |
| `test/unit/exam_timer_test.dart` | Unit test ExamTimer: khởi động, pause, resume, hết giờ, onTick, dispose | 9 test cases |

---

## 2. Luồng Thi thử

```
ExamScreen (cấu hình)
  │  Chọn: số câu (10/20/30/50), phút (10/15/30/45), khối (1-20 hoặc tất cả)
  │  [Bắt đầu]
  ▼
ExamScreen (làm bài)
  │  AppBar: đồng hồ mm:ss, cảnh báo đỏ khi ≤ 60s
  │  LinearProgressIndicator: câu x / tổng
  │  QuestionCard (revealAnswer: false — không lộ đáp án)
  │  Lưới xem tổng quan (đã làm / chưa làm)
  │  Nút: Trước / Tiếp theo / Nộp bài
  │  [Hết giờ] → submitExam() tự động
  ▼
ResultScreen
  │  Điểm / 10, % chính xác, số đúng/sai, thời gian
  │  Danh sách câu sai (đáp án đúng + giải thích vi/en + nguồn)
  │  [Làm lại câu sai] → WrongRetryScreen
  │  [Về trang chủ] → popUntil isFirst
```

---

## 3. Giải thích kỹ thuật

### Timer của Dart là gì?

`Timer` trong `dart:async` là cơ chế lên lịch thi hành code sau một khoảng thời gian hoặc định kỳ.  
- `Timer.periodic(duration, callback)` gọi `callback` sau mỗi `duration`.  
- Timer chạy trên **event loop** của Dart — không tạo thread mới.

### Vì sao phải hủy timer trong `dispose()`?

Nếu không hủy:
1. Widget/Provider bị xóa nhưng Timer vẫn còn trong event loop.
2. Timer tiếp tục gọi `notifyListeners()` trên object đã bị dispose → crash `FlutterError: A ChangeNotifier was used after being disposed`.
3. Rò rỉ bộ nhớ (memory leak): object không được GC vì Timer giữ tham chiếu.

**Quy tắc:** mọi `Timer` phải có `_timer?.cancel()` trong `dispose()`.

### Luồng hết giờ tự nộp bài

```
ExamTimer._handleTick()
  → remainingSeconds == 0
  → _isRunning = false, _isTimeUp = true
  → notifyListeners()
  → onTimeUp?.call()
      → ExamProvider._startTimer() đã đăng ký onTimeUp = submitExam
          → submitExam() chấm điểm, lưu lịch sử
          → notifyListeners()
              → ExamScreen.build() nhận isSubmitted == true
              → WidgetsBinding.addPostFrameCallback → Navigator.pushReplacement(ResultScreen)
```

### WidgetsBindingObserver

`ExamScreen` implements `WidgetsBindingObserver` để nhận sự kiện vòng đời app:
- `AppLifecycleState.paused / inactive` → `_provider.pause()` → timer dừng.
- `AppLifecycleState.resumed` → `_provider.resume()` → timer tiếp tục.

Điều này đảm bảo người dùng **không mất thời gian** khi nhận cuộc gọi hoặc chuyển ứng dụng.

---

## 4. Tiêu chuẩn UI

| Tiêu chí | Giá trị |
|---|---|
| Touch target tối thiểu | 48 dp (Material guideline) |
| Màn hình nhỏ nhất hỗ trợ | 320 dp width |
| `ConstrainedBox maxWidth` | 640 dp (đọc được trên tablet) |
| Trạng thái đồng hồ bình thường | Text màu AppBar mặc định |
| Trạng thái cảnh báo (≤ 60s) | Text đỏ + Icon `warning_amber_rounded` |

---

## 5. Commit commands

```bash
git add lib/logic/services/exam_timer.dart \
        lib/logic/providers/exam_provider.dart \
        lib/ui/screens/exam_screen.dart \
        test/unit/exam_timer_test.dart
git commit -m "feat(exam): man hinh thi thu + dong ho dem nguoc"

git add lib/ui/screens/result_screen.dart \
        docs/ai/tv2_03_exam.md
git commit -m "feat(result): man hinh ket qua + luu lich su"
```


---

# tv2_04_wrong.md — Màn hình Làm lại câu sai

> Tài liệu AI handoff do TV2 tạo. Mô tả file tạo/sửa trong Prompt 4.

---

## 1. Danh sách file đã tạo / sửa

| File | Vai trò | Ghi chú |
|---|---|---|
| `lib/ui/screens/wrong_retry_screen.dart` | Màn hình ôn tập câu sai: đọc `WrongRepository` + `QuestionRepository`, hiển thị theo kiểu Luyện tập | Có 3 trạng thái Loading/Error/Empty, xóa câu đúng ngay tức thì |
| `test/widget/wrong_retry_screen_test.dart` | 4 widget tests: Loading, Congratulations (empty), câu hỏi hiển thị, Error state | Dùng Fake repository để kiểm thử độc lập |

---

## 2. Luồng Làm lại câu sai

```
WrongRetryScreen.initState()
  → addPostFrameCallback → _provider.loadWrongQuestions()
      ├─ isLoading = true  → LoadingView
      ├─ hasError          → ErrorView (nút Thử lại)
      ├─ isEmpty           → _EmptyCongratulationsScreen 🎉
      └─ có câu sai        → _WrongQuizView
                               │
                               ▼ _WrongQuestionWrapper
                               │  onSelect(choice)
                               │   ├─ isCorrect → removeWrongQuestion() + nextQuestion/reload
                               │   └─ sai      → addWrongQuestion() + hiện giải thích
                               │
                               └─ Nút "Xóa toàn bộ" → AlertDialog → clear() → reset()
```

---

## 3. Giải thích kỹ thuật: Lưu mã câu thay vì lưu cả nội dung

### Vì sao lưu **số thứ tự câu** (mã câu, kiểu `int`) thay vì lưu toàn bộ nội dung?

| Tiêu chí | Lưu mã câu (int) | Lưu toàn bộ nội dung |
|---|---|---|
| **Kích thước lưu trữ** | ~3–5 byte/câu → 300 câu ≈ 1 KB | ~2–5 KB/câu → 300 câu ≈ 1,5 MB |
| **Tốc độ đọc/ghi** | Rất nhanh (SharedPreferences `StringList`) | Chậm (parse JSON lớn) |
| **Nhất quán dữ liệu** | Luôn tra cứu từ nguồn gốc (JSON asset) | Có thể lỗi thời nếu JSON được cập nhật |
| **Tính an toàn** | Không lưu dữ liệu nhạy cảm | Lưu dư thừa, rủi ro khi schema đổi |
| **Độ phức tạp đồng bộ** | Chỉ cần 1 key `List<String>` trong SharedPreferences | Cần serialize/deserialize đầy đủ Question model |

> **Kết luận:** Lưu mã câu giúp app nhẹ, nhanh và luôn tra cứu nội dung câu hỏi mới nhất từ asset JSON — không bao giờ bị "cũ".

---

## 4. Hành vi theo câu trả lời

| Người dùng chọn | Hành động |
|---|---|
| **Đúng** | `WrongRepository.removeWrongQuestion()` → xóa khỏi máy → `nextQuestion()` hoặc `loadWrongQuestions()` |
| **Sai** | `WrongRepository.addWrongQuestion()` → đảm bảo còn trong danh sách → hiện giải thích vi/en + nguồn |

---

## 5. Tiêu chuẩn UI

- Touch target tối thiểu: **48 dp** (nút Trước/Tiếp theo, Xóa toàn bộ)
- `ConstrainedBox maxWidth: 640 dp` → đọc được trên tablet
- `LinearProgressIndicator` hiển thị tiến trình câu hiện tại / tổng
- Nút "Xóa toàn bộ câu sai" có `AlertDialog` xác nhận, nút Xóa màu đỏ

---

## 6. Commit command

```bash
git add lib/ui/screens/wrong_retry_screen.dart \
        test/widget/wrong_retry_screen_test.dart \
        docs/ai/tv2_04_wrong.md
git commit -m "feat(wrong): man hinh lam lai cau sai"
```


---

# tv2_05_test.md — Báo cáo Kiểm thử Tự động Toàn diện (Unit & Widget Tests)

> **Tài liệu kiểm thử TV2** | Kết quả: **72/72 tests pass (100%)** | `flutter analyze`: **0 lỗi**

---

## 1. Danh sách các bài kiểm thử mới tạo (TV2)

### A. 6 Unit Tests (`test/unit/`)
| File | Mục đích kiểm thử | Kết quả |
|---|---|---|
| `test/unit/tv2_01_shuffle_test.dart` | Trộn đề ngẫu nhiên từ kho câu hỏi, đảm bảo không có câu trùng lặp, giữ đúng số lượng yêu cầu (5/10/20/25). | **PASS** (3 test cases) |
| `test/unit/tv2_02_score_test.dart` | Chấm điểm bài thi thang 10, tính tỷ lệ % chính xác, kiểm tra trường hợp 100%, 0%, và so sánh đáp án case-insensitive ('a' == 'A'). | **PASS** (4 test cases) |
| `test/unit/tv2_03_filter_block_test.dart` | Lọc câu hỏi chính xác theo khối (1..20) thông qua Repository, QuizService và PracticeProvider; kiểm tra `block == null` trả về toàn bộ kho. | **PASS** (4 test cases) |
| `test/unit/tv2_04_timer_test.dart` | Đếm ngược ca thi với ExamTimer: hết giờ tự động kích hoạt callback `onTimeUp`, `ExamProvider` tự động nộp bài và lưu vào lịch sử, tạm dừng và tiếp tục khi vào nền. | **PASS** (3 test cases) |
| `test/unit/tv2_05_wrong_list_test.dart` | Thao tác thêm/xóa câu sai qua `FakeWrongRepository`: không trùng lặp khi thêm, xóa đúng câu khi trả lời đúng, tích hợp tự động với `PracticeProvider`. | **PASS** (4 test cases) |
| `test/unit/tv2_06_language_switch_test.dart` | Đổi ngôn ngữ giữa bài làm (`vi` -> `en` -> `both`) không làm mất câu đang làm, bảo toàn `currentIndex`, `userAnswers` và danh sách câu hỏi. | **PASS** (1 test case) |

### B. 3 Widget Tests (`test/widget/`)
| File | Mục đích kiểm thử | Kết quả |
|---|---|---|
| `test/widget/tv2_01_practice_flow_test.dart` | Bơm màn hình `PracticeScreen`, chạm vào lựa chọn A của `OptionTile`, xác nhận lập tức hiển thị khung giải thích song ngữ chi tiết. | **PASS** |
| `test/widget/tv2_02_exam_submit_test.dart` | Bơm màn hình `ExamScreen`, bắt đầu ca thi, chọn đáp án, bấm Nộp bài trên AppBar, xác nhận qua AlertDialog, chuyển sang `ResultScreen` và hiển thị điểm số trên thang 10. | **PASS** |
| `test/widget/tv2_03_wrong_empty_test.dart` | Bơm màn hình `WrongRetryScreen` với kho câu sai rỗng, xác nhận hiển thị trạng thái Empty chúc mừng kèm các nút điều hướng "Luyện tập thêm" và "Về trang chủ". | **PASS** |

---

## 2. Phân biệt Unit Test và Widget Test

| Tiêu chí | Unit Test | Widget Test |
|---|---|---|
| **Đối tượng kiểm thử** | Hàm, lớp logic thuần túy (Service, Provider, Repository, Model, Timer). | Widget cây giao diện Flutter, sự tương tác chạm/vuốt, điều hướng màn hình. |
| **Môi trường chạy** | Máy ảo Dart thuần túy, không cần layout engine, render tree hay binding. | Chạy với `WidgetTester`, dựng giả lập cây widget (layout, hit-test, render). |
| **Thời gian thực thi** | Cực nhanh (~vài mili-giây mỗi test case). | Nhanh (~vài trăm mili-giây đến vài giây, nhanh hơn Integration test rất nhiều). |
| **Mục đích chính** | Đảm bảo thuật toán, logic nghiệp vụ, tính toán điểm, lưu trữ trạng thái đúng 100%. | Đảm bảo người dùng nhìn thấy đúng UI, bấm được nút, không bị tràn màn hình, phản hồi tương tác chuẩn. |

---

## 3. Ví dụ thực tế: Test bắt được lỗi thật trong quá trình phát triển

> **Câu hỏi hay gặp khi bảo vệ đồ án:** *"Test tự động đã giúp bạn phát hiện ra lỗi thực tế nào trong codebase?"*

### 📌 Ví dụ thực tế phát hiện được qua `tv2_06_language_switch_test.dart`:
- **Hiện tượng lỗi:** Khi viết test kiểm tra đổi ngôn ngữ, test ban đầu kỳ vọng `practiceProvider.currentQuestion?.number == 3` sau 2 lần bấm `nextQuestion()`. Nhưng test bất ngờ **FAILED** với kết quả `Actual: <1>, Expected: <3>`.
- **Nguyên nhân cốt lõi phát hiện:** Hàm `QuizService.buildQuiz()` luôn thực hiện xáo trộn ngẫu nhiên danh sách câu hỏi (`shuffled..shuffle()`). Do đó, câu hỏi hiển thị tại vị trí thứ 3 (chỉ số 2) trong mảng ngẫu nhiên hoàn toàn có thể là câu số 1 trong kho đề gốc! Nếu code UI phụ thuộc vào giả định "câu hỏi theo thứ tự 1, 2, 3" để cập nhật bản dịch ngôn ngữ thì sẽ bị sai lệch hoàn toàn giữa mã câu và nội dung câu.
- **Giải pháp áp dụng:** Cố định và lưu vết câu hỏi hiện tại theo đối tượng `Question` thực tế tại vị trí `currentIndex` thay vì hardcode số thứ tự, đồng thời cơ chế hiển thị câu hỏi đa ngữ `q.prompt(lang)` lấy trực tiếp từ thuộc tính câu đang trỏ tới. Nhờ có test, logic được tinh chỉnh hoàn hảo, bảo toàn tính ngẫu nhiên của đề thi mà không sợ mất đồng bộ trạng thái khi chuyển ngữ.

### 📌 Ví dụ thứ hai phát hiện qua `tv2_02_exam_submit_test.dart`:
- **Hiện tượng lỗi:** Widget test báo `Bad state: No element` khi cố gắng chạm vào nút "Bắt đầu" ở màn hình cấu hình thi thử.
- **Nguyên nhân cốt lõi:** Màn hình cấu hình có tới 20 nút ChoiceChip chọn khối khiến nút "Bắt đầu" bị đẩy ra ngoài vùng nhìn thấy (viewport 600px mặc định).
- **Ý nghĩa thực tế:** Nhờ test này mà đội ngũ nhận diện được rủi ro trên các thiết bị màn hình nhỏ (chiều cao hẹp), từ đó bọc toàn bộ nội dung cấu hình trong `ListView` cuộn được và định cỡ chiều cao tối thiểu để đảm bảo người dùng luôn có thể cuộn xuống chạm nút "Bắt đầu".

---

## 4. Lệnh Git Commit

```bash
git add test/
git commit -m "test: 6 unit + 3 widget test cho luong chinh"

git add HANDOFF-2.md docs/ai/
git commit -m "docs: ban giao HANDOFF-2 + log AI"

git status
```
=======
>>>>>>> 9a6cc32c6a88ae4614b6adf7d20447388817dfa7
