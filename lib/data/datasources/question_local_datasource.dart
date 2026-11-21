/// Data source đọc bộ câu hỏi từ asset `assets/data/flutter_300_questions.json`.
library;

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart' show rootBundle;

import '../../core/app_error.dart';
import '../../core/result.dart';
import '../models/question.dart';

/// Data source cục bộ chịu trách nhiệm nạp và phân tích bộ câu hỏi.
class QuestionLocalDataSource {
  /// Tạo data source với đường dẫn asset [assetPath].
  QuestionLocalDataSource({this.assetPath = defaultAssetPath});

  /// Đường dẫn asset mặc định chứa bộ 300 câu hỏi.
  static const String defaultAssetPath = 'assets/data/flutter_300_questions.json';

  /// Đường dẫn tới file asset.
  final String assetPath;

  QuestionBank? _cache;

  /// Nạp bộ câu hỏi (có cache trong bộ nhớ).
  ///
  /// Trả về [Failure] khi asset không tồn tại hoặc JSON hỏng.
  Future<Result<QuestionBank>> loadQuestions({bool forceReload = false}) async {
    if (!forceReload && _cache != null) {
      return Success<QuestionBank>(_cache!);
    }
    try {
      final String raw = await rootBundle.loadString(assetPath);
      final QuestionBank bank = QuestionBank.fromJsonString(raw);
      if (bank.questions.isEmpty) {
        return const Failure<QuestionBank>(
          AppError.data(
            message: 'Question bank asset contains no questions',
            code: 'question_bank_empty',
          ),
        );
      }
      _cache = bank;
      return Success<QuestionBank>(bank);
    } on FlutterError catch (error) {
      return Failure<QuestionBank>(
        AppError.data(
          message: 'Unable to load asset "$assetPath": $error',
          code: 'asset_not_found',
          cause: error,
        ),
      );
    } on FormatException catch (error) {
      return Failure<QuestionBank>(
        AppError.data(
          message: 'Invalid question bank JSON: $error',
          code: 'invalid_json',
          cause: error,
        ),
      );
    } catch (error) {
      return Failure<QuestionBank>(
        AppError.data(
          message: 'Unexpected error while loading questions: $error',
          code: 'question_load_failed',
          cause: error,
        ),
      );
    }
  }
}
