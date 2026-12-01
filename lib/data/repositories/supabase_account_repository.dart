import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/user_profile.dart';
import 'package:bilingual_quiz_app/data/repositories/account_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAccountRepository implements AccountRepository {
  const SupabaseAccountRepository(this.client);

  final SupabaseClient client;

  @override
  String? get currentUserId => client.auth.currentUser?.id;

  @override
  Stream<void> get authChanges => client.auth.onAuthStateChange.map((_) {});

  @override
  Future<Result<UserProfile>> signIn(String email, String password) async {
    try {
      await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return await getProfile();
    } on AuthException catch (error) {
      return Result.err(_authError(error));
    } on Exception catch (error) {
      return Result.err(
        AppError(
          'Không thể kết nối để đăng nhập: $error',
          code: AppErrorCode.network,
        ),
      );
    }
  }

  @override
  Future<Result<void>> signUp({
    required String email,
    required String password,
    required String displayName,
    required UserRole role,
  }) async {
    try {
      await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'display_name': displayName.trim(), 'role': role.name},
      );
      return Result.ok(null);
    } on AuthException catch (error) {
      return Result.err(_authError(error));
    } on Exception catch (error) {
      return Result.err(
        AppError(
          'Không thể kết nối để tạo tài khoản: $error',
          code: AppErrorCode.network,
        ),
      );
    }
  }

  @override
  Future<Result<UserProfile>> getProfile() async {
    final id = currentUserId;
    if (id == null) {
      return Result.err(
        const AppError(
          'Bạn cần đăng nhập để tiếp tục.',
          code: AppErrorCode.network,
        ),
      );
    }
    try {
      final row = await client
          .from('profiles')
          .select('id, role, display_name')
          .eq('id', id)
          .maybeSingle();
      if (row == null) {
        return Result.err(
          const AppError(
            'Hồ sơ chưa được tạo. Hãy kiểm tra trigger migration trên Supabase.',
            code: AppErrorCode.storage,
          ),
        );
      }
      return Result.ok(UserProfile.fromJson(row));
    } on PostgrestException catch (error) {
      return Result.err(
        AppError(
          'Không tải được hồ sơ: ${error.message}',
          code: AppErrorCode.network,
        ),
      );
    } on FormatException catch (error) {
      return Result.err(AppError(error.message, code: AppErrorCode.dataParse));
    } on Exception catch (error) {
      return Result.err(
        AppError(
          'Không thể kết nối để tải hồ sơ: $error',
          code: AppErrorCode.network,
        ),
      );
    }
  }

  @override
  Future<void> signOut() => client.auth.signOut();

  AppError _authError(AuthException error) {
    final message = error.message.toLowerCase();
    final friendly =
        message.contains('already registered') ||
            message.contains('already exists')
        ? 'Email này đã được đăng ký.'
        : message.contains('invalid login') ||
              message.contains('invalid credentials')
        ? 'Email hoặc mật khẩu không đúng.'
        : message.contains('network')
        ? 'Không thể kết nối. Hãy kiểm tra mạng và thử lại.'
        : 'Xác thực thất bại: ${error.message}';
    return AppError(friendly, code: AppErrorCode.network);
  }
}
