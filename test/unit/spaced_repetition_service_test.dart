import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/logic/services/spaced_repetition_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const service = SpacedRepetitionService();
  final reviewedAt = DateTime.utc(2026, 12, 2);

  test('uses SM-2 intervals of one day, six days, then ease multiplier', () {
    final first = service.review(
      previous: null,
      quality: 4,
      reviewedAt: reviewedAt,
    );
    final second = service.review(
      previous: first,
      quality: 4,
      reviewedAt: reviewedAt,
    );
    final third = service.review(
      previous: second,
      quality: 4,
      reviewedAt: reviewedAt,
    );

    expect(first.intervalDays, 1);
    expect(second.intervalDays, 6);
    expect(third.intervalDays, 15);
    expect(third.repetitions, 3);
  });

  test(
    'failed review resets interval and persists the next due date',
    () async {
      SharedPreferences.setMockInitialValues({});
      final first = service.review(
        previous: null,
        quality: 5,
        reviewedAt: reviewedAt,
      );
      final failed = service.review(
        previous: first,
        quality: 1,
        reviewedAt: reviewedAt,
      );
      const store = LocalStore();

      expect(failed.repetitions, 0);
      expect(failed.intervalDays, 1);
      expect(failed.easeFactor, greaterThanOrEqualTo(1.3));
      await store.saveSpacedRepetitionSchedules({'K01-001': failed.toJson()});
      final restored = await store.loadSpacedRepetitionSchedules();

      expect(restored.valueOrNull?['K01-001']?['intervalDays'], 1);
    },
  );

  test('rejects quality outside the SM-2 range', () {
    expect(
      () => service.review(previous: null, quality: 6, reviewedAt: reviewedAt),
      throwsArgumentError,
    );
  });
}
