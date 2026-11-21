/// Chuoi hien thi da ngon ngu (Tieng Viet / English).
///
/// Toan bo chuoi hien thi cua ung dung nam gon trong mot noi, chia thanh ba
/// ban anh xa: [AppStrings.viMap] (tieng Viet), [AppStrings.enMap] (tieng Anh)
/// va [AppStrings.bilingualMap] (hien thi song ngu Viet - Anh).
///
/// Cac khoa chuoi duoc khai bao bang hang `static const String` trong lop nay.
/// De doc gia tri da dich, dung extension [AppStringsX]:
///
/// ```dart
/// final AppStrings strings = context.watch<AppStrings>();
/// Text(strings.appTitle);
/// ```
library;

/// Ngon ngu dang ho tro.
enum AppLanguage {
  /// Tieng Viet.
  vi('vi', 'Tieng Viet'),

  /// Tieng Anh.
  en('en', 'English'),

  /// Hien thi song ngu Viet - Anh.
  bilingual('bilingual', 'Song ngu / Bilingual');

  const AppLanguage(this.code, this.label);

  /// Ma ngon ngu ISO-639-1.
  final String code;

  /// Ten hien thi cua ngon ngu.
  final String label;

  /// Lay ngon ngu theo ma [code], mac dinh la Tieng Viet.
  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (AppLanguage lang) => lang.code == code,
      orElse: () => AppLanguage.vi,
    );
  }
}

/// Bang chuoi hien thi cua ung dung.
///
/// Lop nay giu bang anh xa chuoi va cung cap cac ham tien ich de ghep chuoi
/// co bien so, vi du `strings.questionProgress(3, 20)`.
class AppStrings {
  /// Tao bo chuoi theo [language].
  const AppStrings(this.language);

  /// Ngon ngu hien tai.
  final AppLanguage language;

  /// Tao bo chuoi theo ma ngon ngu [code].
  factory AppStrings.fromCode(String? code) =>
      AppStrings(AppLanguage.fromCode(code));

