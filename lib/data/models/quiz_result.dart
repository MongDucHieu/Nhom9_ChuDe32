/// Model cau hinh ung dung.
///
/// Lop [QuizResult] nam trong `question.dart` cung cac model cau hoi; file nay
/// re-export de cac noi dang import `quiz_result.dart` van chay duoc.
library;

export 'question.dart' show QuizResult;

/// Cau hinh hien thi/thuat toan cho ung dung.
class AppSettings {
  /// Tao cau hinh.
  const AppSettings({
    this.languageCode = 'vi',
    this.showEnglish = true,
    this.showExplanations = true,
    this.shuffleOptions = false,
    this.examTimerEnabled = true,
    this.examQuestionCount = defaultExamQuestionCount,
    this.examDurationMinutes = defaultExamDurationMinutes,
  });

  /// So cau mac dinh cua mot bai thi.
  static const int defaultExamQuestionCount = 20;

  /// So phut mac dinh cua mot bai thi.
  static const int defaultExamDurationMinutes = 30;

  /// Ma ngon ngu hien tai.
  final String languageCode;

  /// Co hien thi ban tieng Anh khong.
  final bool showEnglish;

  /// Co hien thi giai thich sau khi tra loi khong.
  final bool showExplanations;

  /// Co xao tron thu tu dap an khong.
  final bool shuffleOptions;

  /// Co bat dem nguoc o che do thi khong.
  final bool examTimerEnabled;

  /// So cau cua mot bai thi.
  final int examQuestionCount;

  /// So phut cho mot bai thi.
  final int examDurationMinutes;

  /// Tao ban sao voi cac thay doi tuy y.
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

  /// Chuyen tu JSON, xu ly an toan voi gia tri null va gia tri ngoai khoang hop le.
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

  /// Chuyen sang JSON.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'languageCode': languageCode,
        'showEnglish': showEnglish,
        'showExplanations': showExplanations,
        'shuffleOptions': shuffleOptions,
        'examTimerEnabled': examTimerEnabled,
        'examQuestionCount': examQuestionCount,
        'examDurationMinutes': examDurationMinutes,
      };

  /// Chuan hoa gia tri so lay tu JSON, tra ve [fallback] neu khong hop le.
  static int _sanitizeCount(Object? raw, int fallback, {required int min, required int max}) {
    if (raw is! num) return fallback;
    final int value = raw.toInt();
    if (value < min) return fallback;
    if (value > max) return fallback;
    return value;
  }
}
