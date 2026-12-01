/// Provider quản lý cấu hình Thi thử và dữ liệu người dùng trên màn Cài đặt.
library;

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/logic/repositories/history_repository.dart';
import 'package:bilingual_quiz_app/logic/repositories/wrong_repository.dart';
import 'package:flutter/foundation.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({
    required this.store,
    required this.historyRepository,
    required this.wrongRepository,
  });

  final LocalStore store;
  final HistoryRepository historyRepository;
  final WrongRepository wrongRepository;

  bool _isLoading = false;
  String? _errorMessage;
  int _examQuestionCount = 20;
  int _examMinutes = 15;
  int _historyCount = 0;
  int _wrongQuestionCount = 0;

  bool get isLoading => _isLoading;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  int get examQuestionCount => _examQuestionCount;
  int get examMinutes => _examMinutes;
  int get historyCount => _historyCount;
  int get wrongQuestionCount => _wrongQuestionCount;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final settings = await store.loadSettings();
    final history = await historyRepository.getHistory();
    final wrong = await wrongRepository.getWrongQuestionNumbers();
    if (settings is Err<Map<String, dynamic>>) {
      _setError(settings.error.message);
      return;
    }
    if (history case Err<List<dynamic>>(error: final error)) {
      _setError(error.message);
      return;
    }
    if (wrong case Err<List<dynamic>>(error: final error)) {
      _setError(error.message);
      return;
    }

    final map = (settings as Ok<Map<String, dynamic>>).value;
    _examQuestionCount = _validQuestionCount(map['examQuestionCount']);
    _examMinutes = _validMinutes(map['examMinutes']);
    _historyCount = (history as Ok).value.length;
    _wrongQuestionCount = (wrong as Ok).value.length;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setExamQuestionCount(int value) async {
    _examQuestionCount = _validQuestionCount(value);
    await _saveExamDefaults();
  }

  Future<void> setExamMinutes(int value) async {
    _examMinutes = _validMinutes(value);
    await _saveExamDefaults();
  }

  Future<void> clearHistory() async {
    await _runMutation(
      historyRepository.clear,
      onSuccess: () => _historyCount = 0,
    );
  }

  Future<void> clearWrongQuestions() async {
    await _runMutation(
      wrongRepository.clear,
      onSuccess: () => _wrongQuestionCount = 0,
    );
  }

  Future<void> resetAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    final history = await historyRepository.clear();
    final wrong = await wrongRepository.clear();
    final settings = await store.clearSettings();
    if (history is Err) return _setError(history.error.message);
    if (wrong is Err) return _setError(wrong.error.message);
    if (settings is Err) return _setError(settings.error.message);
    _historyCount = 0;
    _wrongQuestionCount = 0;
    _examQuestionCount = 20;
    _examMinutes = 15;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveExamDefaults() async {
    final current = await store.loadSettings();
    if (current is Err<Map<String, dynamic>>) {
      return _setError(current.error.message);
    }
    final next =
        Map<String, dynamic>.of((current as Ok<Map<String, dynamic>>).value)
          ..['examQuestionCount'] = _examQuestionCount
          ..['examMinutes'] = _examMinutes;
    final saved = await store.saveSettings(next);
    if (saved is Err) return _setError(saved.error.message);
    notifyListeners();
  }

  Future<void> _runMutation(
    Future<Result<void>> Function() action, {
    required VoidCallback onSuccess,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    final result = await action();
    if (result is Err) return _setError(result.error.message);
    onSuccess();
    _isLoading = false;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _isLoading = false;
    notifyListeners();
  }

  int _validQuestionCount(dynamic value) {
    final parsed = value is int ? value : int.tryParse(value?.toString() ?? '');
    return const [10, 20, 30, 50].contains(parsed) ? parsed! : 20;
  }

  int _validMinutes(dynamic value) {
    final parsed = value is int ? value : int.tryParse(value?.toString() ?? '');
    return const [10, 15, 30, 45].contains(parsed) ? parsed! : 15;
  }
}
