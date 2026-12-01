/// Provider quản lý việc đọc lịch sử và chuẩn bị dữ liệu thống kê cho UI.
library;

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/logic/repositories/history_repository.dart';
import 'package:bilingual_quiz_app/logic/services/stats_service.dart';
import 'package:flutter/foundation.dart';

/// Điều phối các trạng thái Loading / Error / Empty / Data của StatsScreen.
class StatsProvider extends ChangeNotifier {
  StatsProvider({required this.historyRepository, StatsService? statsService})
    : _statsService = statsService ?? const StatsService();

  final HistoryRepository historyRepository;
  final StatsService _statsService;

  bool _isLoading = false;
  String? _errorMessage;
  DetailedStats? _stats;

  bool get isLoading => _isLoading;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  DetailedStats? get stats => _stats;
  bool get isEmpty =>
      !_isLoading && !hasError && (_stats?.summary.attempts ?? 0) == 0;

  /// Tải lịch sử từ repository, sau đó tính thống kê trên một luồng dữ liệu duy nhất.
  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final response = await historyRepository.getHistory();
    response.when(
      ok: (history) {
        _stats = _statsService.buildDetailed(history);
        _isLoading = false;
        notifyListeners();
      },
      err: (error) {
        _stats = null;
        _errorMessage = error.message;
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Xóa lịch sử không hợp lệ theo yêu cầu người dùng và đưa UI về Empty.
  Future<void> clearCorruptedHistory() async {
    _isLoading = true;
    notifyListeners();

    final response = await historyRepository.clear();
    response.when(
      ok: (_) {
        _stats = _statsService.buildDetailed(const []);
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
      },
      err: (error) {
        _errorMessage = error.message;
        _isLoading = false;
        notifyListeners();
      },
    );
  }
}
