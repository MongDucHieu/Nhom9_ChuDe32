/// Data source đọc bộ câu hỏi từ asset `assets/data/flutter_300_questions.json`.
library;

import 'package:flutter/foundation.dart' show FlutterError, debugPrint;
import 'package:flutter/services.dart' show rootBundle;

import '../../core/app_error.dart';
import '../../core/result.dart';
import '../models/question.dart';

/// Data source cục bộ chịu trách nhiệm nạp và phân tích bộ câu hỏi.
///
/// Chiến lược xử lý lỗi:
/// - Câu hỏi hỏng (thiếu field bắt buộc, sai kiểu) → **bỏ qua câu đó**, ghi log
///   và tiếp tục xử lý các câu còn lại.
/// - JSON hỏng nặng / asset không tồn tại → trả về [Failure] với thông điệp
///   tiếng Việt thân thiện, không ném exception thô ra tầng UI.
class QuestionLocalDataSource {
  /// Tạo data source với đường dẫn asset [assetPath].
  QuestionLocalDataSource({this.assetPath = defaultAssetPath});

  /// Đường dẫn asset mặc định chứa bộ 300 câu hỏi.
  static const String defaultAssetPath =
      'assets/data/flutter_300_questions.json';

  /// Tiền tố log để dễ lọc khi debug.
  static const String logTag = '[QuestionLocalDataSource]';

  /// Đường dẫn tới file asset.
  final String assetPath;

  QuestionBank? _cache;

  /// Bộ câu hỏi đã nạp gần nhất (để phục vụ log).
  QuestionBank? get cachedBank => _cache;

  /// Nạp bộ câu hỏi (có cache trong bộ nhớ).
  ///
  /// Trả về [Failure] khi asset không tồn tại hoặc JSON hỏng nặng.
  Future<Result<QuestionBank>> loadQuestions({bool forceReload = false}) async {
    if (!forceReload && _cache != null) {
      return Success<QuestionBank>(_cache!);
    }

    final String raw;
    try {
      raw = await rootBundle.loadString(assetPath);
    } on FlutterError catch (error) {
      debugPrint('$logTag Không tìm thấy asset "$assetPath": $error');
      return Failure<QuestionBank>(
        AppError.data(
          message: 'Không tìm thấy bộ câu hỏi. Vui lòng thử lại sau.',
          code: 'question_asset_not_found',
          cause: error,
        ),
      );
    } catch (error) {
      debugPrint('$logTag Lỗi khi đọc asset "$assetPath": $error');
      return Failure<QuestionBank>(
        AppError.data(
          message: 'Không thể đọc bộ câu hỏi. Vui lòng thử lại sau.',
          code: 'question_asset_read_failed',
          cause: error,
        ),
      );
    }

    final QuestionBank bank;
    try {
      bank = QuestionBank.fromJsonString(raw);
    } on FormatException catch (error) {
      debugPrint('$logTag JSON không hợp lệ trong "$assetPath": $error');
      return Failure<QuestionBank>(
        AppError.data(
          message: 'Dữ liệu câu hỏi bị lỗi. Vui lòng cập nhật lại ứng dụng.',
          code: 'question_invalid_json',
          cause: error,
        ),
      );
    } catch (error) {
      debugPrint('$logTag Lỗi không xác định khi phân tích JSON: $error');
      return Failure<QuestionBank>(
        AppError.data(
          message: 'Không thể xử lý dữ liệu câu hỏi. Vui lòng thử lại sau.',
          code: 'question_parse_failed',
          cause: error,
        ),
      );
    }

    if (bank.skippedCount > 0) {
      debugPrint(
        '$logTag Đã bỏ qua ${bank.skippedCount} câu hỏi lỗi, '
        'còn lại ${bank.total} câu hợp lệ.',
      );
    }

    if (bank.questions.isEmpty) {
      return const Failure<QuestionBank>(
        AppError.data(
          message: 'Bộ câu hỏi đang trống. Vui lòng thử lại sau.',
          code: 'question_bank_empty',
        ),
      );
    }

    _cache = bank;
    return Success<QuestionBank>(bank);
  }

  /// Nạp và trả về danh sách câu hỏi hợp lệ.
  Future<Result<List<Question>>> loadQuestionList({bool forceReload = false}) async {
    final Result<QuestionBank> result =
        await loadQuestions(forceReload: forceReload);
    final QuestionBank? bank = result.valueOrNull;
    if (bank == null) {
      return Failure<List<Question>>(
        result.errorOrNull ??
            const AppError.data(
              message: 'Không thể tải câu hỏi. Vui lòng thử lại sau.',
              code: 'question_load_failed',
            ),
      );
    }
    return Success<List<Question>>(bank.questions);
  }

  /// Tìm một câu hỏi theo mã [codeId] (ví dụ `K01-001`).
  Future<Result<Question>> loadQuestionByCode(String codeId) async {
    final Result<List<Question>> result = await loadQuestionList();
    final List<Question>? questions = result.valueOrNull;
    if (questions == null) {
      return Failure<Question>(
        result.errorOrNull ??
            const AppError.data(
              message: 'Không thể tải câu hỏi. Vui lòng thử lại sau.',
              code: 'question_load_failed',
            ),
      );
    }

    final String needle = codeId.trim();
    for (final Question question in questions) {
      if (question.codeId == needle) {
        return Success<Question>(question);
      }
    }

    return Failure<Question>(
      AppError.notFound(
        message: 'Không tìm thấy câu hỏi "$needle".',
        code: 'question_not_found',
      ),
    );
  }
}
