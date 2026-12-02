import 'dart:async';

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/models/exit_event.dart';
import 'package:bilingual_quiz_app/data/models/learning_records.dart';
import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/data/repositories/learning_repository.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseLearningRepository implements LearningRepository {
  const SupabaseLearningRepository(
    this.client, {
    this._localStore = const LocalStore(),
  });

  final SupabaseClient client;
  final LocalStore _localStore;

  @override
  Future<Result<List<LearningClass>>> getTeacherClasses() async {
    try {
      final rows = await client
          .from('classes')
          .select('id,name,created_at,class_members(student_id)')
          .order('created_at', ascending: false);
      return Result.ok(
        rows.map((row) {
          final members = row['class_members'] as List? ?? const [];
          return LearningClass(
            id: row['id'].toString(),
            name: row['name'].toString(),
            createdAt: row['created_at'].toString(),
            memberCount: members.length,
          );
        }).toList(),
      );
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<LearningClass>> createClass(String name) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return _authenticationRequired();
    try {
      final row = await client
          .from('classes')
          .insert({'name': name.trim(), 'teacher_id': userId})
          .select('id,name,created_at')
          .single();
      return Result.ok(
        LearningClass(
          id: row['id'].toString(),
          name: row['name'].toString(),
          createdAt: row['created_at'].toString(),
          memberCount: 0,
        ),
      );
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<void>> addStudent(String classId, String email) async {
    try {
      await client.rpc(
        'add_student_to_class',
        params: {'target_class': classId, 'student_email': email.trim()},
      );
      return Result.ok(null);
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<void>> removeStudent(String classId, String studentId) async {
    try {
      await client
          .from('class_members')
          .delete()
          .eq('class_id', classId)
          .eq('student_id', studentId);
      return Result.ok(null);
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<List<ClassStudent>>> getClassStudents(String classId) async {
    try {
      final rows = await client
          .from('class_members')
          .select(
            'student_id,profiles!class_members_student_id_fkey(id,display_name)',
          )
          .eq('class_id', classId)
          .order('joined_at');
      return Result.ok(
        rows.map((row) {
          final profile = row['profiles'] as Map<String, dynamic>? ?? const {};
          return ClassStudent(
            id: row['student_id'].toString(),
            displayName:
                profile['display_name']?.toString().trim().isNotEmpty == true
                ? profile['display_name'].toString()
                : 'Học sinh',
          );
        }).toList(),
      );
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<List<RoomSummary>>> getTeacherRooms() async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return _authenticationRequired();
    try {
      final rows = await client
          .from('exam_rooms')
          .select(
            'id,exam_id,join_pin,starts_at,ends_at,closed_at,exams(title),room_participants(student_id,profiles!room_participants_student_id_fkey(display_name))',
          )
          .eq('teacher_id', userId)
          .order('created_at', ascending: false);
      return Result.ok(
        rows.map((row) {
          final exam = row['exams'] as Map<String, dynamic>? ?? const {};
          final participants = (row['room_participants'] as List? ?? const [])
              .map((participant) {
                final profile =
                    participant['profiles'] as Map<String, dynamic>? ??
                    const {};
                return ClassStudent(
                  id: participant['student_id'].toString(),
                  displayName:
                      profile['display_name']?.toString().trim().isNotEmpty ==
                          true
                      ? profile['display_name'].toString()
                      : 'Học sinh',
                );
              })
              .toList();
          return RoomSummary(
            id: row['id'].toString(),
            examId: row['exam_id'].toString(),
            title: exam['title']?.toString() ?? 'Bài thi',
            pin: row['join_pin'].toString(),
            startsAt: row['starts_at'].toString(),
            endsAt: row['ends_at'].toString(),
            closed: row['closed_at'] != null,
            participantCount: participants.length,
            participants: participants,
          );
        }).toList(),
      );
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<void>> closeRoom(String roomId) async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return _authenticationRequired();
    try {
      await client
          .from('exam_rooms')
          .update({'closed_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', roomId)
          .eq('teacher_id', userId);
      return Result.ok(null);
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<RoomSummary>> createExamRoom({
    required String classId,
    required String title,
    required DateTime startsAt,
    required DateTime endsAt,
    required int durationMinutes,
    required int questionCount,
    required List<Question> questionBank,
  }) async {
    try {
      final bundle = questionBank.map((question) {
        final content = question.toJson()
          ..remove('answer')
          ..remove('answer_text_vi')
          ..remove('explanation_vi')
          ..remove('explanation_en');
        return {
          'id': question.codeId,
          'section_code': 'block-${question.block}',
          'section_title_vi': question.topicVi,
          'section_title_en': question.topicEn,
          'correct_choice': question.answer,
          'content': content,
        };
      }).toList();
      final response = await client.rpc(
        'create_exam_room',
        params: {
          'target_class': classId,
          'exam_title': title.trim(),
          'starts_at': startsAt.toUtc().toIso8601String(),
          'ends_at': endsAt.toUtc().toIso8601String(),
          'duration_minutes': durationMinutes,
          'desired_question_count': questionCount,
          'questions': bundle,
        },
      );
      final created = Map<String, dynamic>.from(response as Map);
      return Result.ok(
        RoomSummary(
          id: created['room_id'].toString(),
          examId: created['exam_id'].toString(),
          title: title.trim(),
          pin: created['join_pin'].toString(),
          startsAt: startsAt.toIso8601String(),
          endsAt: endsAt.toIso8601String(),
          closed: false,
        ),
      );
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<JoinedRoom>> joinRoom(String pin) async {
    var participationRecorded = false;
    try {
      final roomId = await client
          .rpc('join_exam_room', params: {'room_pin': pin.trim()})
          .timeout(const Duration(seconds: 20));
      participationRecorded = true;
      if (roomId == null || roomId.toString().isEmpty) {
        throw const FormatException(
          'Supabase không trả về mã phòng sau khi tham gia.',
        );
      }
      final row = await client
          .from('exam_rooms')
          .select(
            'id,exam_id,exams(title,duration_minutes,question_count,exam_questions(position,questions(id,content)))',
          )
          .eq('id', roomId.toString())
          .single()
          .timeout(const Duration(seconds: 20));
      final rawExam = row['exams'];
      if (rawExam is! Map) {
        throw const FormatException(
          'Không tìm thấy bài thi của phòng này trong Supabase.',
        );
      }
      final exam = Map<String, dynamic>.from(rawExam);
      final rawLinks = exam['exam_questions'];
      if (rawLinks is! List || rawLinks.isEmpty) {
        throw const FormatException(
          'Bài thi chưa có câu hỏi được liên kết trên Supabase.',
        );
      }
      final orderedQuestions = <MapEntry<int, String>>[];
      final examQuestions = <MapEntry<int, Question>>[];
      for (final rawLink in rawLinks) {
        if (rawLink is! Map) {
          throw const FormatException(
            'Danh sách câu hỏi của bài thi có dữ liệu không hợp lệ.',
          );
        }
        final link = Map<String, dynamic>.from(rawLink);
        final position = link['position'];
        final question = link['questions'];
        if (position is! num ||
            question is! Map ||
            question['id'] == null ||
            question['id'].toString().isEmpty ||
            question['content'] is! Map) {
          throw const FormatException(
            'Một câu hỏi của bài thi bị thiếu nội dung hoặc thứ tự.',
          );
        }
        final questionId = question['id'].toString();
        orderedQuestions.add(MapEntry(position.toInt(), questionId));
        examQuestions.add(
          MapEntry(
            position.toInt(),
            Question.fromJson({
              ...Map<String, dynamic>.from(question['content'] as Map),
              'number': position.toInt(),
              'code_id': questionId,
              'answer': '',
            }),
          ),
        );
      }
      orderedQuestions.sort((a, b) => a.key.compareTo(b.key));
      examQuestions.sort((a, b) => a.key.compareTo(b.key));
      final questionIds = orderedQuestions.map((entry) => entry.value).toList();
      final expectedCount = int.tryParse(
        exam['question_count']?.toString() ?? '',
      );
      if (expectedCount != null && expectedCount != questionIds.length) {
        throw FormatException(
          'Bài thi có $expectedCount câu nhưng chỉ tải được '
          '${questionIds.length} câu từ Supabase.',
        );
      }
      return Result.ok(
        JoinedRoom(
          roomId: row['id'].toString(),
          examId: row['exam_id'].toString(),
          title: exam['title']?.toString() ?? 'Bài thi',
          questionCount:
              int.tryParse(exam['question_count'].toString()) ??
              questionIds.length,
          durationMinutes:
              int.tryParse(exam['duration_minutes'].toString()) ?? 15,
          questionIds: questionIds,
          questions: examQuestions.map((entry) => entry.value).toList(),
        ),
      );
    } on TimeoutException {
      return Result.err(
        AppError(
          participationRecorded
              ? 'Máy chủ đã ghi nhận bạn tham gia nhưng tải đề thi quá thời gian. '
                    'Kiểm tra kết nối rồi thử lại; không cần yêu cầu giáo viên tạo phòng mới.'
              : 'Yêu cầu tham gia phòng hết thời gian chờ. Hãy kiểm tra kết nối rồi thử lại; '
                    'nếu máy chủ đã nhận yêu cầu, việc nhập lại PIN không tạo lượt tham gia trùng.',
          code: AppErrorCode.network,
        ),
      );
    } on FormatException catch (error) {
      return Result.err(
        AppError(
          'Phòng đã ghi nhận bạn tham gia nhưng không thể tải đề thi: '
          '${error.message}',
          code: AppErrorCode.dataParse,
        ),
      );
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<List<AttemptSummary>>> getStudentAttempts() async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return _authenticationRequired();
    try {
      final rows = await client
          .from('attempts')
          .select(
            'id,mode,score,total,correct,duration_seconds,submitted_at,exams(title)',
          )
          .eq('student_id', userId)
          .order('submitted_at', ascending: false);
      return Result.ok(
        rows.map((row) {
          final exam = row['exams'] as Map<String, dynamic>? ?? const {};
          return AttemptSummary(
            id: row['id'].toString(),
            mode: row['mode'].toString(),
            score: (row['score'] as num).toDouble(),
            total: row['total'] as int,
            correct: row['correct'] as int,
            durationSeconds: row['duration_seconds'] as int,
            submittedAt: row['submitted_at'].toString(),
            title: exam['title']?.toString() ?? 'Lượt ${row['mode']}',
          );
        }).toList(),
      );
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<List<SectionProgress>>> getStudentSectionProgress() async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return _authenticationRequired();
    try {
      final rows = await client
          .from('attempt_answers')
          .select(
            'is_correct,attempts!inner(student_id),questions(knowledge_sections(title_vi,title_en))',
          )
          .eq('attempts.student_id', userId);
      final totals = <String, (int, int)>{};
      for (final row in rows) {
        final question = row['questions'] as Map<String, dynamic>? ?? const {};
        final section =
            question['knowledge_sections'] as Map<String, dynamic>? ?? const {};
        final title = section['title_vi']?.toString() ?? 'Khác';
        final current = totals[title] ?? (0, 0);
        totals[title] = (
          current.$1 + (row['is_correct'] == true ? 1 : 0),
          current.$2 + 1,
        );
      }
      return Result.ok(
        totals.entries
            .map(
              (entry) => SectionProgress(
                title: entry.key,
                correct: entry.value.$1,
                total: entry.value.$2,
              ),
            )
            .toList(),
      );
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<List<AttemptSummary>>> getTeacherAttempts() async {
    try {
      final rows = await client
          .from('attempts')
          .select(
            'id,mode,score,total,correct,duration_seconds,submitted_at,profiles!attempts_student_id_fkey(display_name),exams(title)',
          )
          .order('submitted_at', ascending: false);
      return Result.ok(
        rows.map((row) {
          final exam = row['exams'] as Map<String, dynamic>? ?? const {};
          final student = row['profiles'] as Map<String, dynamic>? ?? const {};
          return AttemptSummary(
            id: row['id'].toString(),
            mode: row['mode'].toString(),
            score: (row['score'] as num).toDouble(),
            total: row['total'] as int,
            correct: row['correct'] as int,
            durationSeconds: row['duration_seconds'] as int,
            submittedAt: row['submitted_at'].toString(),
            title: exam['title']?.toString() ?? 'Bài làm',
            studentName: student['display_name']?.toString(),
          );
        }).toList(),
      );
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<List<AttemptDetail>>> getTeacherExamAttempts(
    String examId,
  ) async {
    try {
      final rows = await client
          .from('attempts')
          .select(
            'id,mode,score,total,correct,duration_seconds,submitted_at,profiles!attempts_student_id_fkey(display_name),exams(title),attempt_exit_events(event_type,occurred_at)',
          )
          .eq('exam_id', examId)
          .order('submitted_at', ascending: false);
      return Result.ok(
        rows.map((row) {
          final exam = row['exams'] as Map<String, dynamic>? ?? const {};
          final student = row['profiles'] as Map<String, dynamic>? ?? const {};
          final events = row['attempt_exit_events'] as List? ?? const [];
          return AttemptDetail(
            summary: AttemptSummary(
              id: row['id'].toString(),
              mode: row['mode'].toString(),
              score: (row['score'] as num).toDouble(),
              total: row['total'] as int,
              correct: row['correct'] as int,
              durationSeconds: row['duration_seconds'] as int,
              submittedAt: row['submitted_at'].toString(),
              title: exam['title']?.toString() ?? 'Bài thi',
              studentName: student['display_name']?.toString(),
            ),
            exitEvents: events
                .map(
                  (event) => ExamExitEvent(
                    type: event['event_type'].toString(),
                    occurredAtIso: event['occurred_at'].toString(),
                  ),
                )
                .toList(),
          );
        }).toList(),
      );
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  @override
  Future<Result<QuizResult?>> saveAttempt({
    required QuizResult result,
    required List<Question> questions,
    required Map<int, String> answers,
  }) async {
    final attemptMode = result.roomId == null
        ? (result.mode == 'practice' ? 'practice' : 'mock')
        : 'exam';
    final request = _attemptRequest(result, questions, answers, attemptMode);
    if (attemptMode != 'exam' && await _isOffline()) {
      final queued = await _queueAttempt(request);
      return queued.when(
        ok: (_) => Result.ok(null),
        err: (error) => Result.err(error),
      );
    }

    try {
      if (attemptMode == 'exam') {
        final response = await client.rpc(
          'submit_exam_attempt_with_result',
          params: {
            'target_exam': result.examId,
            'target_room': result.roomId,
            'attempt_started_at': request['attempt_started_at'],
            'attempt_submitted_at': request['attempt_submitted_at'],
            'elapsed_seconds': result.durationSeconds,
            'submitted_answers': request['submitted_answers'],
            'exit_events': request['exit_events'],
          },
        );
        return Result.ok(
          _gradedExamResult(
            response,
            result: result,
            questions: questions,
            answers: answers,
          ),
        );
      } else {
        await client.rpc(
          'submit_attempt_idempotent',
          params: {
            'client_request_id': request['request_id'],
            'attempt_mode': attemptMode,
            'target_exam': null,
            'target_room': null,
            'attempt_started_at': request['attempt_started_at'],
            'attempt_submitted_at': request['attempt_submitted_at'],
            'elapsed_seconds': result.durationSeconds,
            'submitted_answers': request['submitted_answers'],
            'exit_events': request['exit_events'],
          },
        );
      }
      return Result.ok(null);
    } on FormatException catch (error) {
      return Result.err(AppError(error.message, code: AppErrorCode.dataParse));
    } on PostgrestException catch (error) {
      return Result.err(_networkError(error));
    } on Exception catch (error) {
      if (attemptMode != 'exam' && await _isOffline()) {
        final queued = await _queueAttempt(request);
        return queued.when(
          ok: (_) => Result.ok(null),
          err: (queueError) => Result.err(queueError),
        );
      }
      return Result.err(_unexpectedNetworkError(error));
    }
  }

  QuizResult _gradedExamResult(
    dynamic response, {
    required QuizResult result,
    required List<Question> questions,
    required Map<int, String> answers,
  }) {
    if (response is! Map ||
        response['attempt_id'] == null ||
        response['correct'] is! num ||
        response['total'] is! num ||
        response['submitted_at'] == null ||
        response['correct_question_ids'] is! List) {
      throw const FormatException('Máy chủ chưa trả về điểm thi hợp lệ.');
    }
    final correctIds = (response['correct_question_ids'] as List)
        .map((id) => id.toString())
        .toSet();
    final questionById = {
      for (final question in questions) question.codeId: question,
    };
    if (correctIds.any((id) => !questionById.containsKey(id))) {
      throw const FormatException(
        'Máy chủ trả về câu đúng không thuộc bài thi.',
      );
    }
    final correct = (response['correct'] as num).toInt();
    final total = (response['total'] as num).toInt();
    if (total != questions.length || correct != correctIds.length) {
      throw const FormatException(
        'Kết quả chấm máy chủ không khớp với số câu thi.',
      );
    }
    final correctNumbers = questions
        .where((question) => correctIds.contains(question.codeId))
        .map((question) => question.number)
        .toSet();
    final questionNumbers = questions
        .map((question) => question.number)
        .toList();
    return QuizResult(
      id: response['attempt_id'].toString(),
      dateIso: response['submitted_at'].toString(),
      mode: 'exam',
      total: total,
      correct: correct,
      questionNumbers: questionNumbers,
      wrongNumbers: questionNumbers
          .where((number) => !correctNumbers.contains(number))
          .toList(),
      durationSeconds: result.durationSeconds,
      roomId: result.roomId,
      examId: result.examId,
      studentId: result.studentId,
      studentName: result.studentName,
      exitEvents: result.exitEvents,
      selectedAnswers: answers,
    );
  }

  Future<Result<int>> syncPendingAttempts() async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) {
      return Result.err(
        AppError(
          'Đăng nhập để đồng bộ lượt làm bài.',
          code: AppErrorCode.network,
        ),
      );
    }
    final pendingResult = await _localStore.loadPendingAttempts();
    if (pendingResult case Err<List<Map<String, dynamic>>>(:final error)) {
      return Result.err(error);
    }
    final pending = (pendingResult as Ok<List<Map<String, dynamic>>>).value;
    var synced = 0;
    for (final request in pending) {
      if (request['student_id'] != userId) continue;
      try {
        await client.rpc(
          'submit_attempt_idempotent',
          params: {
            'client_request_id': request['request_id'],
            'attempt_mode': request['attempt_mode'],
            'target_exam': null,
            'target_room': null,
            'attempt_started_at': request['attempt_started_at'],
            'attempt_submitted_at': request['attempt_submitted_at'],
            'elapsed_seconds': request['elapsed_seconds'],
            'submitted_answers': request['submitted_answers'],
            'exit_events': request['exit_events'],
          },
        );
        final removed = await _localStore.removePendingAttempt(
          request['request_id'].toString(),
          studentId: userId,
        );
        if (removed case Err<void>(:final error)) return Result.err(error);
        synced++;
      } on PostgrestException catch (error) {
        return Result.err(_networkError(error));
      } on Exception catch (error) {
        return Result.err(_unexpectedNetworkError(error));
      }
    }
    return Result.ok(synced);
  }

  Map<String, dynamic> _attemptRequest(
    QuizResult result,
    List<Question> questions,
    Map<int, String> answers,
    String attemptMode,
  ) {
    final submittedAt = DateTime.parse(result.dateIso).toUtc();
    return {
      'request_id': result.id,
      'student_id': client.auth.currentUser?.id,
      'attempt_mode': attemptMode,
      'attempt_started_at': submittedAt
          .subtract(Duration(seconds: result.durationSeconds))
          .toIso8601String(),
      'attempt_submitted_at': submittedAt.toIso8601String(),
      'elapsed_seconds': result.durationSeconds,
      'submitted_answers': questions
          .map(
            (question) => {
              'question_id': question.codeId,
              'choice': answers[question.number],
            },
          )
          .toList(),
      'exit_events': result.exitEvents
          .map(
            (event) => {
              'type': event.type,
              'occurredAtIso': event.occurredAtIso,
            },
          )
          .toList(),
    };
  }

  Future<Result<void>> _queueAttempt(Map<String, dynamic> request) async {
    if (request['student_id'] == null) return _authenticationRequired();
    final queued = await _localStore.enqueueAttempt(request);
    if (queued case Err<void>(:final error)) return Result.err(error);
    return Result.err(
      AppError(
        'Lượt luyện tập đã lưu trên thiết bị và đang chờ đồng bộ khi có mạng.',
        code: AppErrorCode.network,
      ),
    );
  }

  Future<bool> _isOffline() async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      return connectivity.contains(ConnectivityResult.none);
    } on Exception {
      return false;
    }
  }

  AppError _networkError(PostgrestException error) => AppError(
    'Không thể lưu hoặc tải dữ liệu: ${error.message}',
    code: AppErrorCode.network,
  );

  AppError _unexpectedNetworkError(Exception error) => AppError(
    'Không thể kết nối với Supabase: $error',
    code: AppErrorCode.network,
  );

  Result<T> _authenticationRequired<T>() => Result.err(
    const AppError(
      'Phiên đăng nhập đã hết hạn. Hãy đăng nhập lại.',
      code: AppErrorCode.network,
    ),
  );
}
