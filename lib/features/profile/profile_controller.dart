// Senda — Providers del profile (lee desde la tabla public.profiles).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/data/repositories/profile_repository.dart';
import 'package:senda/data/services/profile_service.dart';
import 'package:senda/domain/models/app_user.dart';
import 'package:senda/features/auth/auth_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _supabaseClientProvider =
    Provider<SupabaseClient>((ref) => Supabase.instance.client);

final profileServiceProvider = Provider<ProfileService>(
    (ref) => ProfileService(ref.watch(_supabaseClientProvider)));

final profileRepositoryProvider = Provider<ProfileRepository>(
    (ref) => ProfileRepository(ref.watch(profileServiceProvider)));

/// Profile del usuario logueado, leído desde la tabla (refresca con la sesión).
final profileProvider = FutureProvider<AppUser?>((ref) async {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) return null;
  return ref.watch(profileRepositoryProvider).fetch(user.id);
});
