/// Unit test cho tang luu tru cuc bo: LocalStore + repository impl.
///
/// Trong do test quan trong nhat la kiem tra **du lieu con nguyen sau khi
/// tat app mo lai** (mo phong bang cach tao moi repository/store tren cung
/// mot SharedPreferencesAsyncPlatform).
library;

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/data/repositories/history_repository_impl.dart';
import 'package:bilingual_quiz_app/data/repositories/settings_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_setup.dart';

void main() {
  setUp(setupSharedPreferencesMock);

  group('LocalStore', () {
    test('dung dung khoa luu tru theo yeu cau', () {
      expect(LocalStore.historyKey, 'history_list');
      expect(LocalStore.wrongQuestionCodesKey, 'wrong_question_codes');
      expect(LocalStore.settingsKey, 'settings');
    });

    test('ghi va doc lai lich su, cau sai va cau hinh', () async {
      final LocalStore store = LocalStore();

      await store.writeHistory(<Map<String, dynamic>>[
        <String, dynamic>{'id': 's1', 'totalQuestions': 3, 'correctCount': 2},
      ]);
      await store.writeWrongQuestionCodes(<String>['K01-001', 'K01-002']);
      await store.writeSettings(<String, dynamic>{
        'languageCode': 'en',
        'examQuestionCount': 30,
        'examDurationMinutes': 45,
      });

      final List<Map<String, dynamic>> history = await store.readHistory();
      expect(history.length, 1);
      expect(history.first['id'], 's1');

      final List<String> wrong = await store.readWrongQuestionCodes();
      expect(wrong, <String>['K01-001', 'K01-002']);

      final Map<String, dynamic>? settings = await store.readSettings();
      expect(settings!['languageCode'], 'en');
      expect(settings['examQuestionCount'], 30);
      expect(settings['examDurationMinutes'], 45);
    });

    test('JSON hong thi tra ve rong thay vi nem loi', () async {
      final LocalStore store = LocalStore();
      await store.setString(LocalStore.historyKey, '{khong hop le');

      final List<Map<String, dynamic>> history = await store.readHistory();
      expect(history, isEmpty);
    });

    test('xoa duoc tung loai du lieu', () async {
      final LocalStore store = LocalStore();
      await store.writeHistory(<Map<String, dynamic>>[
        <String, dynamic>{'id': 's1'},
      ]);
      await store.writeWrongQuestionCodes(<String>['K01-001']);
      await store.writeSettings(<String, dynamic>{'languageCode': 'en'});

      await store.clearHistory();
      await store.clearWrongQuestionCodes();
      await store.clearSettings();

      expect(await store.readHistory(), isEmpty);
      expect(await store.readWrongQuestionCodes(), isEmpty);
      expect(await store.readSettings(), isNull);
    });
  });

  group('HistoryRepositoryImpl', () {
    test('luu lich su va gop cau sai', () async {
      final LocalStore store = LocalStore();
      final HistoryRepositoryImpl repository =
          HistoryRepositoryImpl(store: store);

      final Result<void> saved = await repository.addResult(
        QuizResult(
          id: 'session-1',
          timestamp: DateTime(2026, 5, 1, 10),
          totalQuestions: 3,
          correctCount: 1,
          mode: 'practice',
          wrongQuestionIds: const <String>['K01-002', 'K01-003'],
          answers: const <String, String>{'K01-001': 'A'},
        ),
      );
      expect(saved.isSuccess, isTrue);

      final Result<List<QuizResult>> history = await repository.getHistory();
      expect(history.isSuccess, isTrue);
      expect(history.valueOrNull!.length, 1);
      expect(history.valueOrNull!.first.id, 'session-1');

      final Result<List<String>> wrong = await repository.getWrongQuestionIds();
      expect(wrong.valueOrNull, containsAll(<String>['K01-002', 'K01-003']));
    });

    test('du lieu con nguyen sau khi tat app mo lai', () async {
      // Lần 1: ghi dữ liệu.
      final LocalStore store1 = LocalStore();
      final HistoryRepositoryImpl repo1 = HistoryRepositoryImpl(store: store1);
      await repo1.addResult(
        QuizResult(
          id: 'session-persist',
          timestamp: DateTime(2026, 5, 1, 10),
          totalQuestions: 5,
          correctCount: 4,
          mode: 'exam',
          wrongQuestionIds: const <String>['K02-005'],
        ),
      );

      // Lần 2: "mở lại app" -> tạo mới store + repository trên cùng nền lưu trữ.
      final LocalStore store2 = LocalStore();
      final HistoryRepositoryImpl repo2 = HistoryRepositoryImpl(store: store2);

      final Result<List<QuizResult>> history = await repo2.getHistory();
      expect(history.isSuccess, isTrue);
      expect(history.valueOrNull!.length, 1);
      expect(history.valueOrNull!.first.id, 'session-persist');
      expect(history.valueOrNull!.first.correctCount, 4);

      final Result<List<String>> wrong = await repo2.getWrongQuestionIds();
      expect(wrong.valueOrNull, contains('K02-005'));
    });

    test('xoa lich su va danh sach cau sai', () async {
      final LocalStore store = LocalStore();
      final HistoryRepositoryImpl repository =
          HistoryRepositoryImpl(store: store);

      await repository.addResult(
        QuizResult(
          id: 's1',
          timestamp: DateTime(2026, 5, 1),
          totalQuestions: 2,
          correctCount: 0,
          mode: 'practice',
          wrongQuestionIds: const <String>['K01-001'],
        ),
      );

      expect((await repository.clearHistory()).isSuccess, isTrue);
      expect((await repository.getHistory()).valueOrNull, isEmpty);

      expect((await repository.clearWrongQuestions()).isSuccess, isTrue);
      expect((await repository.getWrongQuestionIds()).valueOrNull, isEmpty);
    });

    test('xoa duoc mot cau sai rieng le', () async {
      final LocalStore store = LocalStore();
      final HistoryRepositoryImpl repository =
          HistoryRepositoryImpl(store: store);

      await repository.addResult(
        QuizResult(
          id: 's1',
          timestamp: DateTime(2026, 5, 1),
          totalQuestions: 2,
          correctCount: 0,
          mode: 'practice',
          wrongQuestionIds: const <String>['K01-001', 'K01-002'],
        ),
      );

      await repository.removeWrongQuestion('K01-001');
      final Result<List<String>> wrong = await repository.getWrongQuestionIds();
      expect(wrong.valueOrNull, <String>['K01-002']);
    });
  });

  group('SettingsRepositoryImpl', () {
    test('luu va doc lai ngon ngu, so cau, so phut', () async {
      final LocalStore store = LocalStore();
      final SettingsRepositoryImpl repository =
          SettingsRepositoryImpl(store: store);

      expect((await repository.setLanguage('en')).isSuccess, isTrue);
      expect((await repository.setExamQuestionCount(30)).isSuccess, isTrue);
      expect((await repository.setExamDurationMinutes(45)).isSuccess, isTrue);

      final Result<AppSettings> settings = await repository.getSettings();
      expect(settings.isSuccess, isTrue);
      expect(settings.valueOrNull!.languageCode, 'en');
      expect(settings.valueOrNull!.examQuestionCount, 30);
      expect(settings.valueOrNull!.examDurationMinutes, 45);
    });

    test('cai dat con nguyen sau khi tat app mo lai', () async {
      final LocalStore store1 = LocalStore();
      final SettingsRepositoryImpl repo1 = SettingsRepositoryImpl(store: store1);
      await repo1.setLanguage('bilingual');
      await repo1.setExamQuestionCount(50);
      await repo1.setExamDurationMinutes(60);

      // "Mở lại app".
      final LocalStore store2 = LocalStore();
      final SettingsRepositoryImpl repo2 = SettingsRepositoryImpl(store: store2);

      final Result<AppSettings> settings = await repo2.getSettings();
      expect(settings.valueOrNull!.languageCode, 'bilingual');
      expect(settings.valueOrNull!.examQuestionCount, 50);
      expect(settings.valueOrNull!.examDurationMinutes, 60);
    });

    test('chu chua luu thi tra ve cau dat mac dinh', () async {
      final LocalStore store = LocalStore();
      final SettingsRepositoryImpl repository =
          SettingsRepositoryImpl(store: store);

      final Result<AppSettings> settings = await repository.getSettings();
      expect(settings.isSuccess, isTrue);
      expect(settings.valueOrNull!.languageCode, 'vi');
      expect(settings.valueOrNull!.examQuestionCount, 20);
      expect(settings.valueOrNull!.examDurationMinutes, 30);
    });

    test('tu choi so cau va so phut ngoai khoang hop le', () async {
      final LocalStore store = LocalStore();
      final SettingsRepositoryImpl repository =
          SettingsRepositoryImpl(store: store);

      final Result<void> badCount = await repository.setExamQuestionCount(0);
      expect(badCount.isFailure, isTrue);
      expect(badCount.errorOrNull!.message, contains('1 đến 300'));

      final Result<void> badDuration = await repository.setExamDurationMinutes(999);
      expect(badDuration.isFailure, isTrue);
      expect(badDuration.errorOrNull!.message, contains('1 đến 180'));
    });

    test('dat lai cau dat xoa sach du lieu luu tru', () async {
      final LocalStore store = LocalStore();
      final SettingsRepositoryImpl repository =
          SettingsRepositoryImpl(store: store);

      await repository.setLanguage('en');
      await repository.setExamQuestionCount(50);

      expect((await repository.resetSettings()).isSuccess, isTrue);

      final Result<AppSettings> settings = await repository.getSettings();
      expect(settings.valueOrNull!.languageCode, 'vi');
      expect(settings.valueOrNull!.examQuestionCount, 20);
    });
  });
}
