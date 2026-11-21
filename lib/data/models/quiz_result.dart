/// Model lưu kết quả một phiên làm bài.
library;

/// Kết quả làm bài của người dùng.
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

  /// Chuyển từ JSON.
  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      id: (json['id'] ?? '').toString(),
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ?? DateTime.now(),
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      correctCount: (json['correctCount'] as num?)?.toInt() ?? 0,
      mode: (json['mode'] ?? 'practice').toString(),
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      wrongQuestionIds: (json['wrongQuestionIds'] as List<dynamic>?)
              ?.map((dynamic e) => e.toString())
              .toList(growable: false) ??
          const <String>[],
      answers: (json['answers'] as Map<String, dynamic>? ?? const <String, dynamic>{})
          .map((String key, dynamic value) => MapEntry<String, String>(key, value.toString())),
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
  String toString() => 'QuizResult($id, $correctCount/$totalQuestions, mode: $mode)';
}

/// Cấu hình hiển thị/thuật toán cho ứng dụng.
class AppSettings {
  /// Tạo cấu hình.
  const AppSettings({
    this.languageCode = 'vi',
    this.showEnglish = true,
    this.showExplanations = true,
    this.shuffleOptions = false,
    this.examTimerEnabled = true,
  });

  /// Mã ngôn ngữ hiện tại.
  final String languageCode;

  /// Có hiển thị bản tiếng Anh không.
  final bool showEnglish;

  /// Có hiển thị giải thích sau khi trả lời không.
  final bool showExplanations;

  /// Có xáo trộn thứ tự đáp án không.
  final bool shuffleOptions;

  /// Có bật đếm ngược ở chế độ thi không.
  final bool examTimerEnabled;

  /// Tạo bản sao với các thay đổi tuỳ ý.
  AppSettings copyWith({
    String? languageCode,
    bool? showEnglish,
    bool? showExplanations,
    bool? shuffleOptions,
    bool? examTimerEnabled,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      showEnglish: showEnglish ?? this.showEnglish,
      showExplanations: showExplanations ?? this.showExplanations,
      shuffleOptions: shuffleOptions ?? this.shuffleOptions,
      examTimerEnabled: examTimerEnabled ?? this.examTimerEnabled,
    );
  }

  /// Chuyển từ JSON.
  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      languageCode: (json['languageCode'] ?? 'vi').toString(),
      showEnglish: (json['showEnglish'] as bool?) ?? true,
      showExplanations: (json['showExplanations'] as bool?) ?? true,
      shuffleOptions: (json['shuffleOptions'] as bool?) ?? false,
      examTimerEnabled: (json['examTimerEnabled'] as bool?) ?? true,
    );
  }

  /// Chuyển sang JSON.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'languageCode': languageCode,
        'showEnglish': showEnglish,
        'showExplanations': showExplanations,
        'shuffleOptions': shuffleOptions,
        'examTimerEnabled': examTimerEnabled,
      };
}
