import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/repositories/teacher_question_bank_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const csv =
      'id,block,level,level_vi,topic_vi,topic_en,vi_question,en_question,'
      'option_a,option_b,option_c,option_d,answer\n'
      'custom-1,2,understand,Hiểu,Dart,Dart,"Hàm, biến là gì?",'
      '"What is a function?",Một,Two,Three,Four,A';

  test(
    'parses quoted CSV fields and maps answer separately from public data',
    () {
      final result = SupabaseTeacherQuestionBankRepository.parseCsv(csv);

      expect(result, isA<Ok<List<Map<String, dynamic>>>>());
      final question = (result as Ok<List<Map<String, dynamic>>>).value.single;
      expect(question['id'], 'custom-1');
      expect(question['correct_choice'], 'A');
      expect(question['content']['vi_question'], 'Hàm, biến là gì?');
      expect(question['content'].containsKey('answer'), isFalse);
    },
  );

  test('rejects malformed rows and unsupported answer values', () {
    final malformed = SupabaseTeacherQuestionBankRepository.parseCsv(
      '$csv\ncustom-2,2,understand,Hiểu,Dart,Dart,Question,Question,A,B,C,D,E',
    );
    final invalidAnswer = SupabaseTeacherQuestionBankRepository.parseCsv(
      csv.replaceFirst(',Four,A', ',Four,E'),
    );

    expect(malformed.isErr, isTrue);
    expect(invalidAnswer.isErr, isTrue);
  });
}
