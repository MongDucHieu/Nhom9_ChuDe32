import 'package:bilingual_quiz_app/core/result.dart';
import 'package:bilingual_quiz_app/data/models/user_profile.dart';
import 'package:bilingual_quiz_app/data/repositories/account_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:bilingual_quiz_app/ui/theme/tokens.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.repository});
  final AccountRepository repository;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _error;
  String? _message;
  UserRole _role = UserRole.student;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return 'Nhập $label.';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    final Result<dynamic> response;
    if (_register) {
      response = await widget.repository.signUp(
        email: _email.text,
        password: _password.text,
        displayName: _name.text,
        role: _role,
      );
    } else {
      response = await widget.repository.signIn(_email.text, _password.text);
    }
    if (!mounted) return;
    response.when(
      ok: (_) {
        if (_register && widget.repository.currentUserId == null) {
          setState(() {
            _busy = false;
            _message = 'Tài khoản đã tạo. Kiểm tra email để xác nhận, sau đó đăng nhập.';
          });
        } else {
          setState(() => _busy = false);
        }
      },
      err: (error) => setState(() {
        _busy = false;
        _error = error.message;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppStyles.maxContentWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.school_rounded,
                    size: 52,
                    color: AppColors.accent,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _register ? 'Tạo tài khoản' : 'Đăng nhập',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_register) ...[
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(labelText: 'Họ và tên'),
                      validator: (value) => _required(value, 'họ tên'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<UserRole>(
                      initialValue: _role,
                      decoration: const InputDecoration(labelText: 'Vai trò'),
                      items: const [
                        DropdownMenuItem(
                          value: UserRole.student,
                          child: Text('Học sinh'),
                        ),
                        DropdownMenuItem(
                          value: UserRole.teacher,
                          child: Text('Giáo viên'),
                        ),
                      ],
                      onChanged: _busy
                          ? null
                          : (value) => setState(
                              () => _role = value ?? UserRole.student,
                            ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (value) {
                      final required = _required(value, 'email');
                      if (required != null) return required;
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(value!.trim())) {
                        return 'Email chưa đúng định dạng.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Mật khẩu'),
                    validator: (value) {
                      final required = _required(value, 'mật khẩu');
                      if (required != null) return required;
                      if (_register && value!.length < 8) {
                        return 'Mật khẩu cần ít nhất 8 ký tự.';
                      }
                      return null;
                    },
                  ),
                  if (_register) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _confirm,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Nhập lại mật khẩu',
                      ),
                      validator: (value) => value != _password.text
                          ? 'Mật khẩu nhập lại không khớp.'
                          : null,
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  ],
                  if (_message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _message!,
                      style: const TextStyle(color: AppColors.success),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_register ? 'Đăng ký' : 'Đăng nhập'),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _register = !_register;
                            _error = null;
                            _message = null;
                          }),
                    child: Text(
                      _register
                          ? 'Đã có tài khoản? Đăng nhập'
                          : 'Chưa có tài khoản? Đăng ký',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Mật khẩu được xác thực và lưu bởi Supabase Auth; ứng dụng không lưu mật khẩu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
