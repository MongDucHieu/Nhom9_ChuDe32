enum ExamRoomStatus { scheduled, active, closed, expired }

class ExamRoom {
  const ExamRoom({
    required this.id,
    required this.title,
    required this.pin,
    required this.teacherId,
    required this.startAtIso,
    required this.endAtIso,
    required this.questionCount,
    required this.durationMinutes,
    this.closed = false,
    this.allowImageTutor = false,
    this.participantIds = const [],
  });

  final String id;
  final String title;
  final String pin;
  final String teacherId;
  final String startAtIso;
  final String endAtIso;
  final int questionCount;
  final int durationMinutes;
  final bool closed;
  final bool allowImageTutor;
  final List<String> participantIds;

  ExamRoomStatus statusAt(DateTime now) {
    final start = DateTime.tryParse(startAtIso);
    final end = DateTime.tryParse(endAtIso);
    if (closed) return ExamRoomStatus.closed;
    if (end != null && now.isAfter(end)) return ExamRoomStatus.expired;
    if (start != null && now.isBefore(start)) return ExamRoomStatus.scheduled;
    return ExamRoomStatus.active;
  }

  ExamRoom copyWith({bool? closed, List<String>? participantIds}) => ExamRoom(
    id: id,
    title: title,
    pin: pin,
    teacherId: teacherId,
    startAtIso: startAtIso,
    endAtIso: endAtIso,
    questionCount: questionCount,
    durationMinutes: durationMinutes,
    closed: closed ?? this.closed,
    allowImageTutor: allowImageTutor,
    participantIds: participantIds ?? this.participantIds,
  );

  factory ExamRoom.fromJson(Map<String, dynamic> json) => ExamRoom(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    pin: json['pin']?.toString() ?? '',
    teacherId: json['teacherId']?.toString() ?? '',
    startAtIso: json['startAtIso']?.toString() ?? '',
    endAtIso: json['endAtIso']?.toString() ?? '',
    questionCount: int.tryParse(json['questionCount']?.toString() ?? '') ?? 20,
    durationMinutes:
        int.tryParse(json['durationMinutes']?.toString() ?? '') ?? 15,
    closed: json['closed'] == true,
    allowImageTutor: json['allowImageTutor'] == true,
    participantIds: json['participantIds'] is List
        ? (json['participantIds'] as List).map((e) => e.toString()).toList()
        : const [],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'pin': pin,
    'teacherId': teacherId,
    'startAtIso': startAtIso,
    'endAtIso': endAtIso,
    'questionCount': questionCount,
    'durationMinutes': durationMinutes,
    'closed': closed,
    'allowImageTutor': allowImageTutor,
    'participantIds': participantIds,
  };
}