  /// Khoa chuoi `appTitle`.
  static const String appTitle = 'appTitle';
  /// Khoa chuoi `home`.
  static const String home = 'home';
  /// Khoa chuoi `practice`.
  static const String practice = 'practice';
  /// Khoa chuoi `exam`.
  static const String exam = 'exam';
  /// Khoa chuoi `wrongRetry`.
  static const String wrongRetry = 'wrongRetry';
  /// Khoa chuoi `stats`.
  static const String stats = 'stats';
  /// Khoa chuoi `settings`.
  static const String settings = 'settings';
  /// Khoa chuoi `loading`.
  static const String loading = 'loading';
  /// Khoa chuoi `errorTitle`.
  static const String errorTitle = 'errorTitle';
  /// Khoa chuoi `errorBody`.
  static const String errorBody = 'errorBody';
  /// Khoa chuoi `emptyTitle`.
  static const String emptyTitle = 'emptyTitle';
  /// Khoa chuoi `emptyBody`.
  static const String emptyBody = 'emptyBody';
  /// Khoa chuoi `retry`.
  static const String retry = 'retry';
  /// Khoa chuoi `backToHome`.
  static const String backToHome = 'backToHome';
  /// Khoa chuoi `next`.
  static const String next = 'next';
  /// Khoa chuoi `submit`.
  static const String submit = 'submit';
  /// Khoa chuoi `score`.
  static const String score = 'score';
  /// Khoa chuoi `correct`.
  static const String correct = 'correct';
  /// Khoa chuoi `incorrect`.
  static const String incorrect = 'incorrect';
  /// Khoa chuoi `timeUp`.
  static const String timeUp = 'timeUp';
  /// Khoa chuoi `question`.
  static const String question = 'question';
  /// Khoa chuoi `of`.
  static const String of = 'of';
  /// Khoa chuoi `language`.
  ///
  /// Ten hằng là `languageKey` (không phải `language`) vì `AppStrings` đã có
  /// một field tên `language` kiểu `AppLanguage` — trong map literal, `language:`
  /// sẽ bị hiểu là instance member thay vì hằng, gây lỗi biên dịch.
  static const String languageKey = 'language';
  /// Khoa chuoi `languageLabel`.
  static const String languageLabel = 'languageLabel';
  /// Khoa chuoi `resetData`.
  static const String resetData = 'resetData';
  /// Khoa chuoi `confirmDelete`.
  static const String confirmDelete = 'confirmDelete';
  /// Khoa chuoi `previous`.
  static const String previous = 'previous';
  /// Khoa chuoi `finish`.
  static const String finish = 'finish';
  /// Khoa chuoi `correctAnswer`.
  static const String correctAnswer = 'correctAnswer';
  /// Khoa chuoi `yourAnswer`.
  static const String yourAnswer = 'yourAnswer';
  /// Khoa chuoi `explanation`.
  static const String explanation = 'explanation';
  /// Khoa chuoi `time`.
  static const String time = 'time';
  /// Khoa chuoi `accuracy`.
  static const String accuracy = 'accuracy';
  /// Khoa chuoi `topic`.
  static const String topic = 'topic';
  /// Khoa chuoi `source`.
  static const String source = 'source';
  /// Khoa chuoi `code`.
  static const String code = 'code';
  /// Khoa chuoi `you`.
  static const String you = 'you';
  /// Khoa chuoi `bilingual`.
  static const String bilingual = 'bilingual';
  /// Khoa chuoi `levelRemember`.
  static const String levelRemember = 'levelRemember';
  /// Khoa chuoi `levelUnderstand`.
  static const String levelUnderstand = 'levelUnderstand';
  /// Khoa chuoi `levelApply`.
  static const String levelApply = 'levelApply';
  /// Khoa chuoi `mainFeatures`.
  static const String mainFeatures = 'mainFeatures';
  /// Khoa chuoi `tools`.
  static const String tools = 'tools';
  /// Khoa chuoi `languageSection`.
  static const String languageSection = 'languageSection';
  /// Khoa chuoi `generalSection`.
  static const String generalSection = 'generalSection';
  /// Khoa chuoi `showEnglish`.
  static const String showEnglish = 'showEnglish';
  /// Khoa chuoi `showExplanations`.
  static const String showExplanations = 'showExplanations';
  /// Khoa chuoi `shuffleOptions`.
  static const String shuffleOptions = 'shuffleOptions';
  /// Khoa chuoi `examTimer`.
  static const String examTimer = 'examTimer';
  /// Khoa chuoi `clearHistory`.
  static const String clearHistory = 'clearHistory';
  /// Khoa chuoi `clearWrongAnswers`.
  static const String clearWrongAnswers = 'clearWrongAnswers';
  /// Khoa chuoi `totalAnswered`.
  static const String totalAnswered = 'totalAnswered';
  /// Khoa chuoi `averageAccuracy`.
  static const String averageAccuracy = 'averageAccuracy';
  /// Khoa chuoi `sessionsCount`.
  static const String sessionsCount = 'sessionsCount';
  /// Khoa chuoi `bestStreak`.
  static const String bestStreak = 'bestStreak';
  /// Khoa chuoi `progressByLevel`.
  static const String progressByLevel = 'progressByLevel';
  /// Khoa chuoi `close`.
  static const String close = 'close';
  /// Khoa chuoi `reviewWrong`.
  static const String reviewWrong = 'reviewWrong';
  /// Khoa chuoi `tryAgain`.
  static const String tryAgain = 'tryAgain';
  /// Khoa chuoi `wrongCount`.
  static const String wrongCount = 'wrongCount';
  /// Khoa chuoi `correctCount`.
  static const String correctCount = 'correctCount';
  /// Khoa chuoi `appSubtitle`.
  static const String appSubtitle = 'appSubtitle';
  /// Khoa chuoi `openSettings`.
  static const String openSettings = 'openSettings';
  /// Khoa chuoi `start`.
  static const String start = 'start';
  /// Khoa chuoi `questionCount`.
  static const String questionCount = 'questionCount';
  /// Khoa chuoi `noWrongQuestions`.
  static const String noWrongQuestions = 'noWrongQuestions';
  /// Khoa chuoi `result`.
  static const String result = 'result';
  /// Khoa chuoi `showAnswer`.
  static const String showAnswer = 'showAnswer';
  /// Khoa chuoi `startExam`.
  static const String startExam = 'startExam';
  /// Khoa chuoi `practiceMode`.
  static const String practiceMode = 'practiceMode';
  /// Khoa chuoi `examMode`.
  static const String examMode = 'examMode';
  /// Khoa chuoi `statsMode`.
  static const String statsMode = 'statsMode';
  /// Khoa chuoi `examSettingsSection`.
  static const String examSettingsSection = 'examSettingsSection';
  /// Khoa chuoi `examDuration`.
  static const String examDuration = 'examDuration';
  /// Khoa chuoi `minutes`.
  static const String minutes = 'minutes';
  /// Khoa chuoi `saveSuccess`.
  static const String saveSuccess = 'saveSuccess';
  /// Khoa chuoi `saveFailed`.
  static const String saveFailed = 'saveFailed';
  /// Khoa chuoi `dataCleared`.
  static const String dataCleared = 'dataCleared';
  /// Khoa chuoi `blockProgress`.
  static const String blockProgress = 'blockProgress';
  /// Khoa chuoi `questions`.
  static const String questions = 'questions';
  /// Khoa chuoi `blocks` (so khoi chu de).
  static const String blocks = 'blocks';

