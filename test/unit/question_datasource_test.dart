/// Unit test cho tầng dữ liệu câu hỏi: data source + repository impl.
library;

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/question_local_datasource.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/repositories/question_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('QuestionLocalDataSource', () {
    test('nạp được bộ 300 câu hỏi từ asset thật', () async {
      final QuestionLocalDataSource dataSource = QuestionLocalDataSource();
      final Result<QuestionBank> result = await dataSource.loadQuestions();

      expect(result.isSuccess, isTrue);
      final QuestionBank bank = result.valueOrNull!;
      expect(bank.questions, isNotEmpty);
      expect(bank.skippedCount, 0);
      expect(bank.blocks, isNotEmpty);
      expect(bank.levels.containsKey('remember'), isTrue);
    });

    test('mọi câu hỏi đều có đủ trường bắt buộc', () async {
      final QuestionLocalDataSource dataSource = QuestionLocalDataSource();
      final Result<QuestionBank> result = await dataSource.loadQuestions();
      final QuestionBank bank = result.valueOrNull!;

      for (final Question question in bank.questions) {
        expect(question.id, isNotEmpty);
        expect(question.viQuestion, isNotEmpty);
        expect(question.enQuestion, isNotEmpty);
        expect(question.options.length, greaterThanOrEqualTo(2));
        expect(question.optionByLabel(question.answer), isNotNull);
      }
    });

    test('trả Failure tiếng Việt khi asset không tồn tại', () async {
      final QuestionLocalDataSource dataSource =
          QuestionLocalDataSource(assetPath: 'assets/data/khong_ton_tai.json');
      final Result<QuestionBank> result = await dataSource.loadQuestions();

      expect(result.isFailure, isTrue);
      expect(result.errorOrNull!.message, contains('Vui lòng'));
    });

    test('bỏ qua câu hỏi hỏng nhưng vẫn nạp được câu hợp lệ', () {
      const String json = '''
      {
        "questions": [
          {
            "code_id": "K01-001",
            "number": 1,
            "vi_question": "Q1",
            "en_question": "Q1 en",
            "options": {"A": {"vi": "A", "en": "A"}, "B": {"vi": "B", "en": "B"}},
            "answer": "A",
            "block": 1
          },
          {
            "number": 2,
            "vi_question": "Thiếu code_id",
            "en_question": "Missing code_id",
            "options": {"A": {"vi": "A", "en": "A"}},
            "answer": "A"
          }
        ]
      }
      ''';

      final QuestionBank bank = QuestionBank.fromJsonString(json);
      expect(bank.total, 1);
      expect(bank.skippedCount, 1);
      expect(bank.questions.first.id, 'K01-001');
    });
  });

  group('QuestionRepositoryImpl', () {
    test('loadQuestions trả về danh sách câu hỏi từ asset', () async {
      final QuestionRepositoryImpl repository = QuestionRepositoryImpl(
        dataSource: QuestionLocalDataSource(),
      );

      final Result<List<Question>> result = await repository.loadQuestions();
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, isNotEmpty);
    });

    test('loadQuestionByCode tìm đúng câu theo mã', () async {
      final QuestionRepositoryImpl repository = QuestionRepositoryImpl(
        dataSource: QuestionLocalDataSource(),
      );

      final Result<Question> result =
          await repository.loadQuestionByCode('K01-001');
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.id, 'K01-001');
      expect(result.valueOrNull!.answer, isNotEmpty);
    });

    test('loadQuestionByCode trả Failure notFound khi mã không tồn tại', () async {
      final QuestionRepositoryImpl repository = QuestionRepositoryImpl(
        dataSource: QuestionLocalDataSource(),
      );

      final Result<Question> result =
          await repository.loadQuestionByCode('K99-999');
      expect(result.isFailure, isTrue);
      expect(result.errorOrNull!.code, 'question_not_found');
    });

    test('lọc theo cấp độ và tìm kiếm theo từ khoá', () async {
      final QuestionRepositoryImpl repository = QuestionRepositoryImpl(
        dataSource: QuestionLocalDataSource(),
      );

      final Result<List<Question>> remember =
          await repository.getQuestionsByLevel('remember');
      expect(remember.isSuccess, isTrue);
      expect(remember.valueOrNull, isNotEmpty);
      for (final Question question in remember.valueOrNull!) {
        expect(question.level, 'remember');
      }

      final Result<List<Question>> search =
          await repository.searchQuestions('const');
      expect(search.isSuccess, isTrue);
    });
  });
}
