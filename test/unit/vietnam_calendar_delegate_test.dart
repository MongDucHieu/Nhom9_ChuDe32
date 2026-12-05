/// Kiểm tra date picker hiển thị định dạng ngày/tháng/năm kiểu Việt Nam (DD/MM/YYYY).
library;

import 'package:bilingual_quiz_app/ui/theme/vietnam_date_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('VietnamCalendarDelegate', () {
    const delegate = VietnamCalendarDelegate();

    test('Tiêu đề date picker dùng DD/MM/YYYY', () {
      final localizations = _FakeLocalizations();
      final date = DateTime(2026, 12, 2);

      expect(delegate.formatMediumDate(date, localizations), '02/12/2026');
      expect(delegate.formatFullDate(date, localizations), '02/12/2026');
      expect(delegate.formatShortDate(date, localizations), '02/12/2026');
      expect(delegate.formatCompactDate(date, localizations), '02/12/2026');
    });

    test('Ngày có 2 chữ số được đệm 0 ở cả ngày và tháng', () {
      final localizations = _FakeLocalizations();
      final date = DateTime(2026, 1, 5);

      expect(delegate.formatMediumDate(date, localizations), '05/01/2026');
    });

    test('Đọc lại ngày nhập tay theo DD/MM/YYYY', () {
      final localizations = _FakeLocalizations();
      expect(
        delegate.parseCompactDate('02/12/2026', localizations),
        DateTime(2026, 12, 2),
      );
      expect(
        delegate.parseCompactDate('05/01/2026', localizations),
        DateTime(2026, 1, 5),
      );
    });

    test('Ngày không hợp lệ trả về null thay vì ném lỗi', () {
      final localizations = _FakeLocalizations();
      expect(delegate.parseCompactDate('31/02/2026', localizations), isNull);
      expect(delegate.parseCompactDate('abc', localizations), isNull);
      expect(delegate.parseCompactDate('', localizations), isNull);
      expect(delegate.parseCompactDate(null, localizations), isNull);
    });
  });

  group('Nhãn định dạng', () {
    test('Hiển thị hướng dẫn DD/MM/YYYY cho người dùng', () {
      expect(VietnamDateFormat.formatLabel, contains('DD/MM/YYYY'));
    });
  });
}

/// Bản localizations giả: các hàm định dạng đã ghi đè nên không dùng tới.
class _FakeLocalizations implements MaterialLocalizations {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('not needed for this test');
}
