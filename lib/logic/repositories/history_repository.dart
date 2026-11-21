/// Hợp đồng lưu trữ lịch sử làm bài.
library;

import '../../core/result.dart';
import '../../data/models/quiz_result.dart';

/// Interface của repository lịch sử.
abstract interface class HistoryRepository {
  /// Lấy toàn bộ lịch sử, mới nhất trước.
  Future<Result<List<QuizResult>>> getHistory();

  /// Thêm một kết quả mới vào lịch sử.
  Future<Result<void>> addResult(QuizResult result);

  /// Xóa toàn bộ lịch sử.
  Future<Result<void>> clearHistory();

  /// Lấy danh sách mã câu sai tích luỹ từ lịch sử.
  Future<Result<List<String>>> getWrongQuestionIds();

  /// Xóa danh sách câu sai tích luỹ.
  Future<Result<void>> clearWrongQuestions();

  /// TODO(tv2): bổ sung API đọc lịch sử theo khoảng thời gian để vẽ biểu đồ
  /// tiến độ theo ngày trong màn hình thống kê.
}
