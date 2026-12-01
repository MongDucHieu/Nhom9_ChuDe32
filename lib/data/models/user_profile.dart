enum UserRole {
  teacher,
  student;

  static UserRole? parse(Object? value) => switch (value?.toString()) {
    'teacher' => UserRole.teacher,
    'student' => UserRole.student,
    _ => null,
  };
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.role,
    required this.displayName,
  });

  final String id;
  final UserRole role;
  final String displayName;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final role = UserRole.parse(json['role']);
    if (role == null) {
      throw const FormatException('Unsupported profile role.');
    }
    return UserProfile(
      id: json['id']?.toString() ?? '',
      role: role,
      displayName: json['display_name']?.toString() ?? '',
    );
  }
}
