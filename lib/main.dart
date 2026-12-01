/// Điểm vào app: chạy [App] với Provider + MaterialApp + HomeScreen.
library;

import 'package:bilingual_quiz_app/app.dart';
import 'package:bilingual_quiz_app/data/datasources/supabase_config.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  runApp(const App());
}
