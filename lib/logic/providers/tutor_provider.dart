import 'dart:convert';

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/logic/services/tutor_service.dart';
import 'package:flutter/foundation.dart';

class TutorMessage {
  const TutorMessage({required this.role, required this.text});
  final String role;
  final String text;
}

class TutorProvider extends ChangeNotifier {
  TutorProvider({TutorService? service})
    : _service = service ?? const TutorService();

  final TutorService _service;
  final List<TutorMessage> _messages = [];
  final List<DateTime> _requestTimes = [];
  bool _answering = false;
  String? _error;

  List<TutorMessage> get messages => List.unmodifiable(_messages);
  bool get isAnswering => _answering;
  String? get error => _error;

  Future<void> sendText({
    required String question,
    required bool allowDirectAnswer,
  }) async {
    if (!_acceptRequest()) return;
    _messages.add(TutorMessage(role: 'user', text: question));
    _answering = true;
    _error = null;
    notifyListeners();

    final result = await _service.ask(
      question: question,
      allowDirectAnswer: allowDirectAnswer,
    );
    result.when(
      ok: (answer) =>
          _messages.add(TutorMessage(role: 'assistant', text: answer)),
      err: (error) => _error = error.message,
    );
    _answering = false;
    notifyListeners();
  }

  Future<void> sendImage({
    required Uint8List bytes,
    required String question,
    required bool allowDirectAnswer,
  }) async {
    if (!_acceptRequest()) return;
    _messages.add(
      TutorMessage(
        role: 'user',
        text: question.isEmpty ? 'Hỏi bằng hình ảnh' : question,
      ),
    );
    _answering = true;
    _error = null;
    notifyListeners();

    final result = await _service.ask(
      question: question,
      imageBase64: base64Encode(bytes),
      allowDirectAnswer: allowDirectAnswer,
    );
    result.when(
      ok: (answer) =>
          _messages.add(TutorMessage(role: 'assistant', text: answer)),
      err: (error) => _error = error.message,
    );
    _answering = false;
    notifyListeners();
  }

  bool _acceptRequest() {
    final now = DateTime.now();
    _requestTimes.removeWhere(
      (time) => now.difference(time) > const Duration(minutes: 1),
    );
    if (_requestTimes.length >= 10) {
      _error = 'Bạn đã gửi quá 10 yêu cầu trong 1 phút. Vui lòng chờ trước khi gửi tiếp.';
      notifyListeners();
      return false;
    }
    _requestTimes.add(now);
    return true;
  }

  void clear() {
    _messages.clear();
    _error = null;
    notifyListeners();
  }
}
