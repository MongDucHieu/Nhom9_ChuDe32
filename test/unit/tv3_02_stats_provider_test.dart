/// Unit-test TV3: trạng thái đọc và xóa lịch sử của StatsProvider.
library;

import 'package:bilingual_quiz_app/core/app_error.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/quiz_result.dart';
import 'package:bilingual_quiz_app/logic/providers/stats_provider.dart';
import 'package:bilingual_quiz_app/logic/repositories/history_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

class _BrokenHistoryRepository implements HistoryRepository {
  bool cleared = false;

  @override
  Future<Result<void>> addResult(QuizResult result) async => Result.ok(null);

  @override
  Future<Result<void>> clear() async {
    cleared = true;
    return Result.ok(null);
  }

  @override
  Future<Result<List<QuizResult>>> getHistory() async => Result.err(
    const AppError('Lịch sử bị hỏng.', code: AppErrorCode.storage),
  );
}

void main() {
  test('load chuyển lịch sử rỗng sang Empty', () async {
    final provider = StatsProvider(historyRepository: FakeHistoryRepo());
    await provider.load();
    expect(provider.isEmpty, isTrue);
    expect(provider.stats?.blocks, hasLength(20));
    provider.dispose();
  });

  test('lỗi lịch sử cho phép xóa và trở về Empty', () async {
    final repository = _BrokenHistoryRepository();
    final provider = StatsProvider(historyRepository: repository);
    await provider.load();
    expect(provider.hasError, isTrue);

    await provider.clearCorruptedHistory();
    expect(repository.cleared, isTrue);
    expect(provider.hasError, isFalse);
    expect(provider.isEmpty, isTrue);
    provider.dispose();
  });
}
