import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/student_gamification.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseStudentGamificationRepository {
  const SupabaseStudentGamificationRepository(this._client);

  final SupabaseClient _client;

  Future<Result<StudentGamification>> load() async {
    try {
      final responses = await Future.wait([
        _client.rpc('get_my_gamification'),
        _client.rpc('get_my_class_leaderboards'),
      ]);
      if (responses[0] is! Map || responses[1] is! List) {
        return Result.err(
          const AppError(
            'Dữ liệu thành tích học tập không hợp lệ.',
            code: AppErrorCode.dataParse,
          ),
        );
      }
      return Result.ok(
        StudentGamification.fromJson(
          Map<String, dynamic>.from(responses[0] as Map),
          responses[1] as List,
        ),
      );
    } on PostgrestException catch (error) {
      return Result.err(
        AppError(
          'Không thể tải thành tích học tập: ${error.message}',
          code: AppErrorCode.network,
        ),
      );
    } on Exception catch (error) {
      return Result.err(
        AppError(
          'Không thể tải thành tích học tập: $error',
          code: AppErrorCode.network,
        ),
      );
    }
  }
}
