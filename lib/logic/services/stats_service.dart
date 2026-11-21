/// Dịch vụ tính toán thống kê từ lịch sử làm bài.
library;

import '../../core/app_error.dart';
import '../../core/result.dart';
import '../../data/models/quiz_result.dart';
import '../repositories/history_repository.dart';

/// Thống kê tổng hợp của người dùng.
class QuizStats {
  /// Tạo đối tượng thống kê.
  const QuizStats({
    required this.totalAnswered,
    required this.totalCorrect,
    required this.sessionCount,
    required this.bestStreak,
    required this.averageAccuracy,
    this.levelProgress = const <String, double>{},
  });

  /// Tổng số câu đã trả lời.
  final int totalAnswered;

  /// Tổng số câu trả lời đúng.
  final int totalCorrect;

  /// Số phiên làm bài.
  final int sessionCount;

  /// Chuỗi câu đúng liên tiếp tốt nhất.
  final int bestStreak;

  /// Độ chính xác trung bình (0..1).
  final double averageAccuracy;

  /// Tiến độ theo từng cấp độ: tên cấp độ -> tỉ lệ đúng (0..1).
  ///
  /// TODO(tv2): bổ sung cấp độ của từng câu vào [QuizResult] để tính được
  /// tiến độ theo cấp độ một cách chính xác.
  final Map<String, double> levelProgress;

  /// Tổng số câu sai.
  int get totalWrong => totalAnswered - totalCorrect;

  /// Độ chính xác tổng thể (0..1).
  double get overallAccuracy => totalAnswered == 0 ? 0 : totalCorrect / totalAnswered;
}

/// Dịch vụ thống kê.
class StatsService {
  /// Tạo service với [historyRepository].
  StatsService({required this.historyRepository});

  /// Khoá truy cập lịch sử.
  final HistoryRepository historyRepository;

  /// Lỗi mặc định khi không đọc được lịch sử.
  static const AppError _historyUnavailable = AppError.storage(
    message: 'Unable to load history',
    code: 'history_unavailable',
  );

  /// Tính thống kê từ lịch sử đã lưu.
  Future<Result<QuizStats>> computeStats() async {
    final Result<List<QuizResult>> history = await historyRepository.getHistory();
    final List<QuizResult>? results = history.valueOrNull;
    if (results == null) {
      return Failure<QuizStats>(history.errorOrNull ?? _historyUnavailable);
    }

    int totalAnswered = 0;
    int totalCorrect = 0;
    int bestStreak = 0;

    for (final QuizResult result in results) {
      totalAnswered += result.totalQuestions;
      totalCorrect += result.correctCount;
      final int streak = _bestStreakOf(result);
      if (streak > bestStreak) bestStreak = streak;
    }

    final double averageAccuracy = totalAnswered == 0 ? 0 : totalCorrect / totalAnswered;

    return Success<QuizStats>(
      QuizStats(
        totalAnswered: totalAnswered,
        totalCorrect: totalCorrect,
        sessionCount: results.length,
        bestStreak: bestStreak,
        averageAccuracy: averageAccuracy,
      ),
    );
  }

  /// Tính chuỗi câu đúng liên tiếp tốt nhất trong một phiên.
  ///
  /// Dựa trên thứ tự các câu đã trả lời (thứ tự chèn của [QuizResult.answers])
  /// kết hợp với danh sách câu sai.
  int _bestStreakOf(QuizResult result) {
    int streak = 0;
    int best = 0;
    for (final String questionId in result.answers.keys) {
      if (result.wrongQuestionIds.contains(questionId)) {
        streak = 0;
      } else {
        streak++;
        if (streak > best) best = streak;
      }
    }
    // Những câu chưa trả lời không tính vào chuỗi đúng.
    return best;
  }
}
