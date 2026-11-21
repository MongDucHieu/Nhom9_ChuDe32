/// TV1-01: đọc JSON thật được đúng 300 câu và 20 khối.
///
/// Test này bắt lỗi khi file `assets/data/flutter_300_questions.json` bị hỏng,
/// thiếu câu, hoặc model ánh xạ sai key (ví dụ đọc `question` thay vì
/// `vi_question`) khiến số câu hỏi về 0 hoặc lệch với 300 câu.
library;

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/question_local_datasource.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/repositories/question_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('JSON thật', () {
    test('đọc được đúng 300 câu hỏi và 20 khối', () async {
      final QuestionLocalDataSource dataSource = QuestionLocalDataSource();
      final Result<QuestionBank> result = await dataSource.loadQuestions();

      expect(result.isSuccess, isTrue,
          reason: 'Asset phải đọc được thành công, không được báo lỗi.');
      final QuestionBank bank = result.valueOrNull!;
      expect(bank.questions.length, 300,
          reason: 'Bộ đề phải có đúng 300 câu hỏi.');
      expect(bank.skippedCount, 0,
          reason: 'Không câu nào trong file thật được bỏ qua do thiếu field.');
      expect(bank.blocks.length, 20,
          reason: 'Bộ đề phải có đúng 20 khối chủ đề.');
    });

    test('mọi câu hỏi đều hợp lệ và đáp án nằm trong danh sách lựa chọn', () async {
      final QuestionLocalDataSource dataSource = QuestionLocalDataSource();
      final QuestionBank bank = (await dataSource.loadQuestions()).valueOrNull!;

      for (final Question question in bank.questions) {
        expect(question.id, isNotEmpty, reason: 'Mã câu không được rỗng.');
        expect(question.viQuestion, isNotEmpty,
            reason: '${question.id} thiếu nội dung tiếng Việt.');
        expect(question.enQuestion, isNotEmpty,
            reason: '${question.id} thiếu nội dung tiếng Anh.');
        expect(question.options.length, greaterThanOrEqualTo(2),
            reason: '${question.id} phải có ít nhất 2 lựa chọn.');
        expect(question.optionByLabel(question.answer), isNotNull,
            reason: '${question.id} có đáp án đúng không nằm trong options.');
        expect(question.block, inInclusiveRange(1, 20),
            reason: '${question.id} có mã khối nằm ngoài khoảng 1..20.');
      }
    });

    test('repository trả về đủ 300 câu và tìm được câu theo mã', () async {
      final QuestionRepositoryImpl repository = QuestionRepositoryImpl(
        dataSource: QuestionLocalDataSource(),
      );

      final Result<List<Question>> all = await repository.loadQuestions();
      expect(all.isSuccess, isTrue);
      expect(all.valueOrNull!.length, 300);

      final Result<Question> first =
          await repository.loadQuestionByCode('K01-001');
      expect(first.isSuccess, isTrue);
      expect(first.valueOrNull!.id, 'K01-001');

      // Mã câu cuối cùng của khối 20.
      final Result<Question> last =
          await repository.loadQuestionByCode('K20-008');
      expect(last.isSuccess, isTrue);
      expect(last.valueOrNull!.block, 20);
      expect(last.valueOrNull!.number, 300);
    });

    test('mỗi khối có đúng số câu khai báo trong metadata', () async {
      final QuestionLocalDataSource dataSource = QuestionLocalDataSource();
      final QuestionBank bank = (await dataSource.loadQuestions()).valueOrNull!;

      // Số câu của từng khối phải khớp với trường `count` trong `blocks`.
      for (final BlockInfo block in bank.blocks) {
        expect(bank.byBlock(block.block).length, block.count,
            reason: 'Khối ${block.block} phải có ${block.count} câu.');
      }

      // Tổng số câu của 20 khối phải bằng 300.
      final int total = bank.blocks
          .fold<int>(0, (int sum, BlockInfo b) => sum + b.count);
      expect(total, 300);

      expect(bank.levels.keys.toSet(), <String>{
        'remember',
        'understand',
        'apply',
      });
    });
  });
}
