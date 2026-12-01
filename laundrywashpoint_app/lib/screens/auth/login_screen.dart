import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_link_text.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _remember = false;

  @override
  void dispose() {
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final err = await context.read<AppState>().login(_id.text, _pw.text);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    Navigator.pushReplacementNamed(context, AppRoutes.shell);
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masuk ke Fudtry',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Selamat datang kembali di Fudtry Laundry.',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Email',
              hint: 'Masukkan email',
              controller: _id,
              icon: Icons.mail_outline,
              validator: _required,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Password',
              hint: 'Masukkan password',
              controller: _pw,
              isPassword: true,
              icon: Icons.lock_outline,
              validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Checkbox(
                  value: _remember,
                  activeColor: AppColors.navy,
                  onChanged: (v) => setState(() => _remember = v ?? false),
                ),
                const Text('Ingat saya',
                    style: TextStyle(fontSize: 13, color: AppColors.muted)),
              ],
            ),
            const SizedBox(height: 8),
            PrimaryButton(label: 'Masuk', onPressed: _submit),
            const SizedBox(height: 16),
            AuthLinkText(
              prefix: 'Belum punya akun?',
              action: 'Daftar',
              onTap: () => Navigator.pushNamed(context, AppRoutes.register),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Akun demo: pelanggan1 / password',
                style: TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
