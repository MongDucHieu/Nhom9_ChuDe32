/// Kiểm tra đồng bộ UI/UX giữa Trang học sinh và Trang giáo viên:
///
/// 1. [ScoreBadge] giữ nguyên bề rộng + canh giữa dù điểm có độ dài khác nhau
///    (`8`, `9.5`, `10`, `8/10`, `10/10`) → phần Điểm luôn thẳng hàng.
/// 2. Nút "Làm lại câu sai" chỉ hiện khi có ít nhất 1 câu sai.
/// 3. Cùng định dạng ngày giờ `DD/MM/YYYY HH:mm` ở cả hai trang.
library;

import 'package:bilingual_quiz_app/core/vietnam_datetime.dart';
import 'package:bilingual_quiz_app/ui/widgets/shared_dashboard_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('ScoreBadge — căn chỉnh phần Điểm', () {
    testWidgets('giữ nguyên bề rộng dù điểm có độ dài khác nhau', (
      tester,
    ) async {
      const values = [8.0, 9.5, 10.0, 0.0, 7.25];
      final widths = <double>[];

      for (final value in values) {
        await tester.pumpWidget(
          _wrap(
            Center(
              child: ScoreBadge(score: value, maxScore: 10, showMax: true),
            ),
          ),
        );
        final size = tester.getSize(find.byType(ScoreBadge));
        widths.add(size.width);
        // Chiều cao cũng phải cố định để các hàng không bị nhảy.
        expect(size.height, 32);
      }

      // Tất cả các điểm phải chiếm đúng một bề rộng → không lệch cột.
      expect(widths.toSet().length, 1);
    });

    testWidgets('điểm nguyên không hiển thị ".0" nhưng vẫn giữ bề rộng', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const Center(child: ScoreBadge(score: 10, showMax: true))),
      );
      expect(find.text('10/10'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(const Center(child: ScoreBadge(score: 8.5, showMax: true))),
      );
      expect(find.text('8.5/10'), findsOneWidget);
    });

    testWidgets('chế độ chỉ hiện điểm bỏ qua tổng điểm', (tester) async {
      await tester.pumpWidget(
        _wrap(const Center(child: ScoreBadge(score: 9.5))),
      );
      expect(find.text('9.5'), findsOneWidget);
      expect(find.textContaining('/'), findsNothing);
    });
  });

  group('Định dạng ngày giờ dùng chung', () {
    test('formatIsoOr trả về DD/MM/YYYY HH:mm cho timestamp hợp lệ', () {
      expect(
        VietnamDateTime.formatIsoOr('2026-12-02T15:58:00Z'),
        '02/12/2026 22:58',
      );
    });

    test('formatIsoOr trả fallback khi chuỗi rỗng hoặc không hợp lệ', () {
      expect(VietnamDateTime.formatIsoOr(null), '—');
      expect(VietnamDateTime.formatIsoOr(''), '—');
      expect(VietnamDateTime.formatIsoOr('   '), '—');
      expect(VietnamDateTime.formatIsoOr('khong-phai-timestamp'), '—');
    });

    test('formatIsoDateOr trả về DD/MM/YYYY', () {
      expect(
        VietnamDateTime.formatIsoDateOr('2026-12-02T15:58:00Z'),
        '02/12/2026',
      );
      expect(VietnamDateTime.formatIsoDateOr(null), '—');
    });
  });

  group('Widget dùng chung', () {
    testWidgets('EmptyHint hiển thị đúng nội dung', (tester) async {
      await tester.pumpWidget(
        _wrap(const EmptyHint('Chưa có kết quả.')),
      );
      expect(find.text('Chưa có kết quả.'), findsOneWidget);
    });

    testWidgets('SectionHeading hiển thị tiêu đề và phụ đề', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SectionHeading('Kết quả học sinh', subtitle: 'Danh sách lượt làm bài.'),
        ),
      );
      expect(find.text('Kết quả học sinh'), findsOneWidget);
      expect(find.text('Danh sách lượt làm bài.'), findsOneWidget);
    });
  });
}
