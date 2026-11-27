/// Widget-test TV3: màn Cài đặt hiển thị đủ các ô chọn ngôn ngữ và không
/// gây cảnh báo "ListTile background color or ink splashes may be invisible".
///
/// Cảnh báo trên xuất hiện khi RadioListTile nằm trong Container có nền đục,
/// vì ListTile vẽ ink splash lên Material gần nhất nên bị lớp nền che mất.
library;

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/logic/providers/settings_provider.dart';
import 'package:bilingual_quiz_app/ui/screens/settings_screen.dart';
import 'package:bilingual_quiz_app/ui/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../helpers/fakes.dart';

class _Store extends LocalStore {
  Map<String, dynamic> settings = {};
  @override
  Future<Result<Map<String, dynamic>>> loadSettings() async => Result.ok(settings);
  @override
  Future<Result<void>> saveSettings(Map<String, dynamic> value) async {
    settings = Map.of(value);
    return Result.ok(null);
  }
  @override
  Future<Result<void>> clearSettings() async {
    settings = {};
    return Result.ok(null);
  }
}

void main() {
  testWidgets('TV3 05: SettingsScreen đủ 3 lựa chọn ngôn ngữ và không che ink splash', (tester) async {
    final store = _Store();
    final settingsProvider = SettingsProvider(
      store: store,
      historyRepository: FakeHistoryRepo(),
      wrongRepository: FakeWrongRepository(),
    );
    await settingsProvider.load();

    final languageProvider = LanguageProvider(initial: AppLang.vi);

    await tester.pumpWidget(
      ChangeNotifierProvider<LanguageProvider>.value(
        value: languageProvider,
        child: ChangeNotifierProvider<SettingsProvider>.value(
          value: settingsProvider,
          child: AppStringsScope(
            strings: AppStrings.of(AppLang.vi),
            child: MaterialApp(
              theme: AppTheme.light,
              home: SettingsScreen(provider: settingsProvider),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(RadioListTile<AppLang>), findsNWidgets(3));
  });
}
