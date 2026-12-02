import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/ui/screens/result_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => AppStringsScope(
  strings: AppStrings.of(AppLang.vi),
  child: MaterialApp(home: child),
);

void main() {
  testWidgets('result screen back button returns to the previous page', (
    tester,
  ) async {
    const result = QuizResult(
      id: 'result-1',
      dateIso: '2026-12-02T00:00:00.000Z',
      mode: 'mock',
      total: 10,
      correct: 7,
      questionNumbers: [],
      wrongNumbers: [],
    );

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ResultScreen(result: result),
                  ),
                ),
                child: const Text('Mở kết quả'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở kết quả'));
    await tester.pumpAndSettle();
    expect(find.text('7.0 / 10'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Mở kết quả'), findsOneWidget);
  });
}
