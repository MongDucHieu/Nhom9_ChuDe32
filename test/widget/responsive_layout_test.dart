/// Kiểm tra giao diện không tràn (overflow) trên mobile lẫn desktop,
/// và các vùng chạm / bề rộng đọc đáp ứng chuẩn tiếp cận.
library;

import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/l10n/app_strings.dart';
import 'package:bilingual_quiz_app/logic/providers/language_provider.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';
import 'package:bilingual_quiz_app/ui/widgets/option_tile.dart';
import 'package:bilingual_quiz_app/ui/widgets/question_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Kích thước màn hình: mobile hẹp và desktop rộng.
const _mobile = Size(360, 740);
const _tablet = Size(768, 1024);
const _desktop = Size(1440, 900);

Widget _wrap(Widget child, {AppLang lang = AppLang.vi}) =>
    ChangeNotifierProvider<LanguageProvider>(
      create: (_) => LanguageProvider(initial: lang),
      child: AppStringsScope(
        strings: AppStrings.of(lang),
        child: MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );

final _longQuestion = Question(
  number: 1,
  codeId: 'K01-001',
  block: 1,
  level: 'apply',
  levelVi: 'Vận dụng',
  topicVi: 'Ngôn ngữ Dart',
  topicEn: 'The Dart language',
  viQuestion:
      'Trong Dart, từ khoá nào tạo ra một hằng số biên dịch được đánh giá tại thời điểm biên dịch và không thể thay đổi trong vòng đời chương trình?',
  enQuestion:
      'In Dart, which keyword creates a compile-time constant that is evaluated during compilation and can never be changed during the lifetime of the program?',
  options: const {
    'A': 'final',
    'B': 'var',
    'C': 'const',
    'D': 'late',
  },
  optionsEn: const {
    'A': 'final',
    'B': 'var',
    'C': 'const',
    'D': 'late',
  },
  answer: 'C',
  code: '  const int x = 10;\n  final y = 20;\n  var z = 30;',
  explanationVi:
      'const là hằng số biên dịch: giá trị được xác định lúc biên dịch và không thể gán lại.',
  explanationEn:
      'const declares a compile-time constant whose value is fixed at compilation time and cannot be reassigned.',
  source: 'https://dart.dev/language/variables',
);

void main() {
  group('Responsive', () {
    for (final entry in {
      'mobile': _mobile,
      'tablet': _tablet,
      'desktop': _desktop,
    }.entries) {
      testWidgets('QuestionCard không tràn ở ${entry.key}', (tester) async {
        tester.view.physicalSize = entry.value * tester.view.devicePixelRatio;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _wrap(
            QuestionCard(
              question: _longQuestion,
              lang: AppLang.both,
              selected: 'C',
              revealAnswer: true,
              onNext: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Danh sách đáp án dài không tràn ở mobile', (tester) async {
      tester.view.physicalSize = _mobile * tester.view.devicePixelRatio;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              OptionTile(
                label: 'A',
                text:
                    'Một đáp án rất dài để kiểm tra xem văn bản có bị tràn ra '
                    'ngoài ô khi màn hình hẹp hay không',
                textEn: 'A very long answer option to verify no overflow',
                isBilingual: true,
              ),
              OptionTile(
                label: 'B',
                text: 'const',
                isCorrect: true,
                isAnswered: true,
                selected: true,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('Accessibility', () {
    testWidgets('Vùng chạm của OptionTile đạt tối thiểu 48dp', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const OptionTile(label: 'A', text: 'const'),
        ),
      );

      final size = tester.getSize(find.byType(OptionTile));
      expect(size.height, greaterThanOrEqualTo(48.0));
    });

    testWidgets('Vùng chạm của OptionTile giữ nguyên khi đổi trạng thái', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const OptionTile(label: 'A', text: 'const')),
      );
      final before = tester.getSize(find.byType(OptionTile));

      await tester.pumpWidget(
        _wrap(
          const OptionTile(
            label: 'A',
            text: 'const',
            isAnswered: true,
            selected: true,
            isCorrect: true,
          ),
        ),
      );
      final after = tester.getSize(find.byType(OptionTile));

      // Đổi trạng thái không được làm nhảy layout.
      expect(after.height, closeTo(before.height, 0.5));
    });
  });

  group('Layout tokens', () {
    test('Nội dung đọc dài bị giới hạn bề rộng', () {
      expect(AppStyles.maxReadingWidth, lessThanOrEqualTo(720));
      expect(AppStyles.maxContentWidth, greaterThan(AppStyles.maxReadingWidth));
    });
  });
}
