/// Hiện thực [QuestionRepository] dựa trên asset cục bộ.
library;

import 'dart:math';

import '../../core/app_error.dart';
import '../../core/result.dart';
import '../../data/datasources/question_local_datasource.dart';
import '../../data/models/question.dart';
import '../../logic/repositories/question_repository.dart';

/// Hiện thực repository câu hỏi.
class QuestionRepositoryImpl implements QuestionRepository {
  /// Tạo repository với [dataSource].
  QuestionRepositoryImpl({required this.dataSource, Random? random})
      : _random = random ?? Random();
  final QuestionLocalDataSource dataSource;
  final Random _random;

  @override
  Future<Result<QuestionBank>> getQuestions() => dataSource.loadQuestions();

  @override
  Future<Result<QuestionBank>> refreshQuestions() =>
      dataSource.loadQuestions(forceReload: true);

  @override
  Future<Question?> getQuestionById(String id) async {
    final Result<QuestionBank> result = await getQuestions();
    final QuestionBank? bank = result.valueOrNull;
    if (bank == null) return null;
    for (final Question question in bank.questions) {
      if (question.id == id) return question;
    }
    return null;
  }

  @override
  Future<Result<List<Question>>> getQuestionsByLevel(String level) async {
    final Result<QuestionBank> result = await getQuestions();
    final QuestionBank? bank = result.valueOrNull;
    if (bank == null) {
      return Failure<List<Question>>(
        result.errorOrNull ??
            const AppError.data(message: 'Unable to load questions', code: 'questions_unavailable'),
      );
    }
    return Success<List<Question>>(bank.byLevel(level));
  }

  @override
  Future<Result<List<Question>>> getRandomQuestions(int count) async {
    final Result<QuestionBank> result = await getQuestions();
    final QuestionBank? bank = result.valueOrNull;
    if (bank == null) {
      return Failure<List<Question>>(
        result.errorOrNull ??
            const AppError.data(message: 'Unable to load questions', code: 'questions_unavailable'),
      );
    }
    final List<Question> pool = List<Question>.of(bank.questions);
    pool.shuffle(_random);
    final int take = count < 0 ? 0 : (count > pool.length ? pool.length : count);
    return Success<List<Question>>(pool.take(take).toList(growable: false));
  }

  @override
  Future<Result<List<Question>>> searchQuestions(String keyword) async {
    final Result<QuestionBank> result = await getQuestions();
    final QuestionBank? bank = result.valueOrNull;
    if (bank == null) {
      return Failure<List<Question>>(
        result.errorOrNull ??
            const AppError.data(message: 'Unable to load questions', code: 'questions_unavailable'),
      );
    }
    final String needle = keyword.trim().toLowerCase();
    if (needle.isEmpty) {
      return Success<List<Question>>(const <Question>[]);
    }
    final List<Question> matches = bank.questions.where((Question q) {
      return q.viQuestion.toLowerCase().contains(needle) ||
          q.enQuestion.toLowerCase().contains(needle) ||
          (q.topicVi ?? '').toLowerCase().contains(needle) ||
          (q.topicEn ?? '').toLowerCase().contains(needle) ||
          q.id.toLowerCase().contains(needle);
    }).toList(growable: false);
    return Success<List<Question>>(matches);
  }
}
