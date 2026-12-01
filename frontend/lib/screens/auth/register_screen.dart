import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_link_text.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  final _address = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _pw, _pw2, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final err = await context.read<AppState>().register(
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
          password: _pw.text,
          address: _address.text.trim(),
        );
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.shell, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daftar Pelanggan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Lengkapi data akunmu untuk mulai memesan.',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Nama Lengkap',
              controller: _name,
              validator: _required,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'No. HP',
              controller: _phone,
              keyboardType: TextInputType.phone,
              validator: _required,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Email',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                if (!v.contains('@') || !v.contains('.')) return 'Email tidak valid';
                return null;
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Password',
              controller: _pw,
              isPassword: true,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Wajib diisi';
                if (v.length < 6) return 'Minimal 6 karakter';
                return null;
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Konfirmasi Password',
              controller: _pw2,
              isPassword: true,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Wajib diisi';
                if (v != _pw.text) return 'Password tidak sama';
                return null;
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Alamat',
              controller: _address,
              maxLines: 3,
              validator: _required,
            ),
            const SizedBox(height: 22),
            PrimaryButton(label: 'Daftar', onPressed: _submit),
            const SizedBox(height: 16),
            AuthLinkText(
              prefix: 'Sudah punya akun?',
              action: 'Masuk',
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
