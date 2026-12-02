import 'package:bilingual_quiz_app/data/models/question.dart';

class QuestionPage {
  const QuestionPage({
    required this.items,
    required this.offset,
    required this.hasMore,
    this.isOffline = false,
  });

  final List<Question> items;
  final int offset;
  final bool hasMore;
  final bool isOffline;
}
