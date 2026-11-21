/// Hien thuc [HistoryRepository] luu lich su vao bo nho cuc bo.
///
/// Moi thao tac ghi deu co try/catch. Khi that bai, tra ve [Failure] voi
/// thong diep tieng Viet than thien de UI hien thi duoc ngay.
library;

import 'package:flutter/foundation.dart' show debugPrint;

import '../../core/app_error.dart';
import '../../core/result.dart';
import '../../data/datasources/local_store.dart';
import '../../data/models/quiz_result.dart';
import '../../logic/repositories/history_repository.dart';

/// Hien thuc repository lich su.
class HistoryRepositoryImpl implements HistoryRepository {
  /// Tao repository voi [store].
  HistoryRepositoryImpl({required this.store});

  /// Khoa luu danh sach phien lam bai.
  static const String historyKey = LocalStore.historyKey;

  /// Khoa luu danh sach cau sai.
  static const String wrongKey = LocalStore.wrongQuestionCodesKey;

  /// So phien toi daa luu giu lai (gioi han kich thuoc du lieu).
  static const int maxStoredSessions = 100;

  /// Bo nho cuc bo dung de luu lich su.
  final LocalStore store;

  @override
  Future<Result<List<QuizResult>>> getHistory() async {
    try {
      final List<Map<String, dynamic>> raw = await store.readHistory();
      final List<QuizResult> results = <QuizResult>[];
      for (final Map<String, dynamic> item in raw) {
        final QuizResult? result = QuizResult.tryFromJson(item);
        if (result != null) results.add(result);
      }
      results.sort(
        (QuizResult a, QuizResult b) => b.timestamp.compareTo(a.timestamp),
      );
      return Success<List<QuizResult>>(results);
    } catch (error) {
      debugPrint('[HistoryRepositoryImpl] Khong doc duoc lich su: $error');
      return Failure<List<QuizResult>>(
        AppError.storage(
          message: 'Không thể đọc lịch sử làm bài. Vui lòng thử lại sau.',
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
      final List<QuizResult>? existing = current.valueOrNull;
      if (existing == null) {
        return Failure<void>(
          current.errorOrNull ??
              const AppError.storage(
                message: 'Không thể lưu kết quả. Vui lòng thử lại sau.',
                code: 'history_write_failed',
              ),
        );
      }

      final List<QuizResult> results = List<QuizResult>.of(existing);
      results.insert(0, result);
      // Gioi han 100 phien gan nhat de tranh du lieu phinh to.
      final List<QuizResult> trimmed =
          results.take(maxStoredSessions).toList(growable: false);
      await store.writeHistory(
        trimmed.map((QuizResult e) => e.toJson()).toList(growable: false),
      );

      // Gop cau sai cua phien moi vao danh sach cau sai tich luy.
      if (result.wrongQuestionIds.isNotEmpty) {
        final Result<List<String>> wrong = await getWrongQuestionIds();
        final List<String>? ids = wrong.valueOrNull;
        if (ids == null) {
          return Failure<void>(
            wrong.errorOrNull ??
                const AppError.storage(
                  message: 'Không thể lưu danh sách câu sai. Vui lòng thử lại sau.',
                  code: 'wrong_write_failed',
                ),
          );
        }
        final List<String> merged = List<String>.of(ids);
        for (final String id in result.wrongQuestionIds) {
          if (!merged.contains(id)) merged.add(id);
        }
        await store.writeWrongQuestionCodes(merged);
      }
      return const Success<void>(null);
    } catch (error) {
      debugPrint('[HistoryRepositoryImpl] Khong ghi duoc lich su: $error');
      return Failure<void>(
        AppError.storage(
          message: 'Không thể lưu kết quả làm bài. Vui lòng thử lại sau.',
          code: 'history_write_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> clearHistory() async {
    try {
      await store.clearHistory();
      return const Success<void>(null);
    } catch (error) {
      debugPrint('[HistoryRepositoryImpl] Khong xoa duoc lich su: $error');
      return Failure<void>(
        AppError.storage(
          message: 'Không thể xóa lịch sử làm bài. Vui lòng thử lại sau.',
          code: 'history_clear_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<List<String>>> getWrongQuestionIds() async {
    try {
      final List<String> codes = await store.readWrongQuestionCodes();
      return Success<List<String>>(codes);
    } catch (error) {
      debugPrint('[HistoryRepositoryImpl] Khong doc duoc danh sach cau sai: $error');
      return Failure<List<String>>(
        AppError.storage(
          message: 'Không thể đọc danh sách câu sai. Vui lòng thử lại sau.',
          code: 'wrong_read_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> clearWrongQuestions() async {
    try {
      await store.clearWrongQuestionCodes();
      return const Success<void>(null);
    } catch (error) {
      debugPrint('[HistoryRepositoryImpl] Khong xoa duoc danh sach cau sai: $error');
      return Failure<void>(
        AppError.storage(
          message: 'Không thể xóa danh sách câu sai. Vui lòng thử lại sau.',
          code: 'wrong_clear_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> removeWrongQuestion(String codeId) async {
    try {
      final List<String> codes = await store.readWrongQuestionCodes();
      final List<String> remaining =
          codes.where((String code) => code != codeId).toList(growable: false);
      await store.writeWrongQuestionCodes(remaining);
      return const Success<void>(null);
    } catch (error) {
      debugPrint('[HistoryRepositoryImpl] Khong xoa duoc cau sai "$codeId": $error');
      return Failure<void>(
        AppError.storage(
          message: 'Không thể cập nhật danh sách câu sai. Vui lòng thử lại sau.',
          code: 'wrong_remove_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<void>> clearAll() async {
    try {
      await store.clearHistory();
      await store.clearWrongQuestionCodes();
      return const Success<void>(null);
    } catch (error) {
      debugPrint('[HistoryRepositoryImpl] Khong xoa duoc du lieu luu tru: $error');
      return Failure<void>(
        AppError.storage(
          message: 'Không thể xóa dữ liệu. Vui lòng thử lại sau.',
          code: 'history_clear_all_failed',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<Result<int>> getSessionCount() async {
    final Result<List<QuizResult>> result = await getHistory();
    final List<QuizResult>? history = result.valueOrNull;
    if (history == null) {
      return Failure<int>(
        result.errorOrNull ??
            const AppError.storage(
              message: 'Không thể đọc lịch sử làm bài. Vui lòng thử lại sau.',
              code: 'history_read_failed',
            ),
      );
    }
    return Success<int>(history.length);
  }
}
