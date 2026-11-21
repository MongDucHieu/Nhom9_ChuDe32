/// Dịch vụ điều phối một phiên làm bài trắc nghiệm.
library;

import 'dart:math';

import '../../core/app_error.dart';
import '../../core/result.dart';
import '../../data/models/question.dart';
import '../../data/models/quiz_result.dart';
import '../repositories/history_repository.dart';
import '../repositories/question_repository.dart';

/// Chế độ làm bài.
enum QuizMode {
  /// Luyện tập: xem đáp án và giải thích ngay sau mỗi câu.
  practice('practice'),

  /// Thi thử: không xem đáp án cho tới khi kết thúc bài.
  exam('exam');

  const QuizMode(this.key);

  /// Khoá lưu trữ, dùng để ghi vào lịch sử.
  final String key;
}

/// Dịch vụ quản lý vòng đời một phiên làm bài.
class QuizService {
  /// Tạo service với các repository cần thiết.
  QuizService({
    required this.questionRepository,
    required this.historyRepository,
    Random? random,
  }) : _random = random ?? Random();

  /// Khoá truy cập câu hỏi.
  final QuestionRepository questionRepository;

  /// Khoá truy cập lịch sử.
  final HistoryRepository historyRepository;

  final Random _random;

  /// Lỗi dùng chung khi không lấy được bộ câu hỏi.
  static const AppError _questionsUnavailable = AppError.data(
    message: 'Questions are unavailable',
    code: 'questions_unavailable',
  );

  /// Lấy danh sách câu hỏi cho một phiên luyện tập.
  ///
  /// [count] bằng `null` nghĩa là lấy toàn bộ bộ câu hỏi.
  Future<Result<List<Question>>> buildPracticeSet({int? count}) async {
    if (count == null) {
      final Result<QuestionBank> result = await questionRepository.getQuestions();
      final QuestionBank? bank = result.valueOrNull;
      if (bank == null) {
        return Failure<List<Question>>(result.errorOrNull ?? _questionsUnavailable);
      }
      return Success<List<Question>>(bank.questions);
    }
    return questionRepository.getRandomQuestions(count);
  }

  /// Lấy danh sách câu hỏi cho chế độ thi.
  Future<Result<List<Question>>> buildExamSet({required int count}) async {
    return questionRepository.getRandomQuestions(count);
  }

  /// Lấy danh sách câu hỏi từ danh sách câu sai đã lưu.
  ///
  /// TODO(tv2): sau khi có UI chọn chế độ "ôn lại câu sai", cho phép người dùng
  /// chọn trước tập câu sai muốn ôn thay vì ôn toàn bộ.
  Future<Result<List<Question>>> buildWrongRetrySet() async {
    final Result<List<String>> wrongIds = await historyRepository.getWrongQuestionIds();
    final List<String>? ids = wrongIds.valueOrNull;
    if (ids == null) {
      return Failure<List<Question>>(wrongIds.errorOrNull ?? _questionsUnavailable);
    }
    final List<Question> questions = <Question>[];
    for (final String id in ids) {
      final Question? question = await questionRepository.getQuestionById(id);
      if (question != null) questions.add(question);
    }
    return Success<List<Question>>(questions);
  }

  /// Tính điểm và lưu kết quả vào lịch sử.
  Future<Result<QuizResult>> finalize({
    required List<Question> questions,
    required Map<String, String> answers,
    required QuizMode mode,
    required DateTime startedAt,
  }) async {
    int correct = 0;
    final List<String> wrongIds = <String>[];
    for (final Question question in questions) {
      final String? selected = answers[question.id];
      if (selected != null && selected == question.answer) {
        correct++;
      } else {
        wrongIds.add(question.id);
      }
    }

    final int duration = DateTime.now().difference(startedAt).inSeconds;
    final QuizResult result = QuizResult(
      id: 'session-${DateTime.now().microsecondsSinceEpoch}',
      timestamp: DateTime.now(),
      totalQuestions: questions.length,
      correctCount: correct,
      mode: mode.key,
      durationSeconds: duration < 0 ? 0 : duration,
      wrongQuestionIds: wrongIds,
      answers: Map<String, String>.from(answers),
    );

    final Result<void> saved = await historyRepository.addResult(result);
    if (saved is Failure<void>) {
      return Failure<QuizResult>(saved.error);
    }
    return Success<QuizResult>(result);
  }

  /// Xáo trộn thứ tự các tuỳ chọn của [question].
  Question shuffleOptions(Question question) {
    final List<QuestionOption> options = List<QuestionOption>.of(question.options);
    options.shuffle(_random);
    return Question(
      id: question.id,
      number: question.number,
      viQuestion: question.viQuestion,
      enQuestion: question.enQuestion,
      options: options,
      answer: question.answer,
      answerTextVi: question.answerTextVi,
      explanationVi: question.explanationVi,
      explanationEn: question.explanationEn,
      code: question.code,
      level: question.level,
      topicVi: question.topicVi,
      topicEn: question.topicEn,
      tier: question.tier,
      importance: question.importance,
      source: question.source,
    );
  }
}
