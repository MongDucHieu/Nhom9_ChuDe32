import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LiveExamStatus {
  const LiveExamStatus({required this.violationCount, required this.locked});

  final int violationCount;
  final bool locked;
}

class LiveExamEvent {
  const LiveExamEvent({
    required this.studentId,
    required this.type,
    required this.occurredAt,
    required this.violationNumber,
  });

  final String studentId;
  final String type;
  final String occurredAt;
  final int violationNumber;
}

class LiveExamParticipant {
  const LiveExamParticipant({
    required this.studentId,
    required this.displayName,
    required this.status,
    required this.violationCount,
  });

  final String studentId;
  final String displayName;
  final String status;
  final int violationCount;
}

class SupabaseLiveExamMonitoringRepository {
  const SupabaseLiveExamMonitoringRepository(this._client);

  final SupabaseClient _client;

  Future<Result<void>> start(String roomId) async {
    try {
      await _client.rpc(
        'start_exam_live_attempt',
        params: {'target_room': roomId},
      );
      return Result.ok(null);
    } on PostgrestException catch (error) {
      return Result.err(AppError(error.message, code: AppErrorCode.network));
    } on Exception catch (error) {
      return Result.err(
        AppError(
          'Không thể bắt đầu giám sát ca thi: $error',
          code: AppErrorCode.network,
        ),
      );
    }
  }

  Future<Result<LiveExamStatus>> recordEvent(
    String roomId,
    String eventType,
  ) async {
    try {
      final response = await _client.rpc(
        'record_exam_exit_event',
        params: {'target_room': roomId, 'event_name': eventType},
      );
      if (response is! Map ||
          response['violation_count'] is! num ||
          response['locked'] is! bool) {
        return Result.err(
          const AppError(
            'Trạng thái giám sát ca thi không hợp lệ.',
            code: AppErrorCode.dataParse,
          ),
        );
      }
      return Result.ok(
        LiveExamStatus(
          violationCount: (response['violation_count'] as num).toInt(),
          locked: response['locked'] as bool,
        ),
      );
    } on PostgrestException catch (error) {
      return Result.err(AppError(error.message, code: AppErrorCode.network));
    } on Exception catch (error) {
      return Result.err(
        AppError(
          'Không thể ghi nhận sự kiện thi: $error',
          code: AppErrorCode.network,
        ),
      );
    }
  }

  Future<Result<List<LiveExamEvent>>> getEvents(String roomId) async {
    try {
      final rows = await _client
          .from('exam_live_events')
          .select('student_id,event_type,occurred_at,violation_number')
          .eq('room_id', roomId)
          .order('occurred_at', ascending: false)
          .limit(500);
      return Result.ok(
        rows
            .map(
              (row) => LiveExamEvent(
                studentId: row['student_id'].toString(),
                type: row['event_type'].toString(),
                occurredAt: row['occurred_at'].toString(),
                violationNumber: (row['violation_number'] as num).toInt(),
              ),
            )
            .toList(),
      );
    } on PostgrestException catch (error) {
      return Result.err(AppError(error.message, code: AppErrorCode.network));
    } on Exception catch (error) {
      return Result.err(
        AppError(
          'Không thể tải sự kiện thi: $error',
          code: AppErrorCode.network,
        ),
      );
    }
  }

  Future<Result<List<LiveExamParticipant>>> getParticipants(
    String roomId,
  ) async {
    try {
      final participants = await _client
          .from('room_participants')
          .select(
            'student_id,profiles!room_participants_student_id_fkey(display_name)',
          )
          .eq('room_id', roomId)
          .order('joined_at');
      final liveAttempts = await _client
          .from('exam_live_attempts')
          .select('student_id,violation_count,locked_at,ended_at')
          .eq('room_id', roomId);
      final liveByStudent = {
        for (final attempt in liveAttempts)
          attempt['student_id'].toString(): attempt,
      };
      return Result.ok(
        participants.map((row) {
          final studentId = row['student_id'].toString();
          final profile = row['profiles'] as Map<String, dynamic>? ?? const {};
          final live = liveByStudent[studentId];
          final status = live == null
              ? 'Chờ bắt đầu'
              : live['locked_at'] != null
              ? 'Đã khóa'
              : live['ended_at'] != null
              ? 'Đã nộp'
              : 'Đang làm';
          return LiveExamParticipant(
            studentId: studentId,
            displayName:
                profile['display_name']?.toString().trim().isNotEmpty == true
                ? profile['display_name'].toString()
                : 'Học sinh',
            status: status,
            violationCount: (live?['violation_count'] as num?)?.toInt() ?? 0,
          );
        }).toList(),
      );
    } on PostgrestException catch (error) {
      return Result.err(AppError(error.message, code: AppErrorCode.network));
    } on Exception catch (error) {
      return Result.err(
        AppError(
          'Không thể tải danh sách dự thi: $error',
          code: AppErrorCode.network,
        ),
      );
    }
  }

  RealtimeChannel watchRoom(String roomId, void Function() onChanged) => _client
      .channel('exam-live-$roomId')
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'room_participants',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'room_id',
          value: roomId,
        ),
        callback: (_) => onChanged(),
      )
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'exam_live_attempts',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'room_id',
          value: roomId,
        ),
        callback: (_) => onChanged(),
      )
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'exam_live_events',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'room_id',
          value: roomId,
        ),
        callback: (_) => onChanged(),
      )
      .subscribe();

  Future<void> stopWatching(RealtimeChannel channel) =>
      _client.removeChannel(channel);
}
