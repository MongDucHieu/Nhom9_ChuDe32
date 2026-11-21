/// Chuỗi hiển thị đa ngôn ngữ (Tiếng Việt / English).
///
/// Ứng dụng không dùng `flutter_localizations` + `gen_l10n` trong TV1 mà dùng
/// lớp wrapper này để chủ động chuyển ngôn ngữ trong runtime (không cần khởi
/// động lại ứng dụng) và giữ cho toàn bộ chuỗi nằm gọn trong một nơi.
library;

/// Ngôn ngữ đang hỗ trợ.
enum AppLanguage {
  /// Tiếng Việt.
  vi('vi', 'Tiếng Việt'),

  /// Tiếng Anh.
  en('en', 'English');

  const AppLanguage(this.code, this.label);

  /// Mã ngôn ngữ ISO-639-1.
  final String code;

  /// Tên hiển thị của ngôn ngữ (luôn bằng chính ngôn ngữ đó).
  final String label;

  /// Lấy ngôn ngữ theo mã [code], mặc định là Tiếng Việt.
  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (AppLanguage lang) => lang.code == code,
      orElse: () => AppLanguage.vi,
    );
  }
}

/// Bảng chuỗi hiển thị của ứng dụng.
class AppStrings {
  /// Tạo bộ chuỗi theo [language].
  const AppStrings(this.language);

  /// Ngôn ngữ hiện tại.
  final AppLanguage language;

  /// Ngôn ngữ Việt (hằng số tiện lợi).
  static const AppStrings vi = AppStrings(AppLanguage.vi);

  /// Ngôn ngữ Anh (hằng số tiện lợi).
  static const AppStrings en = AppStrings(AppLanguage.en);

  /// Tạo bộ chuỗi theo mã ngôn ngữ, mặc định là Tiếng Việt.
  factory AppStrings.fromCode(String? code) {
    final AppLanguage language = AppLanguage.values.firstWhere(
      (AppLanguage lang) => lang.code == code,
      orElse: () => AppLanguage.vi,
    );
    return AppStrings(language);
  }

  /// Trả về chuỗi theo mã ngôn ngữ; nếu không có bản dịch thì trả về [fallback].
  String t(String key, {String? fallback}) {
    final Map<String, String> table = _table[language] ?? const <String, String>{};
    return table[key] ?? fallback ?? key;
  }

  /// Tự động chọn chuỗi theo ngôn ngữ hiện tại.
  String pick(String viValue, String enValue) {
    return language == AppLanguage.vi ? viValue : enValue;
  }

  // ---------------------------------------------------------------------
  // App / Home
  // ---------------------------------------------------------------------

  /// Tên ứng dụng.
  String get appTitle => t('app.title');

  /// Mô tả ngắn dưới tiêu đề.
  String get appSubtitle => t('app.subtitle');

  /// Nhãn khu vực chính.
  String get homeTitle => t('home.title');

  /// Nút bắt đầu luyện tập.
  String get practice => t('home.practice');

  /// Nút làm bài thi.
  String get exam => t('home.exam');

  /// Nút xem thống kê.
  String get stats => t('home.stats');

  /// Nút cài đặt.
  String get settings => t('home.settings');

  /// Nút sai để làm lại các câu sai.
  String get wrongRetry => t('home.wrongRetry');

  /// Nút xem lịch sử.
  String get history => t('home.history');

  /// Nhãn nhóm "chức năng chính".
  String get mainFeatures => t('home.mainFeatures');

  /// Nhãn nhóm "công cụ".
  String get tools => t('home.tools');

  /// Nhãn thẻ "chế độ luyện tập".
  String get practiceMode => t('mode.practice');

  /// Nhãn thẻ "chế độ thi".
  String get examMode => t('mode.exam');

  /// Nhãn thẻ "thống kê".
  String get statsMode => t('mode.stats');

  // ---------------------------------------------------------------------
  // Question / Quiz
  // ---------------------------------------------------------------------

  /// Tiêu đề màn hình luyện tập.
  String get practiceTitle => t('quiz.practiceTitle');

  /// Tiêu đề màn hình thi.
  String get examTitle => t('quiz.examTitle');

