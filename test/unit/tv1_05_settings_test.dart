/// TV1-05: đổi ngôn ngữ và đọc lại đúng.
///
/// Test này bắt lỗi khi `LanguageProvider` đổi ngôn ngữ trên giao diện nhưng
/// không lưu xuống bộ nhớ, hoặc khi lưu sai khoá khiến mở lại app bị mất
/// ngôn ngữ đã chọn.
library;

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/data/repositories/settings_repository_impl.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_local_store.dart';
import '../helpers/fakes.dart';

void main() {
  group('Đổi ngôn ngữ qua fake lưu trữ', () {
    test('đổi ngôn ngữ được lưu và đọc lại đúng', () async {
      final FakeLocalStore store = FakeLocalStore();
      final SettingsRepositoryImpl repository =
          SettingsRepositoryImpl(store: LocalStore(backend: store));

      expect((await repository.setLanguage('en')).isSuccess, isTrue);
      expect((await repository.setLanguage('bilingual')).isSuccess, isTrue);

      final Result<AppSettings> settings = await repository.getSettings();
      expect(settings.isSuccess, isTrue);
      expect(settings.valueOrNull!.languageCode, 'bilingual');
    });

    test('ngôn ngữ không mất khi tắt app rồi mở lại', () async {
      final FakeLocalStore store = FakeLocalStore();
      final SettingsRepositoryImpl first =
          SettingsRepositoryImpl(store: LocalStore(backend: store));
      await first.setLanguage('en');

      // Mở lại app -> repository mới trên cùng bộ nhớ.
      final FakeLocalStore reopened = FakeLocalStore(store.data);
      final SettingsRepositoryImpl second =
          SettingsRepositoryImpl(store: LocalStore(backend: reopened));

      final Result<AppSettings> settings = await second.getSettings();
      expect(settings.valueOrNull!.languageCode, 'en');
    });

    test('chưa lưu gì thì đọc ra ngôn ngữ mặc định tiếng Việt', () async {
      final FakeLocalStore store = FakeLocalStore();
      final SettingsRepositoryImpl repository =
          SettingsRepositoryImpl(store: LocalStore(backend: store));

      final Result<AppSettings> settings = await repository.getSettings();
      expect(settings.isSuccess, isTrue);
      expect(settings.valueOrNull!.languageCode, 'vi');
    });

    test('dùng đúng khoá lưu trữ "settings" theo đặc tả', () async {
      final FakeLocalStore store = FakeLocalStore();
      final SettingsRepositoryImpl repository =
          SettingsRepositoryImpl(store: LocalStore(backend: store));

      await repository.setLanguage('en');

      expect(store.data.containsKey('settings'), isTrue);
    });

    test('cấu hình bài thi cũng được lưu kèm ngôn ngữ', () async {
      final FakeLocalStore store = FakeLocalStore();
      final SettingsRepositoryImpl repository =
          SettingsRepositoryImpl(store: LocalStore(backend: store));

      await repository.setLanguage('en');
      await repository.setExamQuestionCount(50);
      await repository.setExamDurationMinutes(45);

      final Result<AppSettings> settings = await repository.getSettings();
      expect(settings.valueOrNull!.languageCode, 'en');
      expect(settings.valueOrNull!.examQuestionCount, 50);
      expect(settings.valueOrNull!.examDurationMinutes, 45);
    });
  });

  group('LanguageProvider đổi ngôn ngữ', () {
    test('setLanguage cập nhật giao diện và trả về true', () async {
      final FakeSettingsRepository repository = FakeSettingsRepository();
      final LanguageProvider provider =
          LanguageProvider(settingsRepository: repository);

      expect(provider.language, AppLanguage.vi);

      final bool changed = await provider.setLanguage(AppLanguage.en);

      expect(changed, isTrue);
      expect(provider.language, AppLanguage.en);
      expect(provider.languageCode, 'en');
      expect(repository.current.languageCode, 'en');
    });

    test('setLanguage với cùng ngôn ngữ hiện tại trả về false', () async {
      final FakeSettingsRepository repository = FakeSettingsRepository();
      final LanguageProvider provider =
          LanguageProvider(settingsRepository: repository);

      final bool changed = await provider.setLanguage(AppLanguage.vi);

      expect(changed, isFalse);
    });

    test('load đọc lại ngôn ngữ đã lưu từ bộ nhớ', () async {
      final FakeSettingsRepository repository = FakeSettingsRepository(
        settings: const AppSettings(languageCode: 'bilingual'),
      );
      final LanguageProvider provider =
          LanguageProvider(settingsRepository: repository);

      await provider.load();

      expect(provider.initialized, isTrue);
      expect(provider.language, AppLanguage.bilingual);
    });

    test('chuỗi hiển thị đổi theo ngôn ngữ đang chọn', () async {
      final FakeSettingsRepository repository = FakeSettingsRepository();
      final LanguageProvider provider =
          LanguageProvider(settingsRepository: repository);

      expect(provider.strings.home, 'Trang chủ');
      await provider.setLanguage(AppLanguage.en);
      expect(provider.strings.home, 'Home');
      await provider.setLanguage(AppLanguage.bilingual);
      expect(provider.strings.home, 'Trang chủ / Home');
    });
  });
}
