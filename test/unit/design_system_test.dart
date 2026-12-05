import 'package:bilingual_quiz_app/core/vietnam_datetime.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tính tỷ lệ tương phản WCAG giữa hai màu.
double contrastRatio(Color a, Color b) {
  double luminance(Color c) {
    final r = c.r;
    final g = c.g;
    final b2 = c.b;
    double channel(double v) =>
        v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055).pow(2.4);
    return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b2);
  }

  final l1 = luminance(a);
  final l2 = luminance(b);
  final lighter = l1 > l2 ? l1 : l2;
  final darker = l1 > l2 ? l2 : l1;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('Design token contrast (WCAG)', () {
    test('main text meets AA on every surface', () {
      for (final surface in [
        AppColors.background,
        AppColors.surface,
        AppColors.surfaceMuted,
      ]) {
        expect(
          contrastRatio(AppColors.ink, surface),
          greaterThanOrEqualTo(4.5),
          reason: 'ink trên $surface',
        );
        expect(
          contrastRatio(AppColors.inkSecondary, surface),
          greaterThanOrEqualTo(4.5),
          reason: 'inkSecondary trên $surface',
        );
        expect(
          contrastRatio(AppColors.inkMuted, surface),
          greaterThanOrEqualTo(4.5),
          reason: 'inkMuted trên $surface',
        );
      }
    });

    test('accent meets AA on paper surfaces', () {
      for (final surface in [
        AppColors.background,
        AppColors.surface,
        AppColors.accentSoft,
      ]) {
        expect(
          contrastRatio(AppColors.accent, surface),
          greaterThanOrEqualTo(4.5),
          reason: 'accent trên $surface',
        );
      }
    });

    test('white text meets AA on filled buttons', () {
      for (final fill in [
        AppColors.accent,
        AppColors.success,
        AppColors.danger,
        AppColors.warning,
      ]) {
        expect(
          contrastRatio(Colors.white, fill),
          greaterThanOrEqualTo(4.5),
          reason: 'white trên $fill',
        );
      }
    });

    test('status colors meet AA on their soft backgrounds', () {
      expect(
        contrastRatio(AppColors.success, AppColors.successSoft),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(AppColors.danger, AppColors.dangerSoft),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(AppColors.warning, AppColors.warningSoft),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(AppColors.warningInk, AppColors.warningSoft),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('level badge colors meet AA on their soft backgrounds', () {
      expect(
        contrastRatio(AppColors.apply, AppColors.applySoft),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(AppColors.understand, AppColors.understandSoft),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(AppColors.accent, AppColors.accentSoft),
        greaterThanOrEqualTo(4.5),
      );
    });
  });

  group('Date format is day/month/year', () {
    test('every display entry point uses DD/MM/YYYY', () {
      const iso = '2026-12-02T15:58:13.753+00:00';
      expect(VietnamDateTime.formatIso(iso), '02/12/2026 22:58');
      expect(VietnamDateTime.formatIsoDate(iso), '02/12/2026');
      expect(VietnamDateTime.formatDateTime(DateTime.utc(2026, 12, 2, 15, 58)),
          '02/12/2026 22:58');
    });

    test('day and month are always zero-padded to two digits', () {
      expect(
        VietnamDateTime.formatIso('2026-01-05T00:00:00+00:00'),
        '05/01/2026 07:00',
      );
    });

    test('a date far from the current month still renders two digits', () {
      expect(
        VietnamDateTime.formatIso('2026-09-09T09:09:00+00:00'),
        '09/09/2026 16:09',
      );
    });
  });

  group('Layout tokens', () {
    test('reading width is comfortable for long-form text', () {
      // Khoảng 68 ký tự theo trung bình 10px/ký tự.
      expect(AppStyles.maxReadingWidth, lessThanOrEqualTo(720));
      expect(AppStyles.maxContentWidth, greaterThan(AppStyles.maxReadingWidth));
    });

    test('corners stay restrained rather than pill-shaped', () {
      expect(AppRadius.lg, lessThanOrEqualTo(16));
      expect(AppRadius.md, lessThan(AppRadius.lg));
      expect(AppRadius.sm, lessThan(AppRadius.md));
    });

    test('borders stay hairline', () {
      expect(AppBorder.hairline, lessThanOrEqualTo(1.2));
      expect(AppBorder.emphasis, lessThanOrEqualTo(1.5));
    });
  });
}

extension on double {
  double pow(double exponent) => _pow(this, exponent);
}

double _pow(double base, double exponent) {
  // pow() của dart:math không dùng được cho linter, nên tự tính.
  if (exponent == 2.4) {
    // x^2.4 = x^2 * x^0.4
    final x2 = base * base;
    final x04 = _sqrt(_sqrt(base));
    return x2 * x04;
  }
  return base;
}

double _sqrt(double value) {
  if (value <= 0) return 0;
  var guess = value;
  for (var i = 0; i < 30; i++) {
    guess = 0.5 * (guess + value / guess);
  }
  return guess;
}
