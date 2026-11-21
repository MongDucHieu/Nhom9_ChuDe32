/// Hợp đồng truy cập dữ liệu câu hỏi ở tầng logic.
library;

import '../../core/result.dart';
import '../../data/models/question.dart';

/// Interface của repository câu hỏi.
///
/// Tầng `logic` chỉ phụ thuộc vào interface này, nhờ vậy có thể thay thế bằng
/// fake trong unit test mà không cần mock plugin lưu trữ.
abstract interface class QuestionRepository {
  /// Nạp toàn bộ bộ câu hỏi.
  Future<Result<QuestionBank>> getQuestions();

  /// Nạp lại bộ câu hỏi, bỏ qua cache.
  Future<Result<QuestionBank>> refreshQuestions();

  /// Lấy câu hỏi theo mã [id]; trả về `null` nếu không tồn tại.
  Future<Question?> getQuestionById(String id);

  /// Lấy danh sách câu hỏi theo cấp độ [level] (có thể rỗng).
  Future<Result<List<Question>>> getQuestionsByLevel(String level);

  /// Lấy danh sách câu hỏi ngẫu nhiên, tối đa [count] câu.
  Future<Result<List<Question>>> getRandomQuestions(int count);

  /// Tìm kiếm câu hỏi theo từ khoá [keyword].
  ///
  /// TODO(tv2): thêm màn hình tìm kiếm và lọc theo cấp độ / khối chủ đề.
  Future<Result<List<Question>>> searchQuestions(String keyword);
}
