/// Model câu hỏi trắc nghiệm song ngữ (Việt/Anh).
library;

import 'dart:convert';

/// Một tuỳ chọn đáp án.
class QuestionOption {
  /// Tạo tuỳ chọn với nhãn [label] (A, B, C, D...).
  const QuestionOption({required this.label, required this.vi, required this.en});

  /// Nhãn đáp án, ví dụ `A`.
  final String label;

  /// Nội dung tiếng Việt.
  final String vi;

  /// Nội dung tiếng Anh.
  final String en;

  /// Lấy nội dung theo [isVietnamese].
  String text(bool isVietnamese) => isVietnamese ? vi : en;

  /// Chuyển từ JSON.
  factory QuestionOption.fromJson(String label, Map<String, dynamic> json) {
    return QuestionOption(
      label: label,
      vi: (json['vi'] ?? '').toString(),
      en: (json['en'] ?? '').toString(),
    );
  }

  /// Chuyển sang JSON.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'label': label,
        'vi': vi,
        'en': en,
      };

  @override
  String toString() => 'QuestionOption($label, vi: $vi, en: $en)';
}

/// Một câu hỏi trắc nghiệm đầy đủ.
class Question {
  /// Tạo câu hỏi.
  const Question({
    required this.id,
    required this.number,
    required this.viQuestion,
    required this.enQuestion,
    required this.options,
    required this.answer,
    this.answerTextVi,
    this.explanationVi,
    this.explanationEn,
    this.code,
    this.level,
    this.topicVi,
    this.topicEn,
    this.tier,
    this.importance,
    this.source,
  });

  /// Mã câu hỏi, ví dụ `K01-001`.
  final String id;

  /// Số thứ tự câu hỏi trong bộ đề.
  final int number;

  /// Nội dung câu hỏi tiếng Việt.
  final String viQuestion;

  /// Nội dung câu hỏi tiếng Anh.
  final String enQuestion;

  /// Danh sách tuỳ chọn đáp án.
  final List<QuestionOption> options;

  /// Nhãn đáp án đúng, ví dụ `C`.
  final String answer;

  /// Nội dung đáp án đúng bằng tiếng Việt.
  final String? answerTextVi;

  /// Giải thích bằng tiếng Việt.
  final String? explanationVi;

  /// Giải thích bằng tiếng Anh.
  final String? explanationEn;

  /// Đoạn mã kèm theo câu hỏi (nếu có).
  final String? code;

  /// Cấp độ: `remember`, `understand`, `apply`.
  final String? level;

  /// Chủ đề tiếng Việt.
  final String? topicVi;

  /// Chủ đề tiếng Anh.
  final String? topicEn;

  /// Tầng kiến thức.
  final String? tier;

  /// Mức độ quan trọng.
  final String? importance;

  /// Nguồn tham khảo.
  final String? source;

  /// Nội dung câu hỏi theo [isVietnamese].
  String questionText(bool isVietnamese) => isVietnamese ? viQuestion : enQuestion;

  /// Giải thích theo [isVietnamese].
  String? explanation(bool isVietnamese) => isVietnamese ? explanationVi : explanationEn;

  /// Chủ đề theo [isVietnamese].
  String? topic(bool isVietnamese) => isVietnamese ? topicVi : topicEn;

  /// Tìm tuỳ chọn theo nhãn [label].
  QuestionOption? optionByLabel(String? label) {
    if (label == null) return null;
    for (final QuestionOption option in options) {
      if (option.label == label) return option;
    }
    return null;
  }

  /// Chuyển từ JSON thô của file `flutter_300_questions.json`.
  factory Question.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> rawOptions = (json['options'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
    final List<QuestionOption> options = rawOptions.entries
        .map((MapEntry<String, dynamic> e) => QuestionOption.fromJson(e.key, e.value as Map<String, dynamic>))
        .toList(growable: false);

    return Question(
      id: (json['code_id'] ?? 'Q-${json['number']}').toString(),
      number: (json['number'] as num?)?.toInt() ?? 0,
      viQuestion: (json['vi_question'] ?? '').toString(),
      enQuestion: (json['en_question'] ?? '').toString(),
      options: options,
      answer: (json['answer'] ?? '').toString(),
      answerTextVi: json['answer_text_vi']?.toString(),
      explanationVi: json['explanation_vi']?.toString(),
      explanationEn: json['explanation_en']?.toString(),
      code: json['code']?.toString(),
      level: json['level']?.toString(),
      topicVi: json['topic_vi']?.toString(),
      topicEn: json['topic_en']?.toString(),
      tier: json['tier']?.toString(),
      importance: json['importance']?.toString(),
      source: json['source']?.toString(),
    );
  }

  /// Chuyển sang JSON.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'code_id': id,
        'number': number,
        'vi_question': viQuestion,
        'en_question': enQuestion,
        'options': <String, dynamic>{
          for (final QuestionOption option in options) option.label: option.toJson(),
        },
        'answer': answer,
        'answer_text_vi': answerTextVi,
        'explanation_vi': explanationVi,
        'explanation_en': explanationEn,
        'code': code,
        'level': level,
        'topic_vi': topicVi,
        'topic_en': topicEn,
        'tier': tier,
        'importance': importance,
        'source': source,
      };

  @override
  String toString() => 'Question($id, #$number, answer: $answer)';
}

/// Tập hợp câu hỏi kèm metadata của bộ đề.
class QuestionBank {
  /// Tạo bộ câu hỏi.
  const QuestionBank({
    required this.questions,
    this.meta = const <String, dynamic>{},
    this.blocks = const <Map<String, dynamic>>[],
    this.levels = const <Map<String, dynamic>>[],
  });

  /// Danh sách câu hỏi.
  final List<Question> questions;

  /// Metadata của bộ đề.
  final Map<String, dynamic> meta;

  /// Danh sách khối/chủ đề.
  final List<Map<String, dynamic>> blocks;

  /// Danh sách cấp độ.
  final List<Map<String, dynamic>> levels;

  /// Tổng số câu hỏi.
  int get total => questions.length;

  /// Lọc câu hỏi theo cấp độ [level].
  List<Question> byLevel(String level) =>
      questions.where((Question q) => q.level == level).toList(growable: false);

  /// Lọc câu hỏi theo khối [block].
  List<Question> byBlock(int block) =>
      questions.where((Question q) => q.id.startsWith('K${block.toString().padLeft(2, '0')}-')).toList(growable: false);

  /// Phân tích toàn bộ nội dung file JSON.
  factory QuestionBank.fromJsonString(String source) {
    final Object? decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Question bank JSON must be a map');
    }
    final List<dynamic> rawQuestions = (decoded['questions'] as List<dynamic>?) ?? const <dynamic>[];
    return QuestionBank(
      questions: rawQuestions
          .whereType<Map<String, dynamic>>()
          .map(Question.fromJson)
          .toList(growable: false),
      meta: (decoded['meta'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
      blocks: (decoded['blocks'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .toList(growable: false) ??
          const <Map<String, dynamic>>[],
      levels: (decoded['levels'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .toList(growable: false) ??
          const <Map<String, dynamic>>[],
    );
  }
}
