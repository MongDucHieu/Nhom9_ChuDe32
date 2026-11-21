/// Unit test cho [LanguageProvider].
library;

import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  group('LanguageProvider', () {
    test('mặc định là tiếng Việt', () {
      final LanguageProvider provider = LanguageProvider(
        settingsRepository: FakeSettingsRepository(),
      );

      expect(provider.language, AppLanguage.vi);
      expect(provider.languageCode, 'vi');
      expect(provider.initialized, isFalse);
    });

    test('load đọc ngôn ngữ đã lưu', () async {
      final LanguageProvider provider = LanguageProvider(
        settingsRepository: FakeSettingsRepository(
          settings: const AppSettings(languageCode: 'en'),
        ),
      );

      await provider.load();

      expect(provider.language, AppLanguage.en);
      expect(provider.initialized, isTrue);
    });

    test('setLanguage đổi và lưu lại', () async {
      final FakeSettingsRepository repository = FakeSettingsRepository();
      final LanguageProvider provider =
          LanguageProvider(settingsRepository: repository);

      final bool changed = await provider.setLanguage(AppLanguage.en);

      expect(changed, isTrue);
      expect(provider.language, AppLanguage.en);
      expect(repository.current.languageCode, 'en');
    });

    test('setLanguage với cùng ngôn ngữ trả về false', () async {
      final LanguageProvider provider = LanguageProvider(
        settingsRepository: FakeSettingsRepository(),
      );

      final bool changed = await provider.setLanguage(AppLanguage.vi);

      expect(changed, isFalse);
    });

    test('setLanguageCode nhận mã không hợp lệ thì dùng tiếng Việt', () async {
      final LanguageProvider provider = LanguageProvider(
        settingsRepository: FakeSettingsRepository(),
      );

      await provider.setLanguageCode('khong-hop-le');

      expect(provider.language, AppLanguage.vi);
    });

    test('resetLanguage đưa về tiếng Việt', () async {
      final LanguageProvider provider = LanguageProvider(
        settingsRepository: FakeSettingsRepository(),
      );
      await provider.setLanguage(AppLanguage.en);

      await provider.resetLanguage();

      expect(provider.language, AppLanguage.vi);
    });

    test('notifyListeners được gọi khi đổi ngôn ngữ', () async {
      final LanguageProvider provider = LanguageProvider(
        settingsRepository: FakeSettingsRepository(),
      );
      int notifyCount = 0;
      provider.addListener(() => notifyCount++);

      await provider.setLanguage(AppLanguage.en);

      expect(notifyCount, 1);
    });

    test('strings trả về bộ chuỗi theo ngôn ngữ', () {
      final LanguageProvider provider = LanguageProvider(
        settingsRepository: FakeSettingsRepository(),
      );

      expect(provider.strings.home, 'Trang chủ');

      provider.setLanguage(AppLanguage.en);

      expect(provider.strings.home, 'Home');
    });
  });
}
