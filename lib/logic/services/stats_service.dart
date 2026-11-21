/// Dich vu tinh toan thong ke tu lich su lam bai.
///
/// TV3 se hoan thien phan "tong quan" (bieu do theo ngay, xep hang khoi).
/// Phien ban nay cung cap:
///
/// - [QuizStats.computeStats] : tong quan (so cau da lam, do chinh xac, so phien,
///   chuoi dung tot nhat, tiendot heo cap do).
/// - [BlockStat] / [QuizStats.blockStats] : tiendot **theo 20 khoi**,
///   tinh tu cac phien da luu co kem thong tin cau hoi.
library;

import '../../core/app_error.dart';
import '../../core/result.dart';
import '../../data/models/question.dart';
import '../repositories/history_repository.dart';
import '../repositories/question_repository.dart';

/// Thong ke tiendot cua mot khoi (block).
class BlockStat {
  /// Tao thong ke khoi.
  const BlockStat({
    required this.block,
    required this.titleVi,
    required this.titleEn,
    required this.answered,
    required this.correct,
  });

  /// So thu tu khoi (1..20).
  final int block;

  /// Ten khoi tieng Viet.
  final String titleVi;

  /// Ten khoi tieng Anh.
  final String titleEn;

  /// So cau da tra loi trong khoi nay.
  final int answered;

  /// So cau tra loi dung trong khoi nay.
  final int correct;

  /// So cau tra loi sai trong khoi nay.
  int get wrong => answered - correct;

  /// Ty le dung trong khoi nay (0..1).
  double get accuracy => answered == 0 ? 0 : correct / answered;

  /// Ty le dung theo phan tram.
  double get accuracyPercent => accuracy * 100;

  /// Ten khoi theo [isVietnamese].
  String title(bool isVietnamese) => isVietnamese ? titleVi : titleEn;
}

/// Thong ke tong hop cua nguoi dung.
class QuizStats {
  /// Tao doi tuong thong ke.
  const QuizStats({
    required this.totalAnswered,
    required this.totalCorrect,
    required this.sessionCount,
    required this.bestStreak,
    required this.averageAccuracy,
    this.levelProgress = const <String, double>{},
    this.blockStats = const <int, BlockStat>{},
  });

  /// Tong so cau da tra loi.
  final int totalAnswered;

  /// Tong so cau tra loi dung.
  final int totalCorrect;

  /// So phien lam bai.
  final int sessionCount;

  /// Chuoi cau dung lien tiep tot nhat.
  final int bestStreak;

  /// Do chinh xac trung binh (0..1).
  final double averageAccuracy;

  /// Tien do theo tung cap do: ten cap do -> ty le dung (0..1).
  final Map<String, double> levelProgress;

  /// Tien do theo 20 khoi: so khoi -> thong ke.
  final Map<int, BlockStat> blockStats;

  /// Tong so cau sai.
  int get totalWrong => totalAnswered - totalCorrect;

  /// Do chinh xac tong the (0..1).
  double get overallAccuracy =>
      totalAnswered == 0 ? 0 : totalCorrect / totalAnswered;

  /// Danh sach thong ke 20 khoi, sap xep theo so khoi.
  List<BlockStat> get orderedBlockStats {
    final List<int> keys = blockStats.keys.toList()..sort();
    return keys.map((int key) => blockStats[key]!).toList(growable: false);
  }
}

/// Dich vu thong ke.
class StatsService {
  /// Tao service voi [historyRepository] va [questionRepository].
  StatsService({
    required this.historyRepository,
    this.questionRepository,
  });

  /// Khoa truy cap lich su.
  final HistoryRepository historyRepository;

  /// Khoa truy cap cau hoi (dung de tinh tien do theo khoi).
  final QuestionRepository? questionRepository;

  /// Loi mac dinh khi khong doc duoc lich su.
  static const AppError _historyUnavailable = AppError.storage(
    message: 'Không thể đọc lịch sử làm bài. Vui lòng thử lại sau.',
    code: 'history_unavailable',
  );

  /// So khoi trong bo de (20 khoi).
  static const int totalBlocks = 20;

  /// Tinh thong ke tu lich su da luu.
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

    final double averageAccuracy =
        totalAnswered == 0 ? 0 : totalCorrect / totalAnswered;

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

