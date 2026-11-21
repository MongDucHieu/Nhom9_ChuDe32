/// Cài đặt SettingsRepository lưu cài đặt vào SharedPreferences.
library;

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/logic/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this.store);
  final LocalStore store;

  @override
  Future<Result<String>> getLang() => store.loadLang();

  @override
  Future<Result<void>> setLang(String lang) {
    final normalized = lang == 'en' || lang == 'both' ? lang : 'vi';
    return store.saveLang(normalized);
  }

}
