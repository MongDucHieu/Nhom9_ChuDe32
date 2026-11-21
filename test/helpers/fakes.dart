/// Các fake dùng chung cho unit test và widget test.
library;

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/logic/repositories/history_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/question_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/settings_repository.dart';

/// Tạo một câu hỏi mẫu để test.
Question buildSampleQuestion({
  String id = 'K01-001',
  int number = 1,
  String answer = 'A',
  String level = 'remember',
  int block = 1,
}) {
  return Question(
    id: id,
    number: number,
    viQuestion: 'Câu hỏi tiếng Việt $number',
    enQuestion: 'English question $number',
    options: const <QuestionOption>[
      QuestionOption(label: 'A', vi: 'Đáp án A', en: 'Option A'),
      QuestionOption(label: 'B', vi: 'Đáp án B', en: 'Option B'),
      QuestionOption(label: 'C', vi: 'Đáp án C', en: 'Option C'),
      QuestionOption(label: 'D', vi: 'Đáp án D', en: 'Option D'),
    ],
    answer: answer,
    block: block,
    answerTextVi: 'Đáp án A',
    explanationVi: 'Giải thích tiếng Việt',
    explanationEn: 'English explanation',
    level: level,
    levelVi: 'Nhớ',
    topicVi: 'Chủ đề',
    topicEn: 'Topic',
    tier: 'Tầng 1',
    importance: 'Bắt buộc',
    source: 'https://dart.dev',
  );
}

/// Tạo danh sách câu hỏi mẫu.
List<Question> buildSampleQuestions({int count = 5}) {
  return List<Question>.generate(
    count,
    (int index) => buildSampleQuestion(
      id: 'K01-${(index + 1).toString().padLeft(3, '0')}',
      number: index + 1,
    ),
  );
}

/// Tạo 3 câu hỏi giả dùng cho test mặc định.
List<Question> buildThreeSampleQuestions() => buildSampleQuestions(count: 3);

/// Tạo kết quả mẫu.
QuizResult buildSampleResult({
  int totalQuestions = 10,
  int correctCount = 7,
  String mode = 'practice',
  List<String> wrongQuestionIds = const <String>[],
}) {
  return QuizResult(
    id: 'session-test',
    timestamp: DateTime(2026, 1, 1),
    totalQuestions: totalQuestions,
    correctCount: correctCount,
    mode: mode,
    durationSeconds: 120,
    wrongQuestionIds: wrongQuestionIds,
  );
}

/// Fake của [QuestionRepository] lưu trong bộ nhớ.
///
/// Mặc định chứa 3 câu hỏi giả để test không cần đọc file asset thật.
class FakeQuestionRepository implements QuestionRepository {
  /// Tạo fake với danh sách câu hỏi [questions].
  FakeQuestionRepository({List<Question>? questions})
      : questions = questions ?? buildThreeSampleQuestions();

  /// Danh sách câu hỏi trả về.
  List<Question> questions;

  /// Khi khác `null`, mọi lời gọi sẽ thất bại với lỗi này.
  AppError? failure;

  /// Số lần `loadQuestions` được gọi.
  int loadQuestionsCallCount = 0;

  /// Số lần `refreshQuestions` được gọi.
  int refreshQuestionsCallCount = 0;

  @override
  Future<Result<List<Question>>> loadQuestions() async {
    loadQuestionsCallCount++;
    if (failure != null) {
      return Failure<List<Question>>(failure!);
    }
    return Success<List<Question>>(List<Question>.of(questions));
  }

  @override
  Future<Result<List<Question>>> refreshQuestions() async {
    refreshQuestionsCallCount++;
    return loadQuestions();
  }

  @override
  Future<Result<Question>> loadQuestionByCode(String codeId) async {
    if (failure != null) {
      return Failure<Question>(failure!);
    }
    for (final Question question in questions) {
      if (question.id == codeId) return Success<Question>(question);
    }
    return Failure<Question>(
      AppError.notFound(
        message: 'Không tìm thấy câu hỏi "$codeId".',
        code: 'question_not_found',
      ),
    );
  }

