import 'dart:async';

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/user_profile.dart';
import 'package:bilingual_quiz_app/data/repositories/account_repository.dart';
import 'package:bilingual_quiz_app/data/repositories/learning_repository.dart';
import 'package:bilingual_quiz_app/ui/screens/auth_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/student_dashboard_screen.dart';
import 'package:bilingual_quiz_app/ui/screens/teacher_dashboard_screen.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.repository,
    required this.learningRepository,
  });

  final AccountRepository repository;
  final LearningRepository learningRepository;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  StreamSubscription<void>? _subscription;
  Future<Result<UserProfile>>? _profileFuture;

  @override
  void initState() {
    super.initState();
    _subscription = widget.repository.authChanges.listen((_) {
      if (!mounted) return;
      setState(_loadProfile);
    });
    _loadProfile();
  }

  void _loadProfile() {
    _profileFuture = widget.repository.currentUserId == null
        ? null
        : widget.repository.getProfile();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.repository.currentUserId == null) {
      return AuthScreen(repository: widget.repository);
    }
    final future = _profileFuture;
    if (future == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return FutureBuilder<Result<UserProfile>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final response = snapshot.data;
        if (response == null) {
          return const Scaffold(
            body: Center(child: Text('Không tải được hồ sơ tài khoản.')),
          );
        }
        return response.when(
          ok: (profile) => profile.role == UserRole.teacher
              ? TeacherDashboardScreen(
                  profile: profile,
                  repository: widget.repository,
                  learningRepository: widget.learningRepository,
                )
              : StudentDashboardScreen(
                  profile: profile,
                  repository: widget.repository,
                  learningRepository: widget.learningRepository,
                ),
          err: (error) => Scaffold(
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppStyles.maxContentWidth),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(error.message, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () async {
                          await widget.repository.signOut();
                          if (mounted) setState(_loadProfile);
                        },
                        child: const Text('Đăng xuất'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