  // ------------------------------------------------------------------
  // Cac ban anh xa
  // ------------------------------------------------------------------

  /// Bản ánh xạ viMap.
  static const Map<String, String> viMap = <String, String>{
    appTitle: 'Flutter Quizizz',
    home: 'Trang chủ',
    practice: 'Luyện tập',
    exam: 'Thi thử',
    wrongRetry: 'Ôn lại câu sai',
    stats: 'Thống kê',
    settings: 'Cài đặt',
    loading: 'Đang tải...',
    errorTitle: 'Đã xảy ra lỗi',
    errorBody: 'Không thể tải dữ liệu câu hỏi. Vui lòng thử lại.',
    emptyTitle: 'Chưa có dữ liệu',
    emptyBody: 'Bạn chưa có câu sai nào. Hãy làm bài để bắt đầu!',
    retry: 'Thử lại',
    backToHome: 'Về trang chủ',
    next: 'Tiếp theo',
    submit: 'Nộp bài',
    score: 'Điểm',
    correct: 'Đúng',
    incorrect: 'Sai',
    timeUp: 'Hết giờ!',
    question: 'Câu',
    of: 'trên',
    languageKey: 'Ngôn ngữ',
    languageLabel: 'Ngôn ngữ',
    resetData: 'Xóa dữ liệu',
    confirmDelete: 'Bạn có chắc muốn xóa dữ liệu này không?',
    previous: 'Trước',
    finish: 'Hoàn thành',
    correctAnswer: 'Đáp án đúng',
    yourAnswer: 'Bạn chọn',
    explanation: 'Giải thích',
    time: 'Thời gian',
    accuracy: 'Tỉ lệ đúng',
    topic: 'Chủ đề',
    source: 'Nguồn',
    code: 'Mã câu',
    you: 'Bạn',
    bilingual: 'Song ngữ',
    levelRemember: 'Nhớ',
    levelUnderstand: 'Hiểu',
    levelApply: 'Vận dụng',
    mainFeatures: 'Chức năng chính',
    tools: 'Công cụ',
    languageSection: 'Ngôn ngữ hiển thị',
    generalSection: 'Tuỳ chọn khác',
    showEnglish: 'Hiển thị bản tiếng Anh',
    showExplanations: 'Hiển thị giải thích',
    shuffleOptions: 'Xáo trộn đáp án',
    examTimer: 'Đếm ngược trong chế độ thi',
    clearHistory: 'Xóa lịch sử làm bài',
    clearWrongAnswers: 'Xóa danh sách câu sai',
    totalAnswered: 'Tổng câu đã làm',
    averageAccuracy: 'Độ chính xác TB',
    sessionsCount: 'Số bài đã làm',
    bestStreak: 'Chuỗi đúng tốt nhất',
    progressByLevel: 'Tiến độ theo cấp độ',
    close: 'Đóng',
    reviewWrong: 'Xem câu sai',
    tryAgain: 'Làm lại',
    wrongCount: 'Sai',
    correctCount: 'Đúng',
    appSubtitle: 'Ứng dụng ôn tập trắc nghiệm song ngữ 300 câu về Flutter',
    openSettings: 'Mở cài đặt',
    start: 'Bắt đầu',
    questionCount: 'Số câu',
    noWrongQuestions: 'Bạn chưa có câu sai nào. Hãy làm bài để bắt đầu!',
    result: 'Kết quả',
    showAnswer: 'Xem đáp án',
    startExam: 'Bắt đầu thi',
    practiceMode: 'Luyện tập',
    examMode: 'Thi thử',
    statsMode: 'Thống kê',
    examSettingsSection: 'Cấu hình bài thi',
    examDuration: 'Thời gian thi',
    minutes: 'phút',
    saveSuccess: 'Đã lưu cài đặt.',
    saveFailed: 'Không thể lưu cài đặt. Vui lòng thử lại.',
    dataCleared: 'Đã xóa dữ liệu.',
    blockProgress: 'Tiến độ theo 20 khối',
    questions: 'câu',
    blocks: 'khối',
  };

