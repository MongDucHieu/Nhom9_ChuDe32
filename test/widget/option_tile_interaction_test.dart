/// Kiểm tra trạng thái tương tác của OptionTile: focus ring, hover, pressed, disabled.
/// Đây là yêu cầu WCAG 2.4.7 (Focus Visible) và 2.4.11 (Focus Not Obscured).
library;

import 'package:bilingual_quiz_app/ui/theme/tokens.dart';
import 'package:bilingual_quiz_app/ui/widgets/option_tile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

/// Tìm container có viền accent (vòng focus) trong cây widget.
Finder _focusRingFinder() => find.byWidgetPredicate((widget) {
  if (widget is! Container) return false;
  final decoration = widget.decoration;
  if (decoration is! BoxDecoration) return false;
  final border = decoration.border;
  if (border is! Border) return false;
  return border.top.color == AppColors.accent.withValues(alpha: 0.55) &&
      border.top.width == 2;
});

void main() {
  group('OptionTile focus ring (WCAG 2.4.7)', () {
    testWidgets('Không có vòng focus khi chưa được focus', (tester) async {
      await tester.pumpWidget(_wrap(const OptionTile(label: 'A', text: 'const')));

      expect(_focusRingFinder(), findsNothing);
    });

    testWidgets('Hiện vòng focus khi điều hướng bằng bàn phím', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(const OptionTile(label: 'A', text: 'const')));

      // Đi tới phần tử tiếp theo trong cây focus.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(_focusRingFinder(), findsOneWidget);
    });

    testWidgets('Bỏ vòng focus khi mất focus', (tester) async {
      await tester.pumpWidget(_wrap(const OptionTile(label: 'A', text: 'const')));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_focusRingFinder(), findsOneWidget);

      // Bỏ focus hoàn toàn khỏi widget.
      final inkWell = tester.widget<InkWell>(
        find.descendant(
          of: find.byType(OptionTile),
          matching: find.byType(InkWell),
        ),
      );
      inkWell.focusNode?.unfocus();
      await tester.pumpAndSettle();

      expect(_focusRingFinder(), findsNothing);
    });
  });

  group('OptionTile tap target', () {
    testWidgets('Chiều cao tối thiểu 48dp', (tester) async {
      await tester.pumpWidget(_wrap(const OptionTile(label: 'A', text: 'const')));

      final size = tester.getSize(find.byType(OptionTile));
      expect(size.height, greaterThanOrEqualTo(48.0));
    });

    testWidgets('Gọi onTap khi người dùng chạm', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(OptionTile(label: 'A', text: 'const', onTap: () => taps++)),
      );

      await tester.tap(find.byType(OptionTile));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('Vẫn hiển thị nội dung khi bị khóa', (tester) async {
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

      expect(find.text('const'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });
  });
}
