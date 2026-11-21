/// Model dữ liệu cho bộ câu hỏi trắc nghiệm song ngữ (Việt/Anh).
///
/// Cấu trúc JSON thật của `assets/data/flutter_300_questions.json`:
///
/// ```json
/// {
///   "meta":    { "title": ..., "total_questions": 300, ... },
///   "levels":  [ { "key": "remember", "vi": "Nhớ", "en": "Remember" } ],
///   "blocks":  [ { "block": 1, "title_vi": ..., "count": 20, ... } ],
///   "questions": [
///     {
///       "vi_question": "...",
///       "en_question": "...",
///       "code": null,
///       "options": {
///         "A": { "vi": "final", "en": "final", "en_is_translation": false },
///         "B": { ... }, "C": { ... }, "D": { ... }
///       },
///       "code_id": "K01-001",
///       "level": "remember",
///       "level_vi": "Nhớ",
///       "number": 1,
///       "block": 1,
///       "topic_vi": "Ngôn ngữ Dart",
///       "topic_en": "The Dart language",
///       "tier": "Tầng 1 — Nền tảng (Foundations)",
///       "importance": "Bắt buộc",
///       "answer": "C",
///       "answer_text_vi": "const",
///       "explanation_vi": "...",
///       "explanation_en": "...",
///       "source": "https://dart.dev/language/variables"
///     }
///   ]
/// }
/// ```
library;

import 'dart:convert';

/// Một tuỳ chọn đáp án (A, B, C, D).
class QuestionOption {
  /// Tạo tuỳ chọn với nhãn [label] và nội dung hai ngôn ngữ.
  const QuestionOption({
    required this.label,
    required this.vi,
    required this.en,
    this.enIsTranslation = false,
  });

  /// Nhãn đáp án, ví dụ `A`.
  final String label;

  /// Nội dung tiếng Việt.
  final String vi;

  /// Nội dung tiếng Anh.
  final String en;

  /// Nội dung tiếng Anh có phải bản dịch của tiếng Việt hay không.
  final bool enIsTranslation;

  /// Lấy nội dung theo [isVietnamese].
  String text(bool isVietnamese) => isVietnamese ? vi : en;

  /// Chuyển từ JSON, xử lý an toàn với giá trị null.
  ///
  /// Trả về `null` nếu [json] không phải là một map hợp lệ.
  static QuestionOption? tryFromJson(String label, Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final String vi = (json['vi'] ?? '').toString();
    final String en = (json['en'] ?? '').toString();
    if (vi.isEmpty && en.isEmpty) return null;
    return QuestionOption(
      label: label,
      vi: vi,
      en: en,
      enIsTranslation: (json['en_is_translation'] as bool?) ?? false,
    );
  }

  /// Chuyển từ JSON.
  factory QuestionOption.fromJson(String label, Map<String, dynamic> json) {
    return QuestionOption(
      label: label,
      vi: (json['vi'] ?? '').toString(),
      en: (json['en'] ?? '').toString(),
      enIsTranslation: (json['en_is_translation'] as bool?) ?? false,
    );
  }