  /// Bản ánh xạ enMap.
  static const Map<String, String> enMap = <String, String>{
    appTitle: 'Flutter Quizizz',
    home: 'Home',
    practice: 'Practice',
    exam: 'Mock Exam',
    wrongRetry: 'Review Wrong Answers',
    stats: 'Statistics',
    settings: 'Settings',
    loading: 'Loading...',
    errorTitle: 'Something went wrong',
    errorBody: 'We could not load the question data. Please try again.',
    emptyTitle: 'No data yet',
    emptyBody: 'You have no wrong answers yet. Take a quiz to get started!',
    retry: 'Retry',
    backToHome: 'Back to Home',
    next: 'Next',
    submit: 'Submit',
    score: 'Score',
    correct: 'Correct',
    incorrect: 'Incorrect',
    timeUp: 'Time\'s up!',
    question: 'Question',
    of: 'of',
    languageKey: 'Language',
    languageLabel: 'Language',
    resetData: 'Reset Data',
    confirmDelete: 'Are you sure you want to delete this data?',
    previous: 'Previous',
    finish: 'Finish',
    correctAnswer: 'Correct Answer',
    yourAnswer: 'Your Answer',
    explanation: 'Explanation',
    time: 'Time',
    accuracy: 'Accuracy',
    topic: 'Topic',
    source: 'Source',
    code: 'Code',
    you: 'You',
    bilingual: 'Bilingual',
    levelRemember: 'Remember',
    levelUnderstand: 'Understand',
    levelApply: 'Apply',
    mainFeatures: 'Main Features',
    tools: 'Tools',
    languageSection: 'Display Language',
    generalSection: 'General Options',
    showEnglish: 'Show English Text',
    showExplanations: 'Show Explanations',
    shuffleOptions: 'Shuffle Options',
    examTimer: 'Countdown Timer in Exam Mode',
    clearHistory: 'Clear Quiz History',
    clearWrongAnswers: 'Clear Wrong Answers',
    totalAnswered: 'Questions Answered',
    averageAccuracy: 'Average Accuracy',
    sessionsCount: 'Sessions',
    bestStreak: 'Best Streak',
    progressByLevel: 'Progress by Level',
    close: 'Close',
    reviewWrong: 'Review Wrong Answers',
    tryAgain: 'Try Again',
    wrongCount: 'Wrong',
    correctCount: 'Correct',
    appSubtitle: 'A bilingual 300-question Flutter quiz app',
    openSettings: 'Open Settings',
    start: 'Start',
    questionCount: 'Question Count',
    noWrongQuestions: 'You have no wrong answers yet. Take a quiz to get started!',
    result: 'Result',
    showAnswer: 'Show Answer',
    startExam: 'Start Exam',
    practiceMode: 'Practice',
    examMode: 'Mock Exam',
    statsMode: 'Statistics',
    examSettingsSection: 'Exam Settings',
    examDuration: 'Exam Duration',
    minutes: 'minutes',
    saveSuccess: 'Settings saved.',
    saveFailed: 'Could not save settings. Please try again.',
    dataCleared: 'Data cleared.',
    blockProgress: 'Progress by 20 Blocks',
    questions: 'questions',
    blocks: 'blocks',
  };

