/// Hợp đồng truy cập dữ liệu câu hỏi ở tầng logic.
library;

import '../../core/result.dart';
import '../../data/models/question.dart';

/// Interface của repository câu hỏi.
///
/// Tầng `logic` chỉ phụ thuộc vào interface này, nhờ vậy có thể thay thế bằng
/// fake trong unit test mà không cần mock plugin lưu trữ hay đọc asset thật.
abstract interface class QuestionRepository {
  /// Nạp toàn bộ danh sách câu hỏi hợp lệ.
  Future<Result<List<Question>>> loadQuestions();

  /// Nạp lại danh sách câu hỏi, bỏ qua cache.
  Future<Result<List<Question>>> refreshQuestions();

  /// Nạp một câu hỏi theo mã [codeId] (ví dụ `K01-001`).
  ///
  /// Trả về [Failure] với mã `question_not_found` nếu không tồn tại.
  Future<Result<Question>> loadQuestionByCode(String codeId);

  /// Lấy câu hỏi theo mã [codeId]; trả về `null` nếu không tồn tại.
  Future<Question?> getQuestionByCode(String codeId);

  /// Lọc câu hỏi theo cấp độ [level] (có thể rỗng).
  Future<Result<List<Question>>> getQuestionsByLevel(String level);

  /// Lấy danh sách câu hỏi ngẫu nhiên, tối đa [count] câu.
  Future<Result<List<Question>>> getRandomQuestions(int count);

  /// Tìm kiếm câu hỏi theo từ khoá [keyword].
  Future<Result<List<Question>>> searchQuestions(String keyword);
}
