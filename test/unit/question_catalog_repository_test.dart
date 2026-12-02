import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/data/datasources/question_local_datasource.dart';
import 'package:bilingual_quiz_app/data/repositories/supabase_question_catalog_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SupabaseQuestionCatalogRepository repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = SupabaseQuestionCatalogRepository(
      localDatasource: const QuestionLocalDatasource(),
      localStore: const LocalStore(),
    );
  });

  test('loads the requested filtered page from the offline bank', () async {
    final result = await repository.getPage(block: 1, offset: 0, limit: 2);

    expect(result.isOk, isTrue);
    final page = result.valueOrNull!;
    expect(page.items, hasLength(2));
    expect(page.items.every((question) => question.block == 1), isTrue);
    expect(page.offset, 0);
    expect(page.hasMore, isTrue);
    expect(page.isOffline, isTrue);
  });

  test('rejects invalid page ranges', () async {
    final result = await repository.getPage(offset: -1);

    expect(result.isErr, isTrue);
  });
}
