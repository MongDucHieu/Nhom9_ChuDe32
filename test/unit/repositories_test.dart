/// Unit test cho các repository và bảng chuỗi đa ngôn ngữ.
library;

import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/repositories/history_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/question_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  group('AppStrings', () {
    test('tiếng Việt và tiếng Anh trả về chuỗi khác nhau', () {
      expect(
        AppStrings(AppLanguage.vi).appSubtitle,
        isNot(AppStrings(AppLanguage.en).appSubtitle),
      );
    });

    test('fromCode trả về đúng ngôn ngữ', () {
      expect(AppStrings.fromCode('en').language, AppLanguage.en);
      expect(AppStrings.fromCode('vi').language, AppLanguage.vi);
      expect(AppStrings.fromCode(null).language, AppLanguage.vi);
    });

    test('questionProgress thay thế đúng placeholder', () {
      expect(AppStrings(AppLanguage.vi).questionProgress(3, 20), 'Câu 3/20');
      expect(
        AppStrings(AppLanguage.en).questionProgress(3, 20),
        'Question 3/20',
      );
    });

    test('chuỗi lạ trả về chính khoá', () {
      expect(AppStrings(AppLanguage.vi).t('khong.co.key'), 'khong.co.key');
    });
  });

  group('AppSettings', () {
    test('copyWith chỉ thay đổi trường được chỉ định', () {
      const AppSettings base = AppSettings();

      final AppSettings updated = base.copyWith(languageCode: 'en');

      expect(updated.languageCode, 'en');
      expect(updated.showEnglish, base.showEnglish);
      expect(updated.showExplanations, base.showExplanations);
    });

    test('toJson và fromJson giữ nguyên dữ liệu', () {
      const AppSettings settings = AppSettings(
        languageCode: 'en',
        showEnglish: false,
        showExplanations: false,
        shuffleOptions: true,
        examTimerEnabled: false,
      );

      final AppSettings restored = AppSettings.fromJson(settings.toJson());

      expect(restored.languageCode, 'en');
      expect(restored.showEnglish, isFalse);
      expect(restored.showExplanations, isFalse);
      expect(restored.shuffleOptions, isTrue);
      expect(restored.examTimerEnabled, isFalse);
    });
  });

  group('QuizResult', () {
    test('tính điểm và tỉ lệ đúng', () {
      final QuizResult result = buildSampleResult(
        totalQuestions: 10,
        correctCount: 8,
      );

      expect(result.wrongCount, 2);
      expect(result.accuracy, closeTo(0.8, 0.001));
      expect(result.score, closeTo(8.0, 0.001));
    });

    test('toJson và fromJson giữ nguyên dữ liệu', () {
      final QuizResult result = buildSampleResult(
        wrongQuestionIds: <String>['K01-002'],
      );

      final QuizResult restored = QuizResult.fromJson(result.toJson());

      expect(restored.id, result.id);
      expect(restored.correctCount, result.correctCount);
      expect(restored.wrongQuestionIds, <String>['K01-002']);
    });
  });

  group('Fake repositories', () {
    test('FakeQuestionRepository lọc theo cấp độ', () async {
      final FakeQuestionRepository repository = FakeQuestionRepository(
        questions: buildSampleQuestions(count: 3),
      );

      final result = await repository.getQuestionsByLevel('remember');

      expect(result.valueOrNull?.length, 3);
    });

    test('FakeHistoryRepository gộp câu sai', () async {
      final FakeHistoryRepository repository = FakeHistoryRepository();

      await repository.addResult(
        buildSampleResult(wrongQuestionIds: <String>['K01-005']),
      );

      expect(repository.wrongQuestionIds, <String>['K01-005']);
    });

    test('FakeSettingsRepository lưu cài đặt', () async {
      final FakeSettingsRepository repository = FakeSettingsRepository();

      await repository.setLanguage('en');

      expect(repository.current.languageCode, 'en');
    });

    test('fake thực thi đúng interface', () {
      expect(FakeQuestionRepository(), isA<QuestionRepository>());
      expect(FakeHistoryRepository(), isA<HistoryRepository>());
      expect(FakeSettingsRepository(), isA<SettingsRepository>());
    });
  });
}
