/// Unit test cho model câu hỏi và bộ câu hỏi.
library;

import 'dart:convert';

import 'package:bilingual_quiz_app/data/models/question.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Question', () {
    const Map<String, dynamic> rawQuestion = <String, dynamic>{
      'code_id': 'K01-001',
      'number': 1,
      'vi_question': 'Câu hỏi tiếng Việt',
      'en_question': 'English question',
      'options': <String, dynamic>{
        'A': <String, dynamic>{'vi': 'A', 'en': 'A'},
        'B': <String, dynamic>{'vi': 'B', 'en': 'B'},
      },
      'answer': 'A',
      'answer_text_vi': 'A',
      'explanation_vi': 'Giải thích',
      'explanation_en': 'Explanation',
      'level': 'remember',
      'topic_vi': 'Chủ đề',
      'topic_en': 'Topic',
    };

    test('fromJson ánh xạ đúng các trường', () {
      final Question question = Question.fromJson(rawQuestion);

      expect(question.id, 'K01-001');
      expect(question.number, 1);
      expect(question.viQuestion, 'Câu hỏi tiếng Việt');
      expect(question.enQuestion, 'English question');
      expect(question.answer, 'A');
      expect(question.options.length, 2);
      expect(question.level, 'remember');
    });

    test('questionText chọn đúng ngôn ngữ', () {
      final Question question = Question.fromJson(rawQuestion);

      expect(question.questionText(true), 'Câu hỏi tiếng Việt');
      expect(question.questionText(false), 'English question');
    });

    test('optionByLabel tìm đúng tuỳ chọn', () {
      final Question question = Question.fromJson(rawQuestion);

      expect(question.optionByLabel('B')?.vi, 'B');
      expect(question.optionByLabel('Z'), isNull);
      expect(question.optionByLabel(null), isNull);
    });

    test('toJson rồi fromJson giữ nguyên dữ liệu chính', () {
      final Question question = Question.fromJson(rawQuestion);
      final Question restored = Question.fromJson(question.toJson());

      expect(restored.id, question.id);
      expect(restored.answer, question.answer);
      expect(restored.options.length, question.options.length);
    });
  });

  group('QuestionBank', () {
    test('fromJsonString phân tích được danh sách câu hỏi', () {
      const String json = '''
      {
        "meta": {"title": "300 câu"},
        "levels": [{"key": "remember", "vi": "Nhớ", "en": "Remember"}],
        "blocks": [{"block": 1, "count": 1}],
        "questions": [
          {
            "code_id": "K01-001",
            "number": 1,
            "vi_question": "Q1",
            "en_question": "Q1 en",
            "options": {"A": {"vi": "A", "en": "A"}},
            "answer": "A",
            "level": "remember"
          },
          {
            "code_id": "K01-002",
            "number": 2,
            "vi_question": "Q2",
            "en_question": "Q2 en",
            "options": {"A": {"vi": "A", "en": "A"}},
            "answer": "A",
            "level": "understand"
          }
        ]
      }
      ''';

      final QuestionBank bank = QuestionBank.fromJsonString(json);

      expect(bank.total, 2);
      expect(bank.byLevel('remember').length, 1);
      expect(bank.byLevel('understand').length, 1);
      expect(bank.blocks.length, 1);
      expect(bank.meta['title'], '300 câu');
    });

    test('fromJsonString ném FormatException khi JSON sai', () {
      expect(
        () => QuestionBank.fromJsonString('not a json'),
        throwsA(isA<FormatException>()),
      );
    });

    test('fromJsonString trả về bộ rỗng khi thiếu trường questions', () {
      final QuestionBank bank = QuestionBank.fromJsonString('{}');

      expect(bank.total, 0);
    });

    test('JSON hợp lệ thì jsonDecode không lỗi', () {
      expect(jsonDecode('{"a": 1}'), isA<Map<String, dynamic>>());
    });
  });
}
