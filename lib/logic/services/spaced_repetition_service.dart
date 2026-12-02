class SpacedRepetitionSchedule {
  const SpacedRepetitionSchedule({
    required this.repetitions,
    required this.intervalDays,
    required this.easeFactor,
    required this.nextReviewAtIso,
  });

  final int repetitions;
  final int intervalDays;
  final double easeFactor;
  final String nextReviewAtIso;

  DateTime get nextReviewAt => DateTime.parse(nextReviewAtIso);

  factory SpacedRepetitionSchedule.fromJson(Map<String, dynamic> json) =>
      SpacedRepetitionSchedule(
        repetitions: (json['repetitions'] as num?)?.toInt() ?? 0,
        intervalDays: (json['intervalDays'] as num?)?.toInt() ?? 0,
        easeFactor: (json['easeFactor'] as num?)?.toDouble() ?? 2.5,
        nextReviewAtIso: json['nextReviewAtIso']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
    'repetitions': repetitions,
    'intervalDays': intervalDays,
    'easeFactor': easeFactor,
    'nextReviewAtIso': nextReviewAtIso,
  };
}

class SpacedRepetitionService {
  const SpacedRepetitionService();

  SpacedRepetitionSchedule review({
    required SpacedRepetitionSchedule? previous,
    required int quality,
    DateTime? reviewedAt,
  }) {
    if (quality < 0 || quality > 5) {
      throw ArgumentError.value(quality, 'quality', 'Must be between 0 and 5');
    }

    final oldRepetitions = previous?.repetitions ?? 0;
    final oldInterval = previous?.intervalDays ?? 0;
    final oldEase = previous?.easeFactor ?? 2.5;
    final repetitions = quality < 3 ? 0 : oldRepetitions + 1;
    final interval = quality < 3
        ? 1
        : repetitions == 1
        ? 1
        : repetitions == 2
        ? 6
        : (oldInterval * oldEase).round().clamp(1, 3650);
    final ease =
        (oldEase + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02)))
            .clamp(1.3, 3.0)
            .toDouble();
    final nextReview = (reviewedAt ?? DateTime.now()).add(
      Duration(days: interval),
    );

    return SpacedRepetitionSchedule(
      repetitions: repetitions,
      intervalDays: interval,
      easeFactor: ease,
      nextReviewAtIso: nextReview.toIso8601String(),
    );
  }
}
