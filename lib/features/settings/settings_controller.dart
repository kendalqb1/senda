// Senda — Preferencias de la app (tema, notificaciones) persistidas localmente.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/core/prefs.dart';

class ThemeModeController extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return switch (prefs.getString(_key)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  void set(ThemeMode m) {
    state = m;
    ref.read(sharedPreferencesProvider).setString(_key, m.name);
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

class NotificationsController extends Notifier<bool> {
  static const _key = 'notifications_enabled';

  @override
  bool build() =>
      ref.read(sharedPreferencesProvider).getBool(_key) ?? true;

  void set(bool v) {
    state = v;
    ref.read(sharedPreferencesProvider).setBool(_key, v);
  }
}

final notificationsEnabledProvider =
    NotifierProvider<NotificationsController, bool>(NotificationsController.new);
