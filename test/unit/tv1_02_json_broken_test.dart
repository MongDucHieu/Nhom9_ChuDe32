/// TV1-02: JSON hỏng trả Failure chứ không throw, không crash.
///
/// Test này bắt lỗi khi data source ném exception thô (`FormatException`) ra
/// tầng UI, khiến app crash khi file asset bị hỏng. Yêu cầu là phải trả về
/// `Failure` kèm thông điệp tiếng Việt thân thiện và tuyệt đối không throw.
library;

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/question_local_datasource.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/repositories/question_repository_impl.dart';
import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('JSON hỏng', () {
    test('JSON không hợp lệ trả Failure thay vì throw', () async {
      final QuestionLocalDataSource dataSource = QuestionLocalDataSource(
        loader: (String path) async => '{ day la JSON hong, khong parse duoc',
      );

      final Result<QuestionBank> result = await dataSource.loadQuestions();

      expect(result.isFailure, isTrue);
      expect(result.errorOrNull!.code, 'question_invalid_json');
      expect(result.errorOrNull!.message, contains('Vui lòng'));
    });

    test('asset không tồn tại trả Failure thân thiện, không throw', () async {
      final QuestionLocalDataSource dataSource = QuestionLocalDataSource(
        loader: (String path) async {
          throw FlutterError('Unable to load asset: $path');
        },
      );

      final Result<QuestionBank> result = await dataSource.loadQuestions();

      expect(result.isFailure, isTrue);
      expect(result.errorOrNull!.code, 'question_asset_not_found');
      expect(result.errorOrNull!.message, 'Không tìm thấy bộ câu hỏi. Vui lòng thử lại sau.');
    });

    test('lỗi đọc file bất kỳ cũng trả Failure chứ không throw', () async {
      final QuestionLocalDataSource dataSource = QuestionLocalDataSource(
        loader: (String path) async => throw Exception('Lỗi I/O không lường trước'),
      );

      final Result<QuestionBank> result = await dataSource.loadQuestions();

      expect(result.isFailure, isTrue);
      expect(result.errorOrNull!.code, 'question_asset_read_failed');
    });

    test('JSON là mảng thay vì object cũng trả Failure', () async {
      final QuestionLocalDataSource dataSource = QuestionLocalDataSource(
        loader: (String path) async => '[1, 2, 3]',
      );

      final Result<QuestionBank> result = await dataSource.loadQuestions();

      expect(result.isFailure, isTrue);
      expect(result.errorOrNull!.code, 'question_invalid_json');
    });

    test('file rỗng trả Failure chứ không crash', () async {
      final QuestionLocalDataSource dataSource = QuestionLocalDataSource(
        loader: (String path) async => '',
      );

      final Result<QuestionBank> result = await dataSource.loadQuestions();

      expect(result.isFailure, isTrue);
      expect(result.errorOrNull!.code, 'question_invalid_json');
    });

    test('câu hỏi hỏng được bỏ qua, câu hợp lệ vẫn nạp được', () async {
      // 3 câu: 1 hợp lệ, 1 thiếu code_id, 1 có đáp án đúng không tồn tại.
      const String json = '''
      {
        "questions": [
          {
            "code_id": "K01-001",
            "number": 1,
            "vi_question": "Cau hop le",
            "en_question": "Valid question",
            "options": {"A": {"vi": "A", "en": "A"}, "B": {"vi": "B", "en": "B"}},
            "answer": "A",
            "block": 1
          },
          {
            "number": 2,
            "vi_question": "Thieu code_id",
            "en_question": "Missing code_id",
            "options": {"A": {"vi": "A", "en": "A"}},
            "answer": "A"
          },
          {
            "code_id": "K01-003",
            "number": 3,
            "vi_question": "Dap an sai",
            "en_question": "Invalid answer",
            "options": {"A": {"vi": "A", "en": "A"}},
            "answer": "D"
          }
        ]
      }
      ''';
      final QuestionLocalDataSource dataSource = QuestionLocalDataSource(
        loader: (String path) async => json,
      );

      final Result<QuestionBank> result = await dataSource.loadQuestions();

      expect(result.isSuccess, isTrue,
          reason: 'Câu hỏi hỏng chỉ bị bỏ qua, không được làm hỏng cả file.');
      final QuestionBank bank = result.valueOrNull!;
      expect(bank.questions.length, 1);
      expect(bank.skippedCount, 2);
      expect(bank.questions.first.id, 'K01-001');
    });

    test('repository truyền Failure xuống UI thay vì ném lỗi', () async {
      final QuestionRepositoryImpl repository = QuestionRepositoryImpl(
        dataSource: QuestionLocalDataSource(
          loader: (String path) async => 'khong phai json',
        ),
      );

      final Result<List<Question>> result = await repository.loadQuestions();

      expect(result.isFailure, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.errorOrNull, isA<AppError>());
    });

    test('bộ đề rỗng trả Failure thay vì trả về danh sách rỗng', () async {
      final QuestionLocalDataSource dataSource = QuestionLocalDataSource(
        loader: (String path) async => '{"questions": []}',
      );

      final Result<QuestionBank> result = await dataSource.loadQuestions();

      expect(result.isFailure, isTrue);
      expect(result.errorOrNull!.code, 'question_bank_empty');
    });
  });
}