  /// Chuyển sang JSON.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'vi': vi,
        'en': en,
        'en_is_translation': enIsTranslation,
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
    this.block = 0,
    this.answerTextVi,
    this.explanationVi,
    this.explanationEn,
    this.code,
    this.level,
    this.levelVi,
    this.topicVi,
    this.topicEn,
    this.tier,
    this.importance,
    this.source,
  });

  /// Mã câu hỏi, ví dụ `K01-001`.
  final String id;

  /// Mã câu hỏi (alias của [id]).
  String get codeId => id;

  /// Số thứ tự câu hỏi trong bộ đề.
  final int number;

  /// Nội dung câu hỏi tiếng Việt.
  final String viQuestion;

  /// Nội dung câu hỏi tiếng Anh.
  final String enQuestion;

  /// Danh sách tuỳ chọn đáp án (thường là A, B, C, D).
  final List<QuestionOption> options;

  /// Nhãn đáp án đúng, ví dụ `C`.
  final String answer;

  /// Số thứ tự khối chủ đề (1..20).
  final int block;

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

  /// Tên cấp độ bằng tiếng Việt.
  final String? levelVi;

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
  String questionText(bool isVietnamese) =>
      isVietnamese ? viQuestion : enQuestion;

  /// Giải thích theo [isVietnamese].
  String? explanation(bool isVietnamese) =>
      isVietnamese ? explanationVi : explanationEn;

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

  /// Chuyển từ JSON thô, trả về `null` nếu thiếu field bắt buộc.
  ///
  /// Field bắt buộc: `vi_question`, `en_question`, `options` (ít nhất một lựa
  /// chọn hợp lệ), `answer` và `code_id`. Câu hỏi thiếu một trong các field này
  /// sẽ bị bỏ qua thay vì làm hỏng cả bộ đề.
  static Question? tryFromJson(Map<String, dynamic> json) {
    final String viQuestion = (json['vi_question'] ?? '').toString().trim();
    final String enQuestion = (json['en_question'] ?? '').toString().trim();
    final String codeId = (json['code_id'] ?? '').toString().trim();
    final String answer = (json['answer'] ?? '').toString().trim();

    if (viQuestion.isEmpty || enQuestion.isEmpty) return null;
    if (codeId.isEmpty) return null;
    if (answer.isEmpty) return null;

    final Object? rawOptions = json['options'];
    if (rawOptions is! Map<String, dynamic>) return null;

    final List<QuestionOption> options = <QuestionOption>[];
    for (final MapEntry<String, dynamic> entry in rawOptions.entries) {
      final QuestionOption? option =
          QuestionOption.tryFromJson(entry.key, entry.value);
      if (option != null) options.add(option);
    }
    if (options.isEmpty) return null;

    // Đáp án đúng phải nằm trong danh sách lựa chọn.
    final bool hasAnswer = options.any((QuestionOption o) => o.label == answer);
    if (!hasAnswer) return null;

    return Question(
      id: codeId,
      number: (json['number'] as num?)?.toInt() ?? 0,
      viQuestion: viQuestion,
      enQuestion: enQuestion,
      options: options,
      answer: answer,
      block: (json['block'] as num?)?.toInt() ?? 0,
      answerTextVi: json['answer_text_vi']?.toString(),
      explanationVi: json['explanation_vi']?.toString(),
      explanationEn: json['explanation_en']?.toString(),
      code: json['code']?.toString(),
      level: json['level']?.toString(),
      levelVi: json['level_vi']?.toString(),
      topicVi: json['topic_vi']?.toString(),
      topicEn: json['topic_en']?.toString(),
      tier: json['tier']?.toString(),
      importance: json['importance']?.toString(),
      source: json['source']?.toString(),
    );
  }

  /// Chuyển từ JSON thô của file `flutter_300_questions.json`.
  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: (json['code_id'] ?? '').toString(),
      number: (json['number'] as num?)?.toInt() ?? 0,
      viQuestion: (json['vi_question'] ?? '').toString(),
      enQuestion: (json['en_question'] ?? '').toString(),
      options: (json['options'] as Map<String, dynamic>? ?? const <String, dynamic>{})
          .entries
          .map((MapEntry<String, dynamic> e) =>
              QuestionOption.fromJson(e.key, e.value as Map<String, dynamic>))
          .toList(growable: false),
      answer: (json['answer'] ?? '').toString(),
      block: (json['block'] as num?)?.toInt() ?? 0,
      answerTextVi: json['answer_text_vi']?.toString(),
      explanationVi: json['explanation_vi']?.toString(),
      explanationEn: json['explanation_en']?.toString(),
      code: json['code']?.toString(),
      level: json['level']?.toString(),
      levelVi: json['level_vi']?.toString(),
      topicVi: json['topic_vi']?.toString(),
      topicEn: json['topic_en']?.toString(),
      tier: json['tier']?.toString(),
      importance: json['importance']?.toString(),
      source: json['source']?.toString(),
    );
  }

  /// Chuyển sang JSON.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'vi_question': viQuestion,
        'en_question': enQuestion,
        'code': code,
        'options': <String, dynamic>{
          for (final QuestionOption option in options) option.label: option.toJson(),
        },
        'code_id': id,
        'level': level,
        'level_vi': levelVi,
        'number': number,
        'block': block,
        'topic_vi': topicVi,
        'topic_en': topicEn,
        'tier': tier,
        'importance': importance,
        'answer': answer,
        'answer_text_vi': answerTextVi,
        'explanation_vi': explanationVi,
        'explanation_en': explanationEn,
        'source': source,
      };

  @override
  String toString() => 'Question($id, #$number, answer: $answer)';
}

/// Thông tin một khối chủ đề trong bộ đề.
class BlockInfo {
  /// Tạo thông tin khối.
  const BlockInfo({
    required this.block,
    required this.titleVi,
    required this.titleEn,
    this.tier,
    this.importance,
    this.count = 0,
    this.questionRange = const <int>[0, 0],
  });

  /// Số thứ tự khối (1..20).
  final int block;

  /// Tên khối tiếng Việt.
  final String titleVi;

  /// Tên khối tiếng Anh.
  final String titleEn;

  /// Tầng kiến thức.
  final String? tier;

  /// Mức độ quan trọng.
  final String? importance;

  /// Số câu hỏi trong khối.
  final int count;

  /// Khoảng số câu hỏi `[from, to]`.
  final List<int> questionRange;

  /// Tên khối theo [isVietnamese].
  String title(bool isVietnamese) => isVietnamese ? titleVi : titleEn;

  /// Chuyển từ JSON, xử lý an toàn với giá trị null.
  static BlockInfo? tryFromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final int block = (json['block'] as num?)?.toInt() ?? 0;
    if (block <= 0) return null;

