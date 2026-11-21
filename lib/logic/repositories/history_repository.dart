/// Hop dong luu tru lich su lam bai.
library;

import '../../core/result.dart';
import '../../data/models/quiz_result.dart';

/// Interface cua repository lich su.
abstract interface class HistoryRepository {
  /// Lay toan bo lich su, moi nhat truoc.
  Future<Result<List<QuizResult>>> getHistory();

  /// Them mot ket qua moi vao lich su.
  ///
  /// Ket qua sai se duoc gop vao danh sach cau sai tich luy.
  Future<Result<void>> addResult(QuizResult result);

  /// Xoa toan bo lich su.
  Future<Result<void>> clearHistory();

  /// Lay danh sach ma cau sai tich luy tu lich su.
  Future<Result<List<String>>> getWrongQuestionIds();

  /// Xoa danh sach cau sai tich luy.
  Future<Result<void>> clearWrongQuestions();

  /// Xoa mot cau sai khoi danh sach (sau khi on lai dung).
  Future<Result<void>> removeWrongQuestion(String codeId);

  /// Xoa toan bo du lieu luu tru cua ung dung (lich su + cau sai).
  Future<Result<void>> clearAll();

  /// So phiên lam bai da luu.
  Future<Result<int>> getSessionCount();
}
