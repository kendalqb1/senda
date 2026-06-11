// Senda — Ajustes: apariencia (tema), notificaciones y "acerca de".
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/features/settings/settings_controller.dart';
import 'package:senda/theme/app_tokens.dart';
import 'package:senda/theme/app_theme.dart';
import 'package:senda/theme/app_typography.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.sp;
    final mode = ref.watch(themeModeProvider);
    final notifs = ref.watch(notificationsEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Space.s4),
          children: [
            _section(p, 'APARIENCIA'),
            _ThemeOption(
              label: 'Igual que el sistema',
              icon: Icons.brightness_auto_rounded,
              selected: mode == ThemeMode.system,
              onTap: () =>
                  ref.read(themeModeProvider.notifier).set(ThemeMode.system),
            ),
            _ThemeOption(
              label: 'Claro',
              icon: Icons.light_mode_outlined,
              selected: mode == ThemeMode.light,
              onTap: () =>
                  ref.read(themeModeProvider.notifier).set(ThemeMode.light),
            ),
            _ThemeOption(
              label: 'Oscuro',
              icon: Icons.dark_mode_outlined,
              selected: mode == ThemeMode.dark,
              onTap: () =>
                  ref.read(themeModeProvider.notifier).set(ThemeMode.dark),
            ),
            const SizedBox(height: Space.s6),
            _section(p, 'NOTIFICACIONES'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: notifs,
              activeThumbColor: p.primary,
              title: Text('Notificaciones push',
                  style: AppType.bodyL.copyWith(color: p.textPrimary)),
              subtitle: Text('Avisos del estado de tu pedido',
                  style: AppType.caption.copyWith(color: p.textMuted)),
              onChanged: (v) =>
                  ref.read(notificationsEnabledProvider.notifier).set(v),
            ),
            const SizedBox(height: Space.s6),
            _section(p, 'ACERCA DE'),
            _aboutRow(p, 'Versión', '0.1.0'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.description_outlined, color: p.textSecondary),
              title: Text('Términos y condiciones',
                  style: AppType.bodyL.copyWith(color: p.textPrimary)),
              trailing: Icon(Icons.chevron_right_rounded, color: p.textMuted),
              onTap: () {},
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading:
                  Icon(Icons.privacy_tip_outlined, color: p.textSecondary),
              title: Text('Política de privacidad',
                  style: AppType.bodyL.copyWith(color: p.textPrimary)),
              trailing: Icon(Icons.chevron_right_rounded, color: p.textMuted),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(SendaPalette p, String title) => Padding(
        padding: const EdgeInsets.only(bottom: Space.s2),
        child: Text(title, style: AppType.overline.copyWith(color: p.textMuted)),
      );

  Widget _aboutRow(SendaPalette p, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.s3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppType.bodyL.copyWith(color: p.textPrimary)),
            Text(value, style: AppType.body.copyWith(color: p.textMuted)),
          ],
        ),
      );
}

class _ThemeOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _ThemeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.sp;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: selected ? p.primary : p.textSecondary),
      title: Text(label,
          style: AppType.bodyL.copyWith(
              color: p.textPrimary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
      trailing: selected
          ? Icon(Icons.check_circle_rounded, color: p.primary)
          : Icon(Icons.circle_outlined, color: p.textMuted),
      onTap: onTap,
    );
  }
}
