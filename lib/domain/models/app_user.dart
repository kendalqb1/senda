// Senda — Modelo de dominio del usuario (limpio, desacoplado de Supabase).
import 'package:supabase_flutter/supabase_flutter.dart';

class AppUser {
  final String id;
  final String email;
  final String name;
  final String cedula;
  final String phone;

  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    required this.cedula,
    this.phone = '',
  });

  /// Transforma el User crudo de Supabase (auth) en el modelo de dominio.
  factory AppUser.fromSupabase(User u) => AppUser(
        id: u.id,
        email: u.email ?? '',
        name: (u.userMetadata?['full_name'] as String?)?.trim() ?? '',
        cedula: (u.userMetadata?['cedula'] as String?)?.trim() ?? '',
        phone: (u.userMetadata?['phone'] as String?)?.trim() ?? '',
      );

  /// Transforma una fila de la tabla public.profiles.
  factory AppUser.fromRow(Map<String, dynamic> r) => AppUser(
        id: r['id'] as String,
        email: (r['email'] as String?)?.trim() ?? '',
        name: (r['full_name'] as String?)?.trim() ?? '',
        cedula: (r['cedula'] as String?)?.trim() ?? '',
        phone: (r['phone'] as String?)?.trim() ?? '',
      );

  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts[1][0]).toUpperCase();
  }
}
