/// Sự kiện ứng dụng/rộng cửa sổ làm bài được hệ điều hành báo cho app.
class ExamExitEvent {
  const ExamExitEvent({required this.type, required this.occurredAtIso});

  final String type;
  final String occurredAtIso;

  factory ExamExitEvent.fromJson(Map<String, dynamic> json) => ExamExitEvent(
    type: json['type']?.toString() ?? 'unknown',
    occurredAtIso: json['occurredAtIso']?.toString() ?? '',
  );

  Map<String, dynamic> toJson() => {
    'type': type,
    'occurredAtIso': occurredAtIso,
  };
}