  /// Tinh ty le dung theo **20 khoi** cua bo de.
  ///
  /// Dung khi [historyRepository] va [questionRepository] deu duoc cung cap.
  /// Neu khong co [questionRepository], tra ve [Failure] voi thong diep
  /// than thien.
  Future<Result<Map<int, BlockStat>>> computeBlockStats() async {
    final QuestionRepository? repository = questionRepository;
    if (repository == null) {
      return const Failure<Map<int, BlockStat>>(
        AppError.data(
          message: 'Chưa thể tính tiến độ theo khối. Vui lòng thử lại sau.',
          code: 'block_stats_unavailable',
        ),
      );
    }

    final Result<List<QuizResult>> history = await historyRepository.getHistory();
    final List<QuizResult>? results = history.valueOrNull;
    if (results == null) {
      return Failure<Map<int, BlockStat>>(
        history.errorOrNull ?? _historyUnavailable,
      );
    }

    final Result<List<Question>> all = await repository.loadQuestions();
    final List<Question>? questions = all.valueOrNull;
    if (questions == null) {
      return Failure<Map<int, BlockStat>>(
        all.errorOrNull ??
            const AppError.data(
              message: 'Không thể tải câu hỏi. Vui lòng thử lại sau.',
              code: 'questions_unavailable',
            ),
      );
    }

    // Ban do ma cau -> cau hoi (de biet cau do thuoc khoi nao).
    final Map<String, Question> byCode = <String, Question>{
      for (final Question question in questions) question.id: question,
    };

    // Khoi -> (so da lam, so dung)
    final Map<int, int> answered = <int, int>{};
    final Map<int, int> correct = <int, int>{};

    for (final QuizResult result in results) {
      for (final MapEntry<String, String> entry in result.answers.entries) {
        final Question? question = byCode[entry.key];
        if (question == null) continue;
        final int block = question.block;
        answered[block] = (answered[block] ?? 0) + 1;
        if (entry.value == question.answer) {
          correct[block] = (correct[block] ?? 0) + 1;
        }
      }
    }

    // Ten khoi lay tu danh sach cau hoi (topic) neu co.
    final Map<int, String> titleVi = <int, String>{};
    final Map<int, String> titleEn = <int, String>{};
    for (final Question question in questions) {
      if (question.block <= 0) continue;
      titleVi.putIfAbsent(question.block, () => question.topicVi ?? '');
      titleEn.putIfAbsent(question.block, () => question.topicEn ?? '');
    }

    final Map<int, BlockStat> stats = <int, BlockStat>{};
    for (int block = 1; block <= totalBlocks; block++) {
      stats[block] = BlockStat(
        block: block,
        titleVi: titleVi[block] ?? '',
        titleEn: titleEn[block] ?? '',
        answered: answered[block] ?? 0,
        correct: correct[block] ?? 0,
      );
    }
    return Success<Map<int, BlockStat>>(stats);
  }

  /// Tinh thong ke tong hop kem tiendot theo 20 khoi.
  ///
  /// Phan "tong quan" se duoc TV3 hoan thien them.
  Future<Result<QuizStats>> computeStatsWithBlocks() async {
    final Result<QuizStats> base = await computeStats();
    final QuizStats? stats = base.valueOrNull;
    if (stats == null) {
      return Failure<QuizStats>(base.errorOrNull ?? _historyUnavailable);
    }

    final Result<Map<int, BlockStat>> blocks = await computeBlockStats();
    final Map<int, BlockStat>? blockStats = blocks.valueOrNull;
    if (blockStats == null) {
      return Success<QuizStats>(stats);
    }

    return Success<QuizStats>(
      QuizStats(
        totalAnswered: stats.totalAnswered,
        totalCorrect: stats.totalCorrect,
        sessionCount: stats.sessionCount,
        bestStreak: stats.bestStreak,
        averageAccuracy: stats.averageAccuracy,
        levelProgress: stats.levelProgress,
        blockStats: blockStats,
      ),
    );
  }

  /// Tinh chuoi cau dung lien tiep tot nhat trong mot phien.
  ///
  /// Dua tren thu tu cac cau da tra loi (thu tu chen cua [QuizResult.answers])
  /// ket hop voi danh sach cau sai.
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
    // Nhung cau chua tra loi khong tinh vao chuoi dung.
    return best;
  }
}
