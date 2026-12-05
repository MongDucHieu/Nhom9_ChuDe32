import 'package:bilingual_quiz_app/data/datasources/local_store.dart';
import 'package:bilingual_quiz_app/core/result.dart';
import 'package:material_ui/material_ui.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';

class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  String _role = 'student';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await const LocalStore().loadRole();
    if (!mounted) return;
    setState(() {
      _role = result.valueOrNull ?? 'student';
      _loading = false;
    });
  }

  Future<void> _save(String role) async {
    await const LocalStore().saveRole(role);
    if (!mounted) return;
    setState(() => _role = role);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vai trò')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                const Text(
                  'Chọn vai trò để điều hướng đúng chức năng.',
                  style: TextStyle(color: AppColors.inkMuted),
                ),
                const SizedBox(height: 12),
                RadioGroup<String>(
                  groupValue: _role,
                  onChanged: (value) {
                    if (value != null) _save(value);
                  },
                  child: const Column(
                    children: [
                      RadioListTile<String>(
                        value: 'student',
                        title: Text('Sinh viên'),
                      ),
                      RadioListTile<String>(
                        value: 'teacher',
                        title: Text('Giáo viên'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
