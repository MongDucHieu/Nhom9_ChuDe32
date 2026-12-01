/// Service tính thống kê từ lịch sử làm bài (tầng Logic, thuần Dart).
library;

import 'package:bilingual_quiz_app/data/models/quiz_result.dart';

/// Định nghĩa một khối kiến thức theo metadata `blocks` của JSON ngân hàng đề.
///
/// [questionStart] và [questionEnd] là `question_range` (bao gồm hai đầu mút)
/// để gom chính xác các câu đã làm trong lịch sử, kể cả đề trộn nhiều khối.
class StatsBlockDefinition {
  const StatsBlockDefinition({
    required this.block,
    required this.titleVi,
    required this.titleEn,
    required this.questionStart,
    required this.questionEnd,
  });

  final int block;
  final String titleVi;
  final String titleEn;
  final int questionStart;
  final int questionEnd;

  bool containsQuestion(int number) =>
      number >= questionStart && number <= questionEnd;
}

/// Kết quả chính xác tích lũy của một khối kiến thức.
class BlockStats {
  const BlockStats({
    required this.definition,
    required this.correct,
    required this.total,
  });

  final StatsBlockDefinition definition;
  final int correct;
  final int total;

  int get block => definition.block;
  String get titleVi => definition.titleVi;
  String get titleEn => definition.titleEn;
  double get accuracy => total == 0 ? 0 : correct / total;
  int get accuracyPercent => (accuracy * 100).round();
}

/// Toàn bộ dữ liệu phục vụ màn hình thống kê.
class DetailedStats {
  const DetailedStats({required this.summary, required this.blocks});

  final StatsSummary summary;
  final List<BlockStats> blocks;

  /// Khối đã có dữ liệu và có tỉ lệ đúng thấp nhất; null nếu chưa làm bài.
  BlockStats? get weakestBlock {
    final attempted = blocks.where((item) => item.total > 0);
    if (attempted.isEmpty) return null;
    return attempted.reduce(
      (lowest, item) => item.accuracy < lowest.accuracy ? item : lowest,
    );
  }
}

/// Bản tóm tắt hiển thị ở StatsScreen.
class StatsSummary {
  const StatsSummary({
    required this.attempts,
    required this.bestScore10,
    required this.avgScore10,
    required this.totalCorrect,
    required this.totalQuestions,
  });

  /// Số lượt đã làm.
  final int attempts;

  /// Điểm cao nhất thang 10.
  final double bestScore10;

  /// Điểm trung bình thang 10.
  final double avgScore10;
  final int totalCorrect;
  final int totalQuestions;

  /// Tỉ lệ đúng toàn thời gian (0..1).
  double get accuracy =>
      totalQuestions == 0 ? 0 : totalCorrect / totalQuestions;
}

/// Tính toán thống kê tổng quan và theo từng khối kiến thức.
class StatsService {
  const StatsService();

