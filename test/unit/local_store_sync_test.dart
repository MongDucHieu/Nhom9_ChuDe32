import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const store = LocalStore();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('outbox deduplicates requests and removes synced attempts', () async {
    const attempt = {
      'request_id': 'attempt-1',
      'attempt_mode': 'practice',
      'student_id': 'student-1',
    };

    expect((await store.enqueueAttempt(attempt)).isOk, isTrue);
    expect(
      (await store.enqueueAttempt({...attempt, 'attempt_mode': 'mock'})).isOk,
      isTrue,
    );

    final pending = await store.loadPendingAttempts();
    expect(pending.valueOrNull, hasLength(1));
    expect(pending.valueOrNull!.single['attempt_mode'], 'mock');

    expect(
      (await store.removePendingAttempt(
        'attempt-1',
        studentId: 'student-1',
      )).isOk,
      isTrue,
    );
    expect((await store.loadPendingAttempts()).valueOrNull, isEmpty);
  });

  test('question page cache keeps the most recent ten pages', () async {
    for (var index = 0; index < 11; index++) {
      expect(
        (await store.saveQuestionPage('page-$index', {'items': []})).isOk,
        isTrue,
      );
    }

    expect((await store.loadQuestionPage('page-0')).valueOrNull, isNull);
    expect((await store.loadQuestionPage('page-10')).valueOrNull, {
      'items': [],
    });
  });

  test(
    'outbox reports invalid persisted format instead of dropping entries',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(LocalStoreKeys.pendingAttemptOutbox, '{}');

      final result = await store.loadPendingAttempts();

      expect(result, isA<Err<List<Map<String, dynamic>>>>());
    },
  );
}
