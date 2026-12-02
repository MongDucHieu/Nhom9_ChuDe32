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
    String? studyContext,
  }) async {
    if (!_acceptRequest()) return;
    _messages.add(TutorMessage(role: 'user', text: question));
    _answering = true;
    _error = null;
    notifyListeners();
    var streamedAnswer = '';

    try {
      final result = await _service.ask(
        question: question,
        allowDirectAnswer: allowDirectAnswer,
        studyContext: studyContext,
        onChunk: (chunk) {
          streamedAnswer += chunk;
          _setPartialAnswer(streamedAnswer);
        },
      );
      result.when(
        ok: (answer) => _setFinalAnswer(answer),
        err: (error) => _error = error.message,
      );
    } on Exception catch (error) {
      debugPrint('Tutor text request failed: $error');
      _error = 'Không thể nhận câu trả lời lúc này. Vui lòng thử lại.';
    } finally {
      _answering = false;
      notifyListeners();
    }
  }

  Future<void> sendImage({
    required Uint8List bytes,
    required String question,
    required bool allowDirectAnswer,
    String? studyContext,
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
    var streamedAnswer = '';

    try {
      final result = await _service.ask(
        question: question,
        imageBase64: base64Encode(bytes),
        allowDirectAnswer: allowDirectAnswer,
        studyContext: studyContext,
        onChunk: (chunk) {
          streamedAnswer += chunk;
          _setPartialAnswer(streamedAnswer);
        },
      );
      result.when(
        ok: (answer) => _setFinalAnswer(answer),
        err: (error) => _error = error.message,
      );
    } on Exception catch (error) {
      debugPrint('Tutor image request failed: $error');
      _error = 'Không thể nhận câu trả lời lúc này. Vui lòng thử lại.';
    } finally {
      _answering = false;
      notifyListeners();
    }
  }

  bool _acceptRequest() {
    if (_answering) return false;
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

  void _setPartialAnswer(String answer) {
    if (_messages.isNotEmpty && _messages.last.role == 'assistant') {
      _messages[_messages.length - 1] = TutorMessage(
        role: 'assistant',
        text: answer,
      );
    } else {
      _messages.add(TutorMessage(role: 'assistant', text: answer));
    }
    notifyListeners();
  }

  void _setFinalAnswer(String answer) {
    if (_messages.isNotEmpty && _messages.last.role == 'assistant') {
      _messages[_messages.length - 1] = TutorMessage(
        role: 'assistant',
        text: answer,
      );
    } else {
      _messages.add(TutorMessage(role: 'assistant', text: answer));
    }
  }

  void clear() {
    _messages.clear();
    _error = null;
    notifyListeners();
  }
}
