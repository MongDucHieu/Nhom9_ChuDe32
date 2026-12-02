import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/question_page.dart';

abstract interface class QuestionCatalogRepository {
  Future<Result<QuestionPage>> getPage({
    int? block,
    String? level,
    String? topic,
    int offset = 0,
    int limit = 20,
  });
}
