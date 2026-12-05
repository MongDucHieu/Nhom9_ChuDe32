import 'package:bilingual_quiz_app/ui/theme/vietnam_date_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Vietnamese date ordering', () {
    test('vi locale puts the day before the month', () async {
      await initializeDateFormatting('vi');
      // Locale vi dùng thứ tự ngày/tháng/năm (d/M/y), khác với en_US (M/d/y).
      expect(DateFormat.yMd('vi').format(DateTime(2026, 12, 2)), '2/12/2026');
      expect(
        DateFormat.yMd('en_US').format(DateTime(2026, 12, 2)),
        '12/2/2026',
      );
    });
  });

  group('VietnamCalendarDelegate', () {
    const delegate = VietnamCalendarDelegate();

    test('formats every date variant as DD/MM/YYYY', () {
      final date = DateTime(2026, 12, 2);
      const expected = '02/12/2026';
      final localizations = _FakeLocalizations();

      expect(delegate.formatMediumDate(date, localizations), expected);
      expect(delegate.formatCompactDate(date, localizations), expected);
      expect(delegate.formatShortDate(date, localizations), expected);
      expect(delegate.formatFullDate(date, localizations), expected);
    });

    test('parses a DD/MM/YYYY value typed by hand', () {
      final localizations = _FakeLocalizations();
      expect(
        delegate.parseCompactDate('02/12/2026', localizations),
        DateTime(2026, 12, 2),
      );
    });

    test('rejects an invalid date instead of throwing', () {
      final localizations = _FakeLocalizations();
      expect(delegate.parseCompactDate('99/99/2026', localizations), isNull);
      expect(delegate.parseCompactDate('abc', localizations), isNull);
      expect(delegate.parseCompactDate(null, localizations), isNull);
    });
  });
}

/// Bản localizations giả: các hàm định dạng của delegate đã ghi đè nên không
/// dùng tới, nhưng vẫn cần một instance hợp lệ để truyền vào.
class _FakeLocalizations implements MaterialLocalizations {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('not needed for this test');
}