  @override
  Future<Question?> getQuestionByCode(String codeId) async {
    final Result<Question> result = await loadQuestionByCode(codeId);
    return result.valueOrNull;
  }

  @override
  Future<Result<List<Question>>> getQuestionsByLevel(String level) async {
    if (failure != null) {
      return Failure<List<Question>>(failure!);
    }
    return Success<List<Question>>(
      questions.where((Question q) => q.level == level).toList(growable: false),
    );
  }

  @override
  Future<Result<List<Question>>> getRandomQuestions(int count) async {
    if (failure != null) {
      return Failure<List<Question>>(failure!);
    }
    final List<Question> pool = List<Question>.of(questions);
    final int take = count < 0 ? 0 : (count > pool.length ? pool.length : count);
    return Success<List<Question>>(pool.take(take).toList(growable: false));
  }

  @override
  Future<Result<List<Question>>> searchQuestions(String keyword) async {
    if (failure != null) {
      return Failure<List<Question>>(failure!);
    }
    final String needle = keyword.trim().toLowerCase();
    return Success<List<Question>>(
      questions
          .where((Question q) =>
              q.viQuestion.toLowerCase().contains(needle) ||
              q.enQuestion.toLowerCase().contains(needle))
          .toList(growable: false),
    );
  }
}

/// Fake của [HistoryRepository] lưu trong bộ nhớ Map.
class FakeHistoryRepository implements HistoryRepository {
  /// Tạo fake với lịch sử [history] và danh sách câu sai [wrongQuestionIds].
  FakeHistoryRepository({
    List<QuizResult>? history,
    List<String>? wrongQuestionIds,
  })  : history = history ?? <QuizResult>[],
        wrongQuestionIds = wrongQuestionIds ?? <String>[];

  /// Lịch sử làm bài.
  final List<QuizResult> history;

  /// Danh sách mã câu sai.
  final List<String> wrongQuestionIds;

  @override
  Future<Result<List<QuizResult>>> getHistory() async {
    return Success<List<QuizResult>>(List<QuizResult>.of(history));
  }

  @override
  Future<Result<void>> addResult(QuizResult result) async {
    history.insert(0, result);
    for (final String id in result.wrongQuestionIds) {
      if (!wrongQuestionIds.contains(id)) wrongQuestionIds.add(id);
    }
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> clearHistory() async {
    history.clear();
    return const Success<void>(null);
  }

  @override
  Future<Result<List<String>>> getWrongQuestionIds() async {
    return Success<List<String>>(List<String>.of(wrongQuestionIds));
  }

  @override
  Future<Result<void>> clearWrongQuestions() async {
    wrongQuestionIds.clear();
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> removeWrongQuestion(String codeId) async {
    wrongQuestionIds.remove(codeId);
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> clearAll() async {
    history.clear();
    wrongQuestionIds.clear();
    return const Success<void>(null);
  }

  @override
  Future<Result<int>> getSessionCount() async {
    return Success<int>(history.length);
  }
}

/// Fake của [SettingsRepository] lưu trong bộ nhớ Map.
class FakeSettingsRepository implements SettingsRepository {
  /// Tạo fake với cài đặt ban đầu [settings].
  FakeSettingsRepository({AppSettings? settings})
      : _settings = settings ?? const AppSettings();

  AppSettings _settings;

  /// Cài đặt hiện tại.
  AppSettings get current => _settings;

  @override
  Future<Result<AppSettings>> getSettings() async {
    return Success<AppSettings>(_settings);
  }

  @override
  Future<Result<void>> saveSettings(AppSettings settings) async {
    _settings = settings;
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> setLanguage(String languageCode) async {
    _settings = _settings.copyWith(languageCode: languageCode);
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> setExamQuestionCount(int questionCount) async {
    _settings = _settings.copyWith(examQuestionCount: questionCount);
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> setExamDurationMinutes(int durationMinutes) async {
    _settings = _settings.copyWith(examDurationMinutes: durationMinutes);
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> resetSettings() async {
    _settings = const AppSettings();
    return const Success<void>(null);
  }
}
