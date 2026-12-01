import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/user_profile.dart';

abstract interface class AccountRepository {
  String? get currentUserId;
  Stream<void> get authChanges;
  Future<Result<UserProfile>> signIn(String email, String password);
  Future<Result<void>> signUp({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
  });
  Future<Result<UserProfile>> getProfile();
  Future<void> signOut();
}
