import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/sub_scaffold.dart';
import 'profile_header_card.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _address;
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();

  @override
  void initState() {
    super.initState();
    final u = context.read<AppState>().user!;
    _name = TextEditingController(text: u.name);
    _phone = TextEditingController(text: u.phone);
    _email = TextEditingController(text: u.email);
    _address = TextEditingController(text: u.address);
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _address, _pw, _pw2]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final err = await context.read<AppState>().updateProfile(
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
          address: _address.text.trim(),
          password: _pw.text,
          passwordConfirmation: _pw2.text,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(err ?? 'Profil berhasil diperbarui')),
    );
    if (err == null) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SubScaffold(
      title: 'Profil',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ProfileHeaderCard(),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Update Profil',
                    style: TextStyle(fontSize: 20, color: AppColors.text),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Perbarui data akunmu.',
                    style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                  const SizedBox(height: 18),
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
                      if (!v.contains('@') || !v.contains('.')) {
                        return 'Email tidak valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Password',
                    hint: 'Kosongkan jika tidak diganti',
                    controller: _pw,
                    isPassword: true,
                    validator: (v) => (v != null && v.isNotEmpty && v.length < 6)
                        ? 'Minimal 6 karakter'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Konfirmasi Password',
                    controller: _pw2,
                    isPassword: true,
                    validator: (v) => v != _pw.text ? 'Password tidak sama' : null,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Alamat',
                    controller: _address,
                    maxLines: 3,
                    validator: _required,
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(label: 'Update', onPressed: _submit),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
