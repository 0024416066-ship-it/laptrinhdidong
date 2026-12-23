import 'package:material_ui/material_ui.dart';

import '../services/user_service.dart';

class AccountScreens extends StatefulWidget {
  const AccountScreens({super.key});
  @override
  State<AccountScreens> createState() => _AccountScreensState();
}

class _AccountScreensState extends State<AccountScreens> {
  bool registering = false;
  void toggle() => setState(() => registering = !registering);
  @override
  Widget build(BuildContext context) => registering
      ? RegisterScreen(toggle: toggle)
      : LoginScreen(toggle: toggle);
}

class LoginScreen extends StatelessWidget {
  final VoidCallback toggle;
  const LoginScreen({super.key, required this.toggle});
  @override
  Widget build(BuildContext context) => AccountForm(toggle: toggle);
}

class RegisterScreen extends StatelessWidget {
  final VoidCallback toggle;
  const RegisterScreen({super.key, required this.toggle});
  @override
  Widget build(BuildContext context) =>
      AccountForm(register: true, toggle: toggle);
}

class AccountForm extends StatefulWidget {
  final bool register;
  final VoidCallback toggle;
  const AccountForm({required this.toggle, super.key, this.register = false});
  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<AccountForm> {
  final key = GlobalKey<FormState>();
  final service = UserService();
  String name = '', phone = '', email = '', password = '';
  bool busy = false;

  Future<void> submit({bool reset = false}) async {
    if (busy) return;
    if (reset) {
      if (!email.contains('@')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nhập email để đặt lại mật khẩu.')),
        );
        return;
      }
    } else if (!key.currentState!.validate()) {
      return;
    }
    setState(() => busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (reset) {
        await service.resetPassword(email);
        messenger.showSnackBar(
          const SnackBar(content: Text('Kiểm tra email để đặt lại mật khẩu.')),
        );
      } else if (widget.register) {
        await service.register(email, password, name, phone);
      } else {
        await service.signIn(email, password);
      }
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(messageFor(e)),
          backgroundColor: Colors.red.shade800,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final signup = widget.register;
    final title = signup ? 'Đăng ký' : 'Đăng nhập';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: key,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: CircleAvatar(
                        radius: 30,
                        child: Icon(Icons.people_outline, size: 34),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (signup) ...[
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'Họ tên'),
                        maxLength: 80,
                        onChanged: (v) => name = v.trim(),
                        validator: (v) => name.isEmpty ? 'Nhập họ tên' : null,
                      ),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Số điện thoại',
                        ),
                        keyboardType: TextInputType.phone,
                        onChanged: (v) => phone = v.trim(),
                        validator: (v) => validPhone(phone),
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      key: const ValueKey('email'),
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (v) => email = v.trim(),
                      validator: (v) =>
                          email.contains('@') ? null : 'Nhập email hợp lệ',
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('pass'),
                      decoration: const InputDecoration(
                        labelText: 'Mật khẩu',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      obscureText: true,
                      onChanged: (v) => password = v,
                      validator: (v) => password.length < 6
                          ? 'Mật khẩu cần ít nhất 6 ký tự'
                          : null,
                    ),
                    if (!signup)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: busy ? null : () => submit(reset: true),
                          child: const Text('Quên mật khẩu?'),
                        ),
                      ),
                    const SizedBox(height: 16),
                    if (busy)
                      const Center(child: CircularProgressIndicator())
                    else ...[
                      FilledButton(onPressed: submit, child: Text(title)),
                      TextButton(
                        onPressed: widget.toggle,
                        child: Text(
                          signup
                              ? 'Đã có tài khoản? Đăng nhập'
                              : 'Tạo tài khoản',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
