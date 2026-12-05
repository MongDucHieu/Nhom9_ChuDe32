import 'package:bilingual_quiz_app/ui/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';

class BackendSetupScreen extends StatelessWidget {
  const BackendSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  size: 48,
                  color: AppColors.inkMuted,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Chưa cấu hình backend',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Đăng nhập, lớp học và dữ liệu được phân quyền cần Supabase URL/anon key và migration. Bạn vẫn có thể mở các chức năng học offline; tài khoản và dữ liệu lớp sẽ không khả dụng.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const HomeScreen(offlineMode: true),
                    ),
                  ),
                  child: const Text('Tiếp tục học offline'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