  /// Nhãn tiến độ kiến thức, ví dụ `Câu 3/20`.
  String questionProgress(int current, int total) =>
      t('quiz.progress').replaceAll('{current}', '$current').replaceAll('{total}', '$total');

  /// Nút tiếp tục.
  String get next => t('quiz.next');

  /// Nút trước.
  String get previous => t('quiz.previous');

  /// Nút kết thúc.
  String get finish => t('quiz.finish');

  /// Nút xem đáp án.
  String get showAnswer => t('quiz.showAnswer');

  /// Nhãn giải thích.
  String get explanation => t('quiz.explanation');

  /// Nhãn đáp án đúng.
  String get correctAnswer => t('quiz.correctAnswer');

  /// Nhãn đáp án của bạn.
  String get yourAnswer => t('quiz.yourAnswer');

  /// Nhãn nguồn tài liệu.
  String get source => t('quiz.source');

  /// Nhãn đoạn mã.
  String get code => t('quiz.code');

  /// Nhãn cấp độ (Nhớ / Hiểu / Vận dụng).
  String get levelRemember => t('level.remember');

  /// Nhãn cấp độ "Hiểu".
  String get levelUnderstand => t('level.understand');

  /// Nhãn cấp độ "Vận dụng".
  String get levelApply => t('level.apply');

  /// Nhãn chủ đề.
  String get topic => t('quiz.topic');

  // ---------------------------------------------------------------------
  // Result
  // ---------------------------------------------------------------------

  /// Tiêu đề màn hình kết quả.
  String get resultTitle => t('result.title');

  /// Nhãn điểm.
  String get score => t('result.score');

  /// Nhãn số câu đúng.
  String get correctCount => t('result.correct');

  /// Nhãn số câu sai.
  String get wrongCount => t('result.wrong');

  /// Nhãn tỉ lệ đúng.
  String get accuracy => t('result.accuracy');

  /// Nhãn thời gian.
  String get duration => t('result.duration');

  /// Nút xem lại câu sai.
  String get reviewWrong => t('result.reviewWrong');

  /// Nút làm lại.
  String get tryAgain => t('result.tryAgain');

  /// Nút về trang chủ.
  String get backHome => t('result.backHome');

  /// Nhãn kết quả đúng.
  String get correct => t('result.correctLabel');

  /// Nhãn kết quả sai.
  String get wrong => t('result.wrongLabel');

  // ---------------------------------------------------------------------
  // Wrong retry
  // ---------------------------------------------------------------------

  /// Tiêu đề màn hình ôn lại câu sai.
  String get wrongRetryTitle => t('wrong.title');

  /// Thông báo không có câu sai nào.
  String get noWrongQuestions => t('wrong.empty');

  // ---------------------------------------------------------------------
  // Stats
  // ---------------------------------------------------------------------

  /// Tiêu đề màn hình thống kê.
  String get statsTitle => t('stats.title');

  /// Nhãn tổng số câu đã làm.
  String get totalAnswered => t('stats.totalAnswered');

  /// Nhãn độ chính xác trung bình.
  String get averageAccuracy => t('stats.averageAccuracy');

  /// Nhãn số bài đã làm.
  String get sessionsCount => t('stats.sessions');

  /// Nhãn chuỗi đúng liên tiếp tốt nhất.
  String get bestStreak => t('stats.bestStreak');

  /// Nhãn tiến độ theo cấp độ.
  String get progressByLevel => t('stats.progressByLevel');

  // ---------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------

  /// Tiêu đề màn hình cài đặt.
  String get settingsTitle => t('settings.title');

  /// Nhãn nhóm ngôn ngữ.
  String get languageSection => t('settings.language');

  /// Nhãn nhóm cài đặt khác.
  String get generalSection => t('settings.general');

  /// Nhãn tùy chọn hiển thị tiếng Anh.
  String get showEnglish => t('settings.showEnglish');

  /// Nhãn tùy chọn hiển thị giải thích.
  String get showExplanations => t('settings.showExplanations');

  /// Nhãn tùy chọn xáo trộn đáp án.
  String get shuffleOptions => t('settings.shuffleOptions');

  /// Nhãn tùy chọn hẹn giờ khi làm thi.
  String get examTimer => t('settings.examTimer');

