/// Hiện thực [HistoryRepository] lưu lịch sử vào bộ nhớ cục bộ.
library;

import '../../core/app_error.dart';
import '../../core/result.dart';
import '../../data/datasources/local_store.dart';
import '../../data/models/quiz_result.dart';
import '../../logic/repositories/history_repository.dart';

/// Hiện thực repository lịch sử.
class HistoryRepositoryImpl implements HistoryRepository {
  /// Tạo repository với [store].
  HistoryRepositoryImpl({required this.store});

  /// Khoá lưu danh sách phiên làm bài.
  static const String historyKey = 'quiz_history_v1';

  /// Khoá lưu danh sách câu sai.
  static const String wrongKey = 'wrong_questions_v1';

  /// Bộ nhớ cục bộ dùng để lưu lịch sử.
  final LocalStore store;

  @override
  Future<Result<List<QuizResult>>> getHistory() async {
    try {
      final List<Map<String, dynamic>> raw = await store.getJsonList(historyKey);
      final List<QuizResult> results = raw.map(QuizResult.fromJson).toList(growable: false);
      results.sort((QuizResult a, QuizResult b) => b.timestamp.compareTo(a.timestamp));
      return Success<List<QuizResult>>(results);
    } catch (error) {
      return Failure<List<QuizResult>>(
        AppError.storage(
          message: 'Unable to read history: $error',
          code: 'history_read_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> addResult(QuizResult result) async {
    try {
      final Result<List<QuizResult>> current = await getHistory();
      final List<QuizResult> results =
          List<QuizResult>.of(current.valueOrNull ?? const <QuizResult>[]);
      results.insert(0, result);
      // Giới hạn 100 phiên gần nhất để tránh dữ liệu phình to.
      final List<QuizResult> trimmed = results.take(100).toList(growable: false);
      await store.setJsonList(
        historyKey,
        trimmed.map((QuizResult e) => e.toJson()).toList(growable: false),
      );

      // Gộp câu sai của phiên mới vào danh sách câu sai tích luỹ.
      if (result.wrongQuestionIds.isNotEmpty) {
        final Result<List<String>> wrong = await getWrongQuestionIds();
        final List<String> ids = List<String>.of(wrong.valueOrNull ?? const <String>[]);
        for (final String id in result.wrongQuestionIds) {
          if (!ids.contains(id)) ids.add(id);
        }
        await store.setStringList(wrongKey, ids);
      }
      return const Success<void>(null);
    } catch (error) {
      return Failure<void>(
        AppError.storage(
          message: 'Unable to save result: $error',
          code: 'history_write_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> clearHistory() async {
    try {
      await store.remove(historyKey);
      return const Success<void>(null);
    } catch (error) {
      return Failure<void>(
        AppError.storage(
          message: 'Unable to clear history: $error',
          code: 'history_clear_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<List<String>>> getWrongQuestionIds() async {
    try {
      final List<String>? ids = await store.getStringList(wrongKey);
      return Success<List<String>>(ids ?? const <String>[]);
    } catch (error) {
      return Failure<List<String>>(
        AppError.storage(
          message: 'Unable to read wrong questions: $error',
          code: 'wrong_read_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> clearWrongQuestions() async {
    try {
      await store.remove(wrongKey);
      return const Success<void>(null);
    } catch (error) {
      return Failure<void>(
        AppError.storage(
          message: 'Unable to clear wrong questions: $error',
          code: 'wrong_clear_failed',
          cause: error,
        ),
      );
    }
  }
}
