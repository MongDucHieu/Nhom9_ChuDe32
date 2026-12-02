import 'dart:async';

import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/logic/providers/tutor_provider.dart';
import 'package:bilingual_quiz_app/logic/services/tutor_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'publishes streamed chunks before completing the assistant answer',
    () async {
      final service = _DelayedStreamingTutorService();
      final provider = TutorProvider(service: service);

      final response = provider.sendText(
        question: 'Explain widgets',
        allowDirectAnswer: true,
      );
      await service.firstChunk.future;

      expect(provider.messages.last.role, 'assistant');
      expect(provider.messages.last.text, '**A rendered');

      service.finish.complete();
      await response;

      expect(provider.messages.last.text, '**A rendered widget**');
      expect(provider.isAnswering, isFalse);
      provider.dispose();
    },
  );

  test(
    'clears answering state and exposes unexpected service failures',
    () async {
      final provider = TutorProvider(service: _FailingTutorService());

      await provider.sendText(
        question: 'Explain widgets',
        allowDirectAnswer: true,
      );

      expect(provider.isAnswering, isFalse);
      expect(provider.error, contains('Vui lòng thử lại'));
      provider.dispose();
    },
  );
}

class _DelayedStreamingTutorService extends TutorService {
  _DelayedStreamingTutorService() : super();

  final firstChunk = Completer<void>();
  final finish = Completer<void>();

  @override
  Future<Result<String>> ask({
    required String question,
    String? imageBase64,
    bool allowDirectAnswer = true,
    String? studyContext,
    void Function(String chunk)? onChunk,
  }) async {
    onChunk?.call('**A rendered');
    firstChunk.complete();
    await finish.future;
    onChunk?.call(' widget**');
    return Result.ok('**A rendered widget**');
  }
}

class _FailingTutorService extends TutorService {
  _FailingTutorService() : super();

  @override
  Future<Result<String>> ask({
    required String question,
    String? imageBase64,
    bool allowDirectAnswer = true,
    String? studyContext,
    void Function(String chunk)? onChunk,
  }) async {
    throw Exception('test failure');
  }
}