  // TODO(tv2): hiện thực đồng hồ đếm ngược ở chế độ thi, dùng cờ
  // `examTimerEnabled` trong `AppSettings`.
  // TODO(tv2): thêm chế độ ôn theo chủ đề (block) trong màn hình luyện tập.

  /// Nhãn nút xóa dữ liệu.
  String get clearHistory => t('settings.clearHistory');

  /// Nhãn nút xóa lịch sử sai.
  String get clearWrongAnswers => t('settings.clearWrongAnswers');

  /// Nhãn xác nhận xóa.
  String get confirmDelete => t('settings.confirmDelete');

  // ---------------------------------------------------------------------
  // State views / common
  // ---------------------------------------------------------------------

  /// Nhãn trạng thái đang tải.
  String get loading => t('common.loading');

  /// Nhãn nút thử lại.
  String get retry => t('common.retry');

  /// Nhãn thông báo không có dữ liệu.
  String get empty => t('common.empty');

  /// Nhãn trở về.
  String get back => t('common.back');

  /// Nhãn đóng.
  String get close => t('common.close');

  /// Thông báo lỗi chung.
  String get errorGeneric => t('error.generic');

  /// Thông báo lỗi dữ liệu.
  String get errorData => t('error.data');

  /// Thông báo lỗi lưu trữ.
  String get errorStorage => t('error.storage');

  /// Thông báo lỗi mạng.
  String get errorNetwork => t('error.network');

  /// Thông báo lỗi không tìm thấy.
  String get errorNotFound => t('error.notFound');

