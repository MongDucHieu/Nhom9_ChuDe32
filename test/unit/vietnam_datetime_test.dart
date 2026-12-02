import 'package:bilingual_quiz_app/core/vietnam_datetime.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('converts UTC timestamps to Vietnamese date and time', () {
    expect(
      VietnamDateTime.formatIso('2026-12-02T15:58:13.753+00:00'),
      '22:58 02/12/2026',
    );
  });

  test('keeps the same instant when input already has the Vietnam offset', () {
    expect(
      VietnamDateTime.formatIso('2026-12-02T22:58:13+07:00'),
      '22:58 02/12/2026',
    );
  });

  test('formats DateTime values using the same Vietnam display format', () {
    expect(
      VietnamDateTime.formatDateTime(DateTime.utc(2026, 12, 2, 15, 58)),
      '22:58 02/12/2026',
    );
  });

  test('preserves invalid timestamp text for diagnosis', () {
    expect(VietnamDateTime.formatIso('not-a-timestamp'), 'not-a-timestamp');
  });
}