  /// Metadata 20 khối lấy từ trường `blocks[].block` và `question_range`
  /// của `assets/data/flutter_300_questions.json`.
  static const List<StatsBlockDefinition> blockDefinitions = [
    StatsBlockDefinition(
      block: 1,
      titleVi: 'Ngôn ngữ Dart',
      titleEn: 'The Dart language',
      questionStart: 1,
      questionEnd: 20,
    ),
    StatsBlockDefinition(
      block: 2,
      titleVi: 'Môi trường và công cụ',
      titleEn: 'Environment and tools',
      questionStart: 21,
      questionEnd: 42,
    ),
    StatsBlockDefinition(
      block: 3,
      titleVi: 'Cách Flutter hoạt động',
      titleEn: 'How Flutter works',
      questionStart: 43,
      questionEnd: 67,
    ),
    StatsBlockDefinition(
      block: 4,
      titleVi: 'Bố cục và cuộn',
      titleEn: 'Layout and scrolling',
      questionStart: 68,
      questionEnd: 82,
    ),
    StatsBlockDefinition(
      block: 5,
      titleVi: 'Thiết kế và giao diện chung',
      titleEn: 'Design and theming',
      questionStart: 83,
      questionEnd: 100,
    ),
    StatsBlockDefinition(
      block: 6,
      titleVi: 'Thích ứng và co giãn',
      titleEn: 'Adaptive and responsive design',
      questionStart: 101,
      questionEnd: 115,
    ),
    StatsBlockDefinition(
      block: 7,
      titleVi: 'Tương tác và biểu mẫu',
      titleEn: 'Interactivity and forms',
      questionStart: 116,
      questionEnd: 133,
    ),
    StatsBlockDefinition(
      block: 8,
      titleVi: 'Tài nguyên và đa phương tiện',
      titleEn: 'Assets and media',
      questionStart: 134,
      questionEnd: 142,
    ),
    StatsBlockDefinition(
      block: 9,
      titleVi: 'Điều hướng',
      titleEn: 'Navigation and routing',
      questionStart: 143,
      questionEnd: 162,
    ),
    StatsBlockDefinition(
      block: 10,
      titleVi: 'Hoạt ảnh',
      titleEn: 'Animations',
      questionStart: 163,
      questionEnd: 171,
    ),
    StatsBlockDefinition(
      block: 11,
      titleVi: 'Trợ năng và đa ngôn ngữ',
      titleEn: 'Accessibility and internationalization',
      questionStart: 172,
      questionEnd: 180,
    ),
    StatsBlockDefinition(
      block: 12,
      titleVi: 'Quản lý trạng thái',
      titleEn: 'State management',
      questionStart: 181,
      questionEnd: 200,
    ),
    StatsBlockDefinition(
      block: 13,
      titleVi: 'Dữ liệu và backend',
      titleEn: 'Data and backend',
      questionStart: 201,
      questionEnd: 223,
    ),
    StatsBlockDefinition(
      block: 14,
      titleVi: 'Kiến trúc ứng dụng',
      titleEn: 'App architecture',
      questionStart: 224,
      questionEnd: 235,
    ),
    StatsBlockDefinition(
      block: 15,
      titleVi: 'Gói và plugin',
      titleEn: 'Packages and plugins',
      questionStart: 236,
      questionEnd: 244,
    ),
    StatsBlockDefinition(
      block: 16,
      titleVi: 'Kiểm thử và gỡ lỗi',
      titleEn: 'Testing and debugging',
      questionStart: 245,
      questionEnd: 264,
    ),
    StatsBlockDefinition(
      block: 17,
      titleVi: 'Hiệu năng',
      titleEn: 'Performance',
      questionStart: 265,
      questionEnd: 272,
    ),
    StatsBlockDefinition(
      block: 18,
      titleVi: 'Tích hợp nền tảng và mã gốc',
      titleEn: 'Platform integration and native interop',
      questionStart: 273,
      questionEnd: 280,
    ),
    StatsBlockDefinition(
      block: 19,
      titleVi: 'Triển khai',
      titleEn: 'Deployment',
      questionStart: 281,
      questionEnd: 292,
    ),
    StatsBlockDefinition(
      block: 20,
      titleVi: 'AI trong Flutter',
      titleEn: 'AI in Flutter',
      questionStart: 293,
      questionEnd: 300,
    ),
  ];

  StatsSummary summarize(List<QuizResult> history) {
    if (history.isEmpty) {
      return const StatsSummary(
        attempts: 0,
        bestScore10: 0,
        avgScore10: 0,
        totalCorrect: 0,
        totalQuestions: 0,
      );
    }
    var best = 0.0;
    var sum = 0.0;
    var c = 0;
    var t = 0;
    for (final r in history) {
      final s = r.score10;
      if (s > best) best = s;
      sum += s;
      c += r.correct;
      t += r.total;
    }
    return StatsSummary(
      attempts: history.length,
      bestScore10: best,
      avgScore10: sum / history.length,
      totalCorrect: c,
      totalQuestions: t,
    );
  }

  /// Gom lịch sử theo đúng `question_range` của 20 khối trong JSON.
  DetailedStats buildDetailed(List<QuizResult> history) {
    final correctByBlock = <int, int>{};
    final totalByBlock = <int, int>{};

    for (final result in history) {
      final wrongNumbers = result.wrongNumbers.toSet();
      for (final number in result.questionNumbers.toSet()) {
        StatsBlockDefinition? definition;
        for (final candidate in blockDefinitions) {
          if (candidate.containsQuestion(number)) {
            definition = candidate;
            break;
          }
        }
        if (definition == null) continue;

        totalByBlock.update(
          definition.block,
          (value) => value + 1,
          ifAbsent: () => 1,
        );
        if (!wrongNumbers.contains(number)) {
          correctByBlock.update(
            definition.block,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
        }
      }
    }

    return DetailedStats(
      summary: summarize(history),
      blocks: blockDefinitions
          .map(
            (definition) => BlockStats(
              definition: definition,
              correct: correctByBlock[definition.block] ?? 0,
              total: totalByBlock[definition.block] ?? 0,
            ),
          )
          .toList(growable: false),
    );
  }
}
