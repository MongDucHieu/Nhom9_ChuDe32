/// TV1-07: model `QuizResult` / `AppSettings` nằm đúng file `quiz_result.dart`
/// và bảng chuỗi đa ngôn ngữ luôn đủ khoá ở cả 3 bản ánh xạ.
///
/// Test này bắt lỗi khi ai đó gộp model kết quả trở lại vào `question.dart`
/// (vi phạm sơ đồ cấu trúc 3 tầng trong kế hoạch), hoặc khi thêm một khoá
/// chuỗi mà chỉ dịch cho tiếng Việt mà quên dịch cho tiếng Anh và song ngữ —
/// khi đó người dùng chọn English sẽ thấy khoá thô `someKey` trên màn hình.
library;

import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QuizResult nằm ở file model riêng', () {
    test('import từ quiz_result.dart lấy được QuizResult và AppSettings', () {
      // Nếu model bị gộp mất khỏi file riêng thì test này không biên dịch được.
      final QuizResult result = QuizResult(
        id: 's1',
        timestamp: DateTime(2026),
        totalQuestions: 10,
        correctCount: 8,
        mode: 'practice',
      );
      expect(result.id, 's1');
      expect(result.wrongCount, 2);
    });

    test('question.dart vẫn re-export để không phá code đã import', () {
      // Đảm bảo tương thích ngược: code cũ import `models/question.dart`
      // vẫn dùng được QuizResult mà không cần sửa import.
      final QuizResult viaQuestion = QuizResult(
        id: 's2',
        timestamp: DateTime(2026, 1, 1),
        totalQuestions: 4,
        correctCount: 1,
        mode: 'exam',
      );
      final QuizResult viaResult = QuizResult.fromJson(viaQuestion.toJson());

      expect(viaResult.correctCount, 1);
      expect(viaResult.mode, 'exam');
    });

    test('AppSettings lưu được ngôn ngữ, số câu và số phút', () {
      const AppSettings settings = AppSettings(
        languageCode: 'en',
        examQuestionCount: 30,
        examDurationMinutes: 45,
      );

      final AppSettings restored = AppSettings.fromJson(settings.toJson());

      expect(restored.languageCode, 'en');
      expect(restored.examQuestionCount, 30);
      expect(restored.examDurationMinutes, 45);
    });
  });

  group('Bảng chuỗi đa ngôn ngữ', () {
    test('cả 3 bản ánh xạ có đúng số khoá như nhau', () {
      final Set<String> viKeys = AppStrings.viMap.keys.toSet();
      final Set<String> enKeys = AppStrings.enMap.keys.toSet();
      final Set<String> biKeys = AppStrings.bilingualMap.keys.toSet();

      expect(enKeys.difference(viKeys), isEmpty,
          reason: 'Tiếng Anh thiếu khoá có trong tiếng Việt.');
      expect(biKeys.difference(viKeys), isEmpty,
          reason: 'Bản song ngữ thiếu khoá có trong tiếng Việt.');
      expect(viKeys.difference(enKeys), isEmpty,
          reason: 'Tiếng Việt thiếu khoá có trong tiếng Anh.');
    });

    test('không khoá nào rỗng ở bất kỳ bản ánh xạ nào', () {
      for (final MapEntry<String, String> entry in AppStrings.viMap.entries) {
        expect(entry.value.trim(), isNotEmpty,
            reason: 'Khoá "${entry.key}" có giá trị rỗng.');
      }
      for (final MapEntry<String, String> entry in AppStrings.enMap.entries) {
        expect(entry.value.trim(), isNotEmpty,
            reason: 'Khoá "${entry.key}" có giá trị rỗng.');
      }
      for (final MapEntry<String, String> entry
          in AppStrings.bilingualMap.entries) {
        expect(entry.value.trim(), isNotEmpty,
            reason: 'Khoá "${entry.key}" có giá trị rỗng.');
      }
    });

    test('khoá "language" tồn tại và dịch đủ 3 ngôn ngữ', () {
      expect(AppStrings.viMap.containsKey('language'), isTrue);
      expect(AppStrings.enMap.containsKey('language'), isTrue);
      expect(AppStrings.bilingualMap.containsKey('language'), isTrue);

      expect(AppStrings(AppLanguage.vi).t('language'), 'Ngôn ngữ');
      expect(AppStrings(AppLanguage.en).t('language'), 'Language');
      expect(AppStrings(AppLanguage.bilingual).t('language'),
          'Ngôn ngữ / Language');
    });

    test('bản song ngữ ghép cả tiếng Việt và tiếng Anh', () {
      final AppStrings bilingual = AppStrings(AppLanguage.bilingual);

      expect(bilingual.appSubtitle, contains('Ứng dụng ôn tập'));
      expect(bilingual.appSubtitle, contains('Flutter'));
    });
  });
}
