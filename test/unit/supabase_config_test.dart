import 'package:bilingual_quiz_app/data/datasources/supabase_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('isConfigured is false when build-time values are absent', () {
    expect(SupabaseConfig.isConfigured, isFalse);
  });

  test('initialize permits offline mode when both values are absent', () async {
    await expectLater(SupabaseConfig.initialize(), completes);
  });
}
