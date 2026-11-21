/// Model kết quả một bài làm trắc nghiệm + model cấu hình ứng dụng.
///
/// File này chứa riêng model [QuizResult] theo đúng sơ đồ cấu trúc 3 tầng
/// của kế hoạch (`lib/data/models/quiz_result.dart` — "kết quả 1 bài làm").
///
/// [AppSettings] cũng nằm ở đây vì kế hoạch không quy định thêm file model
/// riêng cho cấu hình; nó thuộc nhóm "mô hình dữ liệu của tầng data" và được
/// lưu cùng khoá `settings` trong `shared_preferences`.
library;

/// Kết quả làm bài của người dùng.
///
/// Lưu xuống máy qua khoá `history_list` trong `shared_preferences`.
class QuizResult {
  /// Tạo kết quả.
  const QuizResult({
    required this.id,
    required this.timestamp,
    required this.totalQuestions,
    required this.correctCount,
    required this.mode,
    this.durationSeconds = 0,
    this.wrongQuestionIds = const <String>[],
    this.answers = const <String, String>{},
  });

  /// Định danh duy nhất của phiên.
  final String id;

  /// Thời điểm hoàn thành.
  final DateTime timestamp;

  /// Tổng số câu đã trả lời.
  final int totalQuestions;

  /// Số câu trả lời đúng.
  final int correctCount;

  /// Chế độ làm bài: `practice` hoặc `exam`.
  final String mode;

  /// Thời gian làm bài (giây).
  final int durationSeconds;

  /// Danh sách mã câu sai.
  final List<String> wrongQuestionIds;

  /// Bản đồ mã câu -> nhãn đáp án đã chọn.
  final Map<String, String> answers;

  /// Số câu sai.
  int get wrongCount => totalQuestions - correctCount;

  /// Tỉ lệ đúng trong khoảng 0..1.
  double get accuracy => totalQuestions == 0 ? 0 : correctCount / totalQuestions;

  /// Điểm theo thang 10.
  double get score => accuracy * 10;

  /// Chuyển từ JSON, xử lý an toàn với giá trị null.
  ///
  /// Trả về `null` nếu [json] không phải map hoặc thiếu `id`, nhờ vậy một
  /// phần tử hỏng trong lịch sử không làm hỏng cả danh sách.
  static QuizResult? tryFromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final String id = (json['id'] ?? '').toString();
    if (id.isEmpty) return null;
    return QuizResult.fromJson(json);
  }

  /// Chuyển từ JSON.
  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      id: (json['id'] ?? '').toString(),
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ??
          DateTime.now(),
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      mode: (json['mode'] ?? 'practice').toString(),
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      wrongQuestionIds: (json['wrongQuestionIds'] as List<dynamic>?)
              ?.map((dynamic e) => e.toString())
              .toList(growable: false) ??
          const <String>[],
      answers: (json['answers'] as Map<String, dynamic>? ??
              const <String, dynamic>{})
          .map((String key, dynamic value) =>
              MapEntry<String, String>(key, value.toString())),
    );
  }

  /// Chuyển sang JSON.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'totalQuestions': totalQuestions,
        'correctCount': correctCount,
        'mode': mode,
        'durationSeconds': durationSeconds,
        'wrongQuestionIds': wrongQuestionIds,
        'answers': answers,
      };

  @override
  String toString() =>
      'QuizResult($id, $correctCount/$totalQuestions, mode: $mode)';
}

/// Cấu hình hiển thị / thuật toán cho ứng dụng.
///
/// Lưu xuống máy qua khoá `settings` trong `shared_preferences`.
class AppSettings {
  /// Tạo cấu hình.
  const AppSettings({
    this.languageCode = 'vi',
    this.showEnglish = true,
    this.showExplanations = true,
    this.shuffleOptions = false,
    this.examTimerEnabled = true,
    this.examQuestionCount = defaultExamQuestionCount,
    this.examDurationMinutes = defaultExamDurationMinutes,
  });

  /// Số câu mặc định của một bài thi.
  static const int defaultExamQuestionCount = 20;

  /// Số phút mặc định của một bài thi.
  static const int defaultExamDurationMinutes = 30;

  /// Mã ngôn ngữ hiện tại.
  final String languageCode;

  /// Có hiển thị bản tiếng Anh không.
  final bool showEnglish;

  /// Có hiển thị giải thích sau khi trả lời không.
  final bool showExplanations;

  /// Có xáo trộn thứ tự đáp án không.
  final bool shuffleOptions;

  /// Có bật đếm ngược khi thi không.
  final bool examTimerEnabled;

  /// Số câu của một bài thi.
  final int examQuestionCount;

  /// Số phút cho một bài thi.
  final int examDurationMinutes;

  /// Tạo bản sao với các thay đổi tuỳ ý.
  AppSettings copyWith({
    String? languageCode,
    bool? showEnglish,
    bool? showExplanations,
    bool? shuffleOptions,
    bool? examTimerEnabled,
    int? examQuestionCount,
    int? examDurationMinutes,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      showEnglish: showEnglish ?? this.showEnglish,
      showExplanations: showExplanations ?? this.showExplanations,
      shuffleOptions: shuffleOptions ?? this.shuffleOptions,
      examTimerEnabled: examTimerEnabled ?? this.examTimerEnabled,
      examQuestionCount: examQuestionCount ?? this.examQuestionCount,
      examDurationMinutes: examDurationMinutes ?? this.examDurationMinutes,
    );
  }

  /// Chuyển từ JSON, xử lý an toàn với giá trị null và giá trị ngoài khoảng hợp lệ.
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      languageCode: (json['languageCode'] ?? json['language'] ?? 'vi').toString(),
      showEnglish: (json['showEnglish'] as bool?) ?? true,
      showExplanations: (json['showExplanations'] as bool?) ?? true,
      shuffleOptions: (json['shuffleOptions'] as bool?) ?? false,
      examTimerEnabled: (json['examTimerEnabled'] as bool?) ?? true,
      examQuestionCount: _sanitizeCount(
        json['examQuestionCount'] ?? json['exam_question_count'],
        defaultExamQuestionCount,
        min: 1,
        max: 300,
      ),
      examDurationMinutes: _sanitizeCount(
        json['examDurationMinutes'] ?? json['exam_duration_minutes'],
        defaultExamDurationMinutes,
        min: 1,
        max: 180,
      ),
    );
  }

  /// Chuyển sang JSON.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'languageCode': languageCode,
        'showEnglish': showEnglish,
        'showExplanations': showExplanations,
        'shuffleOptions': shuffleOptions,
        'examTimerEnabled': examTimerEnabled,
        'examQuestionCount': examQuestionCount,
        'examDurationMinutes': examDurationMinutes,
      };

  /// Chuẩn hoá giá trị số lấy từ JSON, trả về [fallback] nếu không hợp lệ.
  static int _sanitizeCount(
    Object? raw,
    int fallback, {
    required int min,
    required int max,
  }) {
    if (raw is! num) return fallback;
    final int value = raw.toInt();
    if (value < min) return fallback;
    if (value > max) return fallback;
    return value;
  }
}
