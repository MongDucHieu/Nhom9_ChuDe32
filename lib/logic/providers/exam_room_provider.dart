import 'dart:math';

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/models/exam_room.dart';
import 'package:flutter/foundation.dart';

class ExamRoomProvider extends ChangeNotifier {
  ExamRoomProvider({this._store = const LocalStore()});

  final LocalStore _store;
  List<ExamRoom> _rooms = const [];
  bool _loading = false;
  String? _error;

  List<ExamRoom> get rooms => List.unmodifiable(_rooms);
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    final result = await _store.loadExamRooms();
    result.when(
      ok: (items) {
        _rooms = items;
        _loading = false;
      },
      err: (e) {
        _error = e.message;
        _loading = false;
      },
    );
    notifyListeners();
  }

  Future<Result<ExamRoom>> createRoom({
    required String title,
    required String teacherId,
    required DateTime startAt,
    required DateTime endAt,
    required int questionCount,
    required int durationMinutes,
    bool allowImageTutor = false,
  }) async {
    if (!endAt.isAfter(startAt)) {
      return Result.err(
        const AppError('Thời gian kết thúc phải sau thời gian bắt đầu.'),
      );
    }
    await load();
    final random = Random.secure();
    String pin;
    do {
      pin = (100000 + random.nextInt(900000)).toString();
    } while (_rooms.any((room) => room.pin == pin));

    final room = ExamRoom(
      id: 'room-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      pin: pin,
      teacherId: teacherId,
      startAtIso: startAt.toIso8601String(),
      endAtIso: endAt.toIso8601String(),
      questionCount: questionCount,
      durationMinutes: durationMinutes,
      allowImageTutor: allowImageTutor,
    );
    final next = [room, ..._rooms];
    final saved = await _store.saveExamRooms(next);
    return saved.when(
      ok: (_) {
        _rooms = next;
        notifyListeners();
        return Result.ok(room);
      },
      err: Result<ExamRoom>.err,
    );
  }

  Future<Result<ExamRoom>> joinByPin({
    required String pin,
    required String studentId,
  }) async {
    await load();
    final normalized = pin.trim();
    final room = _rooms.where((e) => e.pin == normalized).firstOrNull;
    if (room == null) {
      return Result.err(const AppError('Mã PIN không đúng.'));
    }
    if (room.closed) {
      return Result.err(const AppError('Phòng thi đã đóng.'));
    }
    final status = room.statusAt(DateTime.now());
    if (status == ExamRoomStatus.expired) {
      return Result.err(const AppError('Phòng thi đã hết hạn.'));
    }
    if (status == ExamRoomStatus.scheduled) {
      return Result.err(const AppError('Phòng thi chưa bắt đầu.'));
    }
    if (room.participantIds.contains(studentId)) {
      return Result.err(const AppError('Sinh viên đã tham gia phòng này.'));
    }
    final updated = room.copyWith(
      participantIds: [...room.participantIds, studentId],
    );
    final next = _rooms.map((e) => e.id == room.id ? updated : e).toList();
    final saved = await _store.saveExamRooms(next);
    return saved.when(
      ok: (_) {
        _rooms = next;
        notifyListeners();
        return Result.ok(updated);
      },
      err: Result<ExamRoom>.err,
    );
  }

  Future<Result<void>> closeRoom(String roomId) async {
    final next = _rooms.map((room) {
      return room.id == roomId ? room.copyWith(closed: true) : room;
    }).toList();
    final saved = await _store.saveExamRooms(next);
    return saved.when(
      ok: (_) {
        _rooms = next;
        notifyListeners();
        return Result.ok(null);
      },
      err: Result<void>.err,
    );
  }
}
