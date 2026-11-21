/// Hiện thực [QuestionRepository] dựa trên asset cục bộ.
library;

import 'dart:math';

import '../../core/app_error.dart';
import '../../core/result.dart';
import '../../data/datasources/question_local_datasource.dart';
import '../../data/models/question.dart';
import '../../logic/repositories/question_repository.dart';

/// Hiện thực repository câu hỏi đọc từ asset JSON.
class QuestionRepositoryImpl implements QuestionRepository {
  /// Tạo repository với [dataSource].
  QuestionRepositoryImpl({required this.dataSource, Random? random})
      : _random = random ?? Random();

  /// Data source nạp câu hỏi từ asset.
  final QuestionLocalDataSource dataSource;

  final Random _random;

  @override
  Future<Result<List<Question>>> loadQuestions() =>
      dataSource.loadQuestionList();

  @override
  Future<Result<List<Question>>> refreshQuestions() =>
      dataSource.loadQuestionList(forceReload: true);

  @override
  Future<Result<Question>> loadQuestionByCode(String codeId) =>
      dataSource.loadQuestionByCode(codeId);

  @override
  Future<Question?> getQuestionByCode(String codeId) async {
    final Result<Question> result = await loadQuestionByCode(codeId);
    return result.valueOrNull;
  }

  @override
  Future<Result<List<Question>>> getQuestionsByLevel(String level) async {
    final Result<List<Question>> result = await loadQuestions();
    final List<Question>? questions = result.valueOrNull;
    if (questions == null) {
      return Failure<List<Question>>(
        result.errorOrNull ??
            const AppError.data(
              message: 'Không thể tải câu hỏi. Vui lòng thử lại sau.',
              code: 'questions_unavailable',
            ),
      );
    }
    return Success<List<Question>>(
      questions.where((Question q) => q.level == level).toList(growable: false),
    );
  }

  @override
  Future<Result<List<Question>>> getRandomQuestions(int count) async {
    final Result<List<Question>> result = await loadQuestions();
    final List<Question>? questions = result.valueOrNull;
    if (questions == null) {
      return Failure<List<Question>>(
        result.errorOrNull ??
            const AppError.data(
              message: 'Không thể tải câu hỏi. Vui lòng thử lại sau.',
              code: 'questions_unavailable',
            ),
      );
    }
    final List<Question> pool = List<Question>.of(questions);
    pool.shuffle(_random);
    final int take = count < 0 ? 0 : (count > pool.length ? pool.length : count);
    return Success<List<Question>>(pool.take(take).toList(growable: false));
  }

  @override
  Future<Result<List<Question>>> searchQuestions(String keyword) async {
    final Result<List<Question>> result = await loadQuestions();
    final List<Question>? questions = result.valueOrNull;
    if (questions == null) {
      return Failure<List<Question>>(
        result.errorOrNull ??
            const AppError.data(
              message: 'Không thể tải câu hỏi. Vui lòng thử lại sau.',
              code: 'questions_unavailable',
            ),
      );
    }
    final String needle = keyword.trim().toLowerCase();
    if (needle.isEmpty) {
      return Success<List<Question>>(const <Question>[]);
    }
    final List<Question> matches = questions.where((Question q) {
      return q.viQuestion.toLowerCase().contains(needle) ||
          q.enQuestion.toLowerCase().contains(needle) ||
          (q.topicVi ?? '').toLowerCase().contains(needle) ||
          (q.topicEn ?? '').toLowerCase().contains(needle) ||
          q.codeId.toLowerCase().contains(needle);
    }).toList(growable: false);
    return Success<List<Question>>(matches);
  }
}
