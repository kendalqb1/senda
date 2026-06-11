// Senda — Editar perfil: nombre, teléfono y cédula. Guarda en public.profiles.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/features/auth/auth_controller.dart';
import 'package:senda/features/auth/auth_widgets.dart';
import 'package:senda/features/profile/profile_controller.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';
import 'package:senda/widgets/senda_button.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});
  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _cedula;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(profileProvider).asData?.value ??
        ref.read(authStateProvider).asData?.value;
    _name = TextEditingController(text: user?.name ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
    _cedula = TextEditingController(text: user?.cedula ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _cedula.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authStateProvider).asData?.value;
    if (user == null) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await ref.read(profileRepositoryProvider).update(
            id: user.id,
            fullName: _name.text.trim(),
            cedula: _cedula.text.trim(),
            phone: _phone.text.trim(),
          );
      ref.invalidate(profileProvider); // refresca el perfil con lo guardado
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil actualizado')));
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No pudimos guardar. Intentá de nuevo.')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    final email = ref.watch(authStateProvider).asData?.value?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Editar perfil')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
              Space.s6, Space.s4, Space.s6, Space.s8),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthTextField(
                  controller: _name,
                  label: 'Nombre completo',
                  hint: 'Tu nombre',
                  icon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.name,
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'Ingresá tu nombre'
                      : null,
                ),
                AuthTextField(
                  controller: _phone,
                  label: 'Teléfono',
                  hint: '8888 8888',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) {
                    final d = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                    return d.length < 8 ? 'Teléfono inválido (8 dígitos)' : null;
                  },
                ),
                AuthTextField(
                  controller: _cedula,
                  label: 'Cédula',
                  hint: '1 2345 6789',
                  icon: Icons.badge_outlined,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  validator: (v) {
                    final d = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                    return d.length < 9 ? 'Cédula inválida (9 dígitos)' : null;
                  },
                ),
                // Correo: de solo lectura (cambiarlo requiere re-verificación).
                Text('CORREO',
                    style: AppType.overline.copyWith(color: p.textMuted)),
                const SizedBox(height: Space.s2),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: Space.s4, vertical: Space.s3),
                  decoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: Radii.brMd,
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.mail_outline_rounded,
                          size: 20, color: p.textMuted),
                      const SizedBox(width: Space.s3),
                      Expanded(
                        child: Text(email,
                            style: AppType.bodyL
                                .copyWith(color: p.textSecondary)),
                      ),
                      Icon(Icons.lock_outline_rounded,
                          size: 16, color: p.textMuted),
                    ],
                  ),
                ),
                const SizedBox(height: Space.s8),
                SendaButton('Guardar cambios',
                    loading: _saving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