  static const Map<AppLanguage, Map<String, String>> _table = <AppLanguage, Map<String, String>>{
    AppLanguage.vi: <String, String>{
      'app.title': 'Flutter Quizizz',
      'app.subtitle': 'Ứng dụng ôn tập trắc nghiệm song ngữ 300 câu về Flutter',
      'home.title': 'Trang chủ',
      'home.practice': 'Luyện tập',
      'home.exam': 'Thi thử',
      'home.stats': 'Thống kê',
      'home.settings': 'Cài đặt',
      'home.wrongRetry': 'Ôn lại câu sai',
      'home.history': 'Lịch sử',
      'home.mainFeatures': 'Chức năng chính',
      'home.tools': 'Công cụ',
      'mode.practice': 'Luyện tập',
      'mode.exam': 'Thi thử',
      'mode.stats': 'Thống kê',
      'quiz.practiceTitle': 'Luyện tập',
      'quiz.examTitle': 'Thi thử',
      'quiz.progress': 'Câu {current}/{total}',
      'quiz.next': 'Tiếp tục',
      'quiz.previous': 'Trước',
      'quiz.finish': 'Hoàn thành',
      'quiz.showAnswer': 'Xem đáp án',
      'quiz.explanation': 'Giải thích',
      'quiz.correctAnswer': 'Đáp án đúng',
      'quiz.yourAnswer': 'Bạn chọn',
      'quiz.source': 'Nguồn',
      'quiz.code': 'Mã câu',
      'quiz.topic': 'Chủ đề',
      'level.remember': 'Nhớ',
      'level.understand': 'Hiểu',
      'level.apply': 'Vận dụng',
      'result.title': 'Kết quả',
      'result.score': 'Điểm',
      'result.correct': 'Đúng',
      'result.wrong': 'Sai',
      'result.accuracy': 'Tỉ lệ đúng',
      'result.duration': 'Thời gian',
      'result.reviewWrong': 'Xem câu sai',
      'result.tryAgain': 'Làm lại',
      'result.backHome': 'Về trang chủ',
      'result.correctLabel': 'Đúng',
      'result.wrongLabel': 'Sai',
      'wrong.title': 'Ôn lại câu sai',
      'wrong.empty': 'Bạn chưa có câu sai nào. Hãy làm bài để bắt đầu!',
      'stats.title': 'Thống kê',
      'stats.totalAnswered': 'Tổng câu đã làm',
      'stats.averageAccuracy': 'Độ chính xác TB',
      'stats.sessions': 'Số bài đã làm',
      'stats.bestStreak': 'Chuỗi đúng tốt nhất',
      'stats.progressByLevel': 'Tiến độ theo cấp độ',
      'settings.title': 'Cài đặt',
      'settings.language': 'Ngôn ngữ',
      'settings.general': 'Tuỳ chọn khác',
      'settings.showEnglish': 'Hiển thị bản tiếng Anh',
      'settings.showExplanations': 'Hiển thị giải thích',
      'settings.shuffleOptions': 'Xáo trộn đáp án',
      'settings.examTimer': 'Đếm ngược trong chế độ thi',
      'settings.clearHistory': 'Xóa lịch sử làm bài',
      'settings.clearWrongAnswers': 'Xóa danh sách câu sai',
      'settings.confirmDelete': 'Bạn có chắc muốn xóa?',
      'common.loading': 'Đang tải...',
      'common.retry': 'Thử lại',
      'common.empty': 'Không có dữ liệu',
      'common.back': 'Quay lại',
      'common.close': 'Đóng',
      'error.generic': 'Đã xảy ra lỗi. Vui lòng thử lại.',
      'error.data': 'Không thể tải dữ liệu câu hỏi.',
      'error.storage': 'Không thể lưu dữ liệu trên thiết bị.',
      'error.network': 'Không có kết nối mạng.',
      'error.notFound': 'Không tìm thấy dữ liệu.',
    },
    AppLanguage.en: <String, String>{
      'app.title': 'Flutter Quizizz',
      'app.subtitle': 'A bilingual 300-question Flutter quiz app',
      'home.title': 'Home',
      'home.practice': 'Practice',
      'home.exam': 'Mock exam',
      'home.stats': 'Statistics',
      'home.settings': 'Settings',
      'home.wrongRetry': 'Review wrong answers',
      'home.history': 'History',
      'home.mainFeatures': 'Main features',
      'home.tools': 'Tools',
      'mode.practice': 'Practice',
      'mode.exam': 'Mock exam',
      'mode.stats': 'Statistics',
      'quiz.practiceTitle': 'Practice',
      'quiz.examTitle': 'Mock exam',
      'quiz.progress': 'Question {current}/{total}',
      'quiz.next': 'Next',
      'quiz.previous': 'Previous',
      'quiz.finish': 'Finish',
      'quiz.showAnswer': 'Show answer',
      'quiz.explanation': 'Explanation',
      'quiz.correctAnswer': 'Correct answer',
      'quiz.yourAnswer': 'Your answer',
      'quiz.source': 'Source',
      'quiz.code': 'Code',
      'quiz.topic': 'Topic',
      'level.remember': 'Remember',
      'level.understand': 'Understand',
      'level.apply': 'Apply',
      'result.title': 'Result',
      'result.score': 'Score',
      'result.correct': 'Correct',
      'result.wrong': 'Wrong',
      'result.accuracy': 'Accuracy',
      'result.duration': 'Duration',
      'result.reviewWrong': 'Review wrong',
      'result.tryAgain': 'Try again',
      'result.backHome': 'Back to home',
      'result.correctLabel': 'Correct',
      'result.wrongLabel': 'Wrong',
      'wrong.title': 'Review wrong answers',
      'wrong.empty': 'You have no wrong answers yet. Start a quiz to build your list!',
      'stats.title': 'Statistics',
      'stats.totalAnswered': 'Total answered',
      'stats.averageAccuracy': 'Average accuracy',
      'stats.sessions': 'Sessions',
      'stats.bestStreak': 'Best streak',
      'stats.progressByLevel': 'Progress by level',
      'settings.title': 'Settings',
      'settings.language': 'Language',
      'settings.general': 'General',
      'settings.showEnglish': 'Show English text',
      'settings.showExplanations': 'Show explanations',
      'settings.shuffleOptions': 'Shuffle options',
      'settings.examTimer': 'Countdown timer in exam mode',
      'settings.clearHistory': 'Clear quiz history',
      'settings.clearWrongAnswers': 'Clear wrong answers',
      'settings.confirmDelete': 'Are you sure you want to delete?',
      'common.loading': 'Loading...',
      'common.retry': 'Retry',
      'common.empty': 'No data',
      'common.back': 'Back',
      'common.close': 'Close',
      'error.generic': 'Something went wrong. Please try again.',
      'error.data': 'Could not load the question data.',
      'error.storage': 'Could not save data on this device.',
      'error.network': 'No network connection.',
      'error.notFound': 'Data not found.',
    },
  };
}