  /// Bản ánh xạ bilingualMap.
  static const Map<String, String> bilingualMap = <String, String>{
    appTitle: 'Flutter Quizizz / Flutter Quizizz',
    home: 'Trang chủ / Home',
    practice: 'Luyện tập / Practice',
    exam: 'Thi thử / Mock Exam',
    wrongRetry: 'Ôn lại câu sai / Review Wrong Answers',
    stats: 'Thống kê / Statistics',
    settings: 'Cài đặt / Settings',
    loading: 'Đang tải... / Loading...',
    errorTitle: 'Đã xảy ra lỗi / Something went wrong',
    errorBody: 'Không thể tải dữ liệu câu hỏi. Vui lòng thử lại. / We could not load the question data. Please try again.',
    emptyTitle: 'Chưa có dữ liệu / No data yet',
    emptyBody: 'Bạn chưa có câu sai nào. Hãy làm bài để bắt đầu! / You have no wrong answers yet. Take a quiz to get started!',
    retry: 'Thử lại / Retry',
    backToHome: 'Về trang chủ / Back to Home',
    next: 'Tiếp theo / Next',
    submit: 'Nộp bài / Submit',
    score: 'Điểm / Score',
    correct: 'Đúng / Correct',
    incorrect: 'Sai / Incorrect',
    timeUp: 'Hết giờ! / Time\'s up!',
    question: 'Câu / Question',
    of: 'trên / of',
    languageKey: 'Ngôn ngữ / Language',
    languageLabel: 'Ngôn ngữ / Language',
    resetData: 'Xóa dữ liệu / Reset Data',
    confirmDelete: 'Bạn có chắc muốn xóa dữ liệu này không? / Are you sure you want to delete this data?',
    previous: 'Trước / Previous',
    finish: 'Hoàn thành / Finish',
    correctAnswer: 'Đáp án đúng / Correct Answer',
    yourAnswer: 'Bạn chọn / Your Answer',
    explanation: 'Giải thích / Explanation',
    time: 'Thời gian / Time',
    accuracy: 'Tỉ lệ đúng / Accuracy',
    topic: 'Chủ đề / Topic',
    source: 'Nguồn / Source',
    code: 'Mã câu / Code',
    you: 'Bạn / You',
    bilingual: 'Song ngữ / Bilingual',
    levelRemember: 'Nhớ / Remember',
    levelUnderstand: 'Hiểu / Understand',
    levelApply: 'Vận dụng / Apply',
    mainFeatures: 'Chức năng chính / Main Features',
    tools: 'Công cụ / Tools',
    languageSection: 'Ngôn ngữ hiển thị / Display Language',
    generalSection: 'Tuỳ chọn khác / General Options',
    showEnglish: 'Hiển thị bản tiếng Anh / Show English Text',
    showExplanations: 'Hiển thị giải thích / Show Explanations',
    shuffleOptions: 'Xáo trộn đáp án / Shuffle Options',
    examTimer: 'Đếm ngược trong chế độ thi / Countdown Timer in Exam Mode',
    clearHistory: 'Xóa lịch sử làm bài / Clear Quiz History',
    clearWrongAnswers: 'Xóa danh sách câu sai / Clear Wrong Answers',
    totalAnswered: 'Tổng câu đã làm / Questions Answered',
    averageAccuracy: 'Độ chính xác TB / Average Accuracy',
    sessionsCount: 'Số bài đã làm / Sessions',
    bestStreak: 'Chuỗi đúng tốt nhất / Best Streak',
    progressByLevel: 'Tiến độ theo cấp độ / Progress by Level',
    close: 'Đóng / Close',
    reviewWrong: 'Xem câu sai / Review Wrong Answers',
    tryAgain: 'Làm lại / Try Again',
    wrongCount: 'Sai / Wrong',
    correctCount: 'Đúng / Correct',
    appSubtitle: 'Ứng dụng ôn tập trắc nghiệm song ngữ 300 câu về Flutter / A bilingual 300-question Flutter quiz app',
    openSettings: 'Mở cài đặt / Open Settings',
    start: 'Bắt đầu / Start',
    questionCount: 'Số câu / Question Count',
    noWrongQuestions: 'Bạn chưa có câu sai nào. Hãy làm bài để bắt đầu! / You have no wrong answers yet. Take a quiz to get started!',
    result: 'Kết quả / Result',
    showAnswer: 'Xem đáp án / Show Answer',
    startExam: 'Bắt đầu thi / Start Exam',
    practiceMode: 'Luyện tập / Practice',
    examMode: 'Thi thử / Mock Exam',
    statsMode: 'Thống kê / Statistics',
    examSettingsSection: 'Cấu hình bài thi / Exam Settings',
    examDuration: 'Thời gian thi / Exam Duration',
    minutes: 'phút / minutes',
    saveSuccess: 'Đã lưu cài đặt. / Settings saved.',
    saveFailed: 'Không thể lưu cài đặt. Vui lòng thử lại. / Could not save settings. Please try again.',
    dataCleared: 'Đã xóa dữ liệu. / Data cleared.',
    blockProgress: 'Tiến độ theo 20 khối / Progress by 20 Blocks',
    questions: 'câu / questions',
    blocks: 'khối / blocks',
  };

