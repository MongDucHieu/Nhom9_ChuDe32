/// Widget-test TV3: kiểm tra trợ năng cho Trang chủ và màn Luyện tập.
library;

import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/logic/providers/practice_provider.dart';
import 'package:bilingual_quiz_app/ui/screens/home_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/practice_screen.dart';
import 'package:bilingual_quiz_app/ui/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../helpers/fakes.dart';

Widget _app({required Widget home}) => ChangeNotifierProvider<LanguageProvider>(
  create: (_) => LanguageProvider(initial: AppLang.vi),
  child: AppStringsScope(
    strings: AppStrings.of(AppLang.vi),
    child: MaterialApp(theme: AppTheme.light, home: home),
  ),
);

Future<void> _expectAccessibilityGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  testWidgets(
    'TV3 04: HomeScreen đạt nhãn semantics, tương phản và vùng chạm',
    (tester) async {
      await tester.pumpWidget(_app(home: const HomeScreen()));

      expect(find.bySemanticsLabel('Luyện tập'), findsOneWidget);
      expect(find.bySemanticsLabel('Thi thử'), findsOneWidget);
      expect(find.bySemanticsLabel('Cài đặt'), findsOneWidget);
      await _expectAccessibilityGuidelines(tester);
    },
  );

  testWidgets(
    'TV3 04: PracticeScreen đạt nhãn semantics, tương phản và vùng chạm',
    (tester) async {
      final provider = PracticeProvider(
        questionRepository: FakeQuestionRepository([
          fakeQuestion(number: 1, answer: 'A'),
        ]),
      );
      addTearDown(provider.dispose);

      await tester.pumpWidget(
        _app(home: PracticeScreen(provider: provider, count: 1)),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(RegExp('Lựa chọn A')), findsOneWidget);
      await _expectAccessibilityGuidelines(tester);
    },
  );
}