    final Object? rawRange = json['question_range'];
    final List<int> range = <int>[0, 0];
    if (rawRange is List<dynamic> && rawRange.length >= 2) {
      range[0] = (rawRange[0] as num?)?.toInt() ?? 0;
      range[1] = (rawRange[1] as num?)?.toInt() ?? 0;
    }

    return BlockInfo(
      block: block,
      titleVi: (json['title_vi'] ?? '').toString(),
      titleEn: (json['title_en'] ?? '').toString(),
      tier: json['tier']?.toString(),
      importance: json['importance']?.toString(),
      count: (json['count'] as num?)?.toInt() ?? 0,
      questionRange: range,
    );
  }

  /// Chuyển từ JSON.
  factory BlockInfo.fromJson(Map<String, dynamic> json) {
    final Object? rawRange = json['question_range'];
    final List<int> range = <int>[0, 0];
    if (rawRange is List<dynamic> && rawRange.length >= 2) {
      range[0] = (rawRange[0] as num?)?.toInt() ?? 0;
      range[1] = (rawRange[1] as num?)?.toInt() ?? 0;
    }
    return BlockInfo(
      block: (json['block'] as num?)?.toInt() ?? 0,
      titleVi: (json['title_vi'] ?? '').toString(),
      titleEn: (json['title_en'] ?? '').toString(),
      tier: json['tier']?.toString(),
      importance: json['importance']?.toString(),
      count: (json['count'] as num?)?.toInt() ?? 0,
      questionRange: range,
    );
  }

  /// Chuyển sang JSON.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'block': block,
        'tier': tier,
        'importance': importance,
        'title_vi': titleVi,
        'title_en': titleEn,
        'count': count,
        'question_range': questionRange,
      };

  @override
  String toString() => 'BlockInfo($block, $titleVi)';
}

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

  /// Chuyển từ JSON, xử lý an toàn với giá trị null.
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

/// Tập hợp câu hỏi kèm metadata của bộ đề.
class QuestionBank {
  /// Tạo bộ câu hỏi.
  const QuestionBank({
    required this.questions,
    this.meta = const <String, dynamic>{},
    this.blocks = const <BlockInfo>[],
    this.levels = const <String, String>{},
    this.skippedCount = 0,
  });

  /// Danh sách câu hỏi hợp lệ.
  final List<Question> questions;

  /// Metadata của bộ đề.
  final Map<String, dynamic> meta;

  /// Danh sách khối/chủ đề.
  final List<BlockInfo> blocks;

  /// Bản ánh xạ cấp độ: key -> tên tiếng Việt.
  final Map<String, String> levels;

  /// Số câu hỏi bị bỏ qua vì dữ liệu lỗi.
  final int skippedCount;

  /// Tổng số câu hỏi.
  int get total => questions.length;

  /// Lọc câu hỏi theo cấp độ [level].
  List<Question> byLevel(String level) =>
      questions.where((Question q) => q.level == level).toList(growable: false);

  /// Lọc câu hỏi theo khối [block].
  List<Question> byBlock(int block) =>
      questions.where((Question q) => q.block == block).toList(growable: false);

  /// Phân tích toàn bộ nội dung file JSON.
  ///
  /// Câu hỏi hỏng sẽ bị bỏ qua và đếm vào [skippedCount].
  factory QuestionBank.fromJsonString(String source) {
    final Object? decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Question bank JSON must be a map');
    }

    final List<dynamic> rawQuestions =
        (decoded['questions'] as List<dynamic>?) ?? const <dynamic>[];
    final List<Question> questions = <Question>[];
    int skipped = 0;
    for (final dynamic raw in rawQuestions) {
      if (raw is! Map<String, dynamic>) {
        skipped++;
        continue;
      }
      final Question? question = Question.tryFromJson(raw);
      if (question == null) {
        skipped++;
        continue;
      }
      questions.add(question);
    }

    final List<BlockInfo> blocks = <BlockInfo>[];
    for (final dynamic raw in
        (decoded['blocks'] as List<dynamic>?) ?? const <dynamic>[]) {
      final BlockInfo? block = BlockInfo.tryFromJson(raw);
      if (block != null) blocks.add(block);
    }

    final Map<String, String> levels = <String, String>{};
    for (final dynamic raw in
        (decoded['levels'] as List<dynamic>?) ?? const <dynamic>[]) {
      if (raw is! Map<String, dynamic>) continue;
      final String key = (raw['key'] ?? '').toString();
      if (key.isEmpty) continue;
      levels[key] = (raw['vi'] ?? key).toString();
    }

    return QuestionBank(
      questions: questions,
      meta: (decoded['meta'] as Map<String, dynamic>?) ?? const <String, dynamic>{},
      blocks: blocks,
      levels: levels,
      skippedCount: skipped,
    );
  }
}