  // ------------------------------------------------------------------
  // Truy cap chuoi
  // ------------------------------------------------------------------

  /// Ban anh xa tuong ung voi ngon ngu hien tai.
  Map<String, String> get map {
    switch (language) {
      case AppLanguage.vi:
        return viMap;
      case AppLanguage.en:
        return enMap;
      case AppLanguage.bilingual:
        return bilingualMap;
    }
  }

  /// Tra ve chuoi theo khoa [key].
  ///
  /// Neu khoa khong ton tai trong ban anh xa thi tra ve chinh [key] de de
  /// phat hien loi khi phat trien.
  String call(String key) => map[key] ?? key;

  /// Tra ve chuoi theo khoa [key], co gia tri du phong [fallback].
  String t(String key, {String? fallback}) => map[key] ?? fallback ?? key;

  /// Tu dong chon chuoi theo ngon ngu hien tai.
  String pick(String viValue, String enValue) {
    return language == AppLanguage.en ? enValue : viValue;
  }

  /// Ghep chuoi tien do cau hoi, vi du `Cau 3/20` hoac `Question 3/20`.
  String questionProgress(int current, int total) {
    return '${call(AppStrings.question)} $current/$total';
  }
}

/// Tien ich doc chuoi: `strings.home` tra ve gia tri da dich theo ngon ngu.
///
/// Dung extension (thay vi getter truc tiep trong lop) vi ten khoa chuoi da
/// la hang `static` cung ten.
extension AppStringsX on AppStrings {
  /// Gia tri da dich cua khoa `appTitle`.
  String get appTitle => call(AppStrings.appTitle);
  /// Gia tri da dich cua khoa `home`.
  String get home => call(AppStrings.home);
  /// Gia tri da dich cua khoa `practice`.
  String get practice => call(AppStrings.practice);
  /// Gia tri da dich cua khoa `exam`.
  String get exam => call(AppStrings.exam);
  /// Gia tri da dich cua khoa `wrongRetry`.
  String get wrongRetry => call(AppStrings.wrongRetry);
  /// Gia tri da dich cua khoa `stats`.
  String get stats => call(AppStrings.stats);
  /// Gia tri da dich cua khoa `settings`.
  String get settings => call(AppStrings.settings);
  /// Gia tri da dich cua khoa `loading`.
  String get loading => call(AppStrings.loading);
  /// Gia tri da dich cua khoa `errorTitle`.
  String get errorTitle => call(AppStrings.errorTitle);
  /// Gia tri da dich cua khoa `errorBody`.
  String get errorBody => call(AppStrings.errorBody);
  /// Gia tri da dich cua khoa `emptyTitle`.
  String get emptyTitle => call(AppStrings.emptyTitle);
  /// Gia tri da dich cua khoa `emptyBody`.
  String get emptyBody => call(AppStrings.emptyBody);
  /// Gia tri da dich cua khoa `retry`.
  String get retry => call(AppStrings.retry);
  /// Gia tri da dich cua khoa `backToHome`.
  String get backToHome => call(AppStrings.backToHome);
  /// Gia tri da dich cua khoa `next`.
  String get next => call(AppStrings.next);
  /// Gia tri da dich cua khoa `submit`.
  String get submit => call(AppStrings.submit);
  /// Gia tri da dich cua khoa `score`.
  String get score => call(AppStrings.score);
  /// Gia tri da dich cua khoa `correct`.
  String get correct => call(AppStrings.correct);
  /// Gia tri da dich cua khoa `incorrect`.
  String get incorrect => call(AppStrings.incorrect);
  /// Gia tri da dich cua khoa `timeUp`.
  String get timeUp => call(AppStrings.timeUp);
  /// Gia tri da dich cua khoa `question`.
  String get question => call(AppStrings.question);
  /// Gia tri da dich cua khoa `of`.
  String get of => call(AppStrings.of);
  /// Gia tri da dich cua khoa `languageKey`.
  String get languageKey => call(AppStrings.languageKey);
  /// Gia tri da dich cua khoa `languageLabel`.
  String get languageLabel => call(AppStrings.languageLabel);
  /// Gia tri da dich cua khoa `resetData`.
  String get resetData => call(AppStrings.resetData);
  /// Gia tri da dich cua khoa `confirmDelete`.
  String get confirmDelete => call(AppStrings.confirmDelete);
  /// Gia tri da dich cua khoa `previous`.
  String get previous => call(AppStrings.previous);
  /// Gia tri da dich cua khoa `finish`.
  String get finish => call(AppStrings.finish);
  /// Gia tri da dich cua khoa `correctAnswer`.
  String get correctAnswer => call(AppStrings.correctAnswer);
  /// Gia tri da dich cua khoa `yourAnswer`.
  String get yourAnswer => call(AppStrings.yourAnswer);
  /// Gia tri da dich cua khoa `explanation`.
  String get explanation => call(AppStrings.explanation);
  /// Gia tri da dich cua khoa `time`.
  String get time => call(AppStrings.time);
  /// Gia tri da dich cua khoa `accuracy`.
  String get accuracy => call(AppStrings.accuracy);
  /// Gia tri da dich cua khoa `topic`.
  String get topic => call(AppStrings.topic);
  /// Gia tri da dich cua khoa `source`.
  String get source => call(AppStrings.source);
  /// Gia tri da dich cua khoa `code`.
  String get code => call(AppStrings.code);
  /// Gia tri da dich cua khoa `you`.
  String get you => call(AppStrings.you);
  /// Gia tri da dich cua khoa `bilingual`.
  String get bilingual => call(AppStrings.bilingual);
  /// Gia tri da dich cua khoa `levelRemember`.
  String get levelRemember => call(AppStrings.levelRemember);
  /// Gia tri da dich cua khoa `levelUnderstand`.
  String get levelUnderstand => call(AppStrings.levelUnderstand);
  /// Gia tri da dich cua khoa `levelApply`.
  String get levelApply => call(AppStrings.levelApply);
  /// Gia tri da dich cua khoa `mainFeatures`.
  String get mainFeatures => call(AppStrings.mainFeatures);
  /// Gia tri da dich cua khoa `tools`.
  String get tools => call(AppStrings.tools);
  /// Gia tri da dich cua khoa `languageSection`.
  String get languageSection => call(AppStrings.languageSection);
  /// Gia tri da dich cua khoa `generalSection`.
  String get generalSection => call(AppStrings.generalSection);
  /// Gia tri da dich cua khoa `showEnglish`.
  String get showEnglish => call(AppStrings.showEnglish);
  /// Gia tri da dich cua khoa `showExplanations`.
  String get showExplanations => call(AppStrings.showExplanations);
  /// Gia tri da dich cua khoa `shuffleOptions`.
  String get shuffleOptions => call(AppStrings.shuffleOptions);
  /// Gia tri da dich cua khoa `examTimer`.
  String get examTimer => call(AppStrings.examTimer);
  /// Gia tri da dich cua khoa `clearHistory`.
  String get clearHistory => call(AppStrings.clearHistory);
  /// Gia tri da dich cua khoa `clearWrongAnswers`.
  String get clearWrongAnswers => call(AppStrings.clearWrongAnswers);
  /// Gia tri da dich cua khoa `totalAnswered`.
  String get totalAnswered => call(AppStrings.totalAnswered);
  /// Gia tri da dich cua khoa `averageAccuracy`.
  String get averageAccuracy => call(AppStrings.averageAccuracy);
  /// Gia tri da dich cua khoa `sessionsCount`.
  String get sessionsCount => call(AppStrings.sessionsCount);
  /// Gia tri da dich cua khoa `bestStreak`.
  String get bestStreak => call(AppStrings.bestStreak);
  /// Gia tri da dich cua khoa `progressByLevel`.
  String get progressByLevel => call(AppStrings.progressByLevel);
  /// Gia tri da dich cua khoa `close`.
  String get close => call(AppStrings.close);
  /// Gia tri da dich cua khoa `reviewWrong`.
  String get reviewWrong => call(AppStrings.reviewWrong);
  /// Gia tri da dich cua khoa `tryAgain`.
  String get tryAgain => call(AppStrings.tryAgain);
  /// Gia tri da dich cua khoa `wrongCount`.
  String get wrongCount => call(AppStrings.wrongCount);
  /// Gia tri da dich cua khoa `correctCount`.
  String get correctCount => call(AppStrings.correctCount);
  /// Gia tri da dich cua khoa `appSubtitle`.
  String get appSubtitle => call(AppStrings.appSubtitle);
  /// Gia tri da dich cua khoa `openSettings`.
  String get openSettings => call(AppStrings.openSettings);
  /// Gia tri da dich cua khoa `start`.
  String get start => call(AppStrings.start);
  /// Gia tri da dich cua khoa `questionCount`.
  String get questionCount => call(AppStrings.questionCount);
  /// Gia tri da dich cua khoa `noWrongQuestions`.
  String get noWrongQuestions => call(AppStrings.noWrongQuestions);
  /// Gia tri da dich cua khoa `result`.
  String get result => call(AppStrings.result);
  /// Gia tri da dich cua khoa `showAnswer`.
  String get showAnswer => call(AppStrings.showAnswer);
  /// Gia tri da dich cua khoa `startExam`.
  String get startExam => call(AppStrings.startExam);
  /// Gia tri da dich cua khoa `practiceMode`.
  String get practiceMode => call(AppStrings.practiceMode);
  /// Gia tri da dich cua khoa `examMode`.
  String get examMode => call(AppStrings.examMode);
  /// Gia tri da dich cua khoa `statsMode`.
  String get statsMode => call(AppStrings.statsMode);
  /// Gia tri da dich cua khoa `examSettingsSection`.
  String get examSettingsSection => call(AppStrings.examSettingsSection);
  /// Gia tri da dich cua khoa `examDuration`.
  String get examDuration => call(AppStrings.examDuration);
  /// Gia tri da dich cua khoa `minutes`.
  String get minutes => call(AppStrings.minutes);
  /// Gia tri da dich cua khoa `saveSuccess`.
  String get saveSuccess => call(AppStrings.saveSuccess);
  /// Gia tri da dich cua khoa `saveFailed`.
  String get saveFailed => call(AppStrings.saveFailed);
  /// Gia tri da dich cua khoa `dataCleared`.
  String get dataCleared => call(AppStrings.dataCleared);
  /// Gia tri da dich cua khoa `blockProgress`.
  String get blockProgress => call(AppStrings.blockProgress);
  /// Gia tri da dich cua khoa `questions`.
  String get questions => call(AppStrings.questions);
  /// Gia tri da dich cua khoa `blocks`.
  String get blocks => call(AppStrings.blocks);
}
