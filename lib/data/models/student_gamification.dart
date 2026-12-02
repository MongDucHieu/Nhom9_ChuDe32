class StudentLeaderboardEntry {
  const StudentLeaderboardEntry({
    required this.studentId,
    required this.displayName,
    required this.points,
    required this.currentStreak,
  });

  final String studentId;
  final String displayName;
  final int points;
  final int currentStreak;
}

class StudentClassLeaderboard {
  const StudentClassLeaderboard({
    required this.classId,
    required this.className,
    required this.students,
  });

  final String classId;
  final String className;
  final List<StudentLeaderboardEntry> students;
}

class StudentGamification {
  const StudentGamification({
    required this.currentStreak,
    required this.bestStreak,
    required this.points,
    required this.badges,
    required this.leaderboards,
  });

  final int currentStreak;
  final int bestStreak;
  final int points;
  final List<String> badges;
  final List<StudentClassLeaderboard> leaderboards;

  factory StudentGamification.fromJson(
    Map<String, dynamic> stats,
    List<dynamic> leaderboardJson,
  ) {
    final badges = stats['badges'];
    return StudentGamification(
      currentStreak: (stats['current_streak'] as num?)?.toInt() ?? 0,
      bestStreak: (stats['best_streak'] as num?)?.toInt() ?? 0,
      points: (stats['points'] as num?)?.toInt() ?? 0,
      badges: badges is List
          ? badges
                .whereType<Map>()
                .map((badge) => badge['section']?.toString() ?? '')
                .where((title) => title.isNotEmpty)
                .toList()
          : const [],
      leaderboards: leaderboardJson.whereType<Map>().map((row) {
        final students = row['students'];
        return StudentClassLeaderboard(
          classId: row['class_id']?.toString() ?? '',
          className: row['class_name']?.toString() ?? 'Lớp học',
          students: students is List
              ? students.whereType<Map>().map((student) {
                  return StudentLeaderboardEntry(
                    studentId: student['student_id']?.toString() ?? '',
                    displayName:
                        student['display_name']?.toString() ?? 'Học sinh',
                    points: (student['points'] as num?)?.toInt() ?? 0,
                    currentStreak:
                        (student['current_streak'] as num?)?.toInt() ?? 0,
                  );
                }).toList()
              : const [],
        );
      }).toList(),
    );
  }
}
