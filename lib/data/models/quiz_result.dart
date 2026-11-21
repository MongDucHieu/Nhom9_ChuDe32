/// Model cấu hình ứng dụng.
///
/// Lớp [QuizResult] nằm trong `question.dart` cùng các model câu hỏi; file này
/// re-export để các nơi đang import `quiz_result.dart` vẫn chạy được.
library;

export 'question.dart' show QuizResult;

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

  /// Chuyển từ JSON, xử lý an toàn với giá trị null.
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
