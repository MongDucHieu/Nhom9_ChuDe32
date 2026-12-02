import 'package:bilingual_quiz_app/data/models/exit_event.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';

class LearningClass {
  const LearningClass({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.memberCount,
  });

  final String id;
  final String name;
  final String createdAt;
  final int memberCount;
}

class ClassStudent {
  const ClassStudent({required this.id, required this.displayName});

  final String id;
  final String displayName;
}

class RoomSummary {
  const RoomSummary({
    required this.id,
    required this.examId,
    required this.title,
    required this.pin,
    required this.startsAt,
    required this.endsAt,
    required this.closed,
    this.participantCount = 0,
    this.participants = const [],
  });

  final String id;
  final String examId;
  final String title;
  final String pin;
  final String startsAt;
  final String endsAt;
  final bool closed;
  final int participantCount;
  final List<ClassStudent> participants;
}

class AttemptSummary {
  const AttemptSummary({
    required this.id,
    required this.mode,
    required this.score,
    required this.total,
    required this.correct,
    required this.durationSeconds,
    required this.submittedAt,
    required this.title,
    this.studentName,
  });

  final String id;
  final String mode;
  final double score;
  final int total;
  final int correct;
  final int durationSeconds;
  final String submittedAt;
  final String title;
  final String? studentName;
}

class AttemptDetail {
  const AttemptDetail({required this.summary, required this.exitEvents});

  final AttemptSummary summary;
  final List<ExamExitEvent> exitEvents;
}

class SectionProgress {
  const SectionProgress({
    required this.title,
    required this.correct,
    required this.total,
  });

  final String title;
  final int correct;
  final int total;

  double get accuracy => total == 0 ? 0 : correct / total;
}

class JoinedRoom {
  const JoinedRoom({
    required this.roomId,
    required this.examId,
    required this.title,
    required this.questionCount,
    required this.durationMinutes,
    required this.questionIds,
    this.questions = const [],
  });

  final String roomId;
  final String examId;
  final String title;
  final int questionCount;
  final int durationMinutes;
  final List<String> questionIds;
  final List<Question> questions;
}
