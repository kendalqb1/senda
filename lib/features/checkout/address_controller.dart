// Senda — Providers de direcciones (tabla public.addresses).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:senda/data/models.dart';
import 'package:senda/data/repositories/address_repository.dart';
import 'package:senda/data/services/address_service.dart';
import 'package:senda/features/auth/auth_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _supabaseClientProvider =
    Provider<SupabaseClient>((ref) => Supabase.instance.client);

final addressServiceProvider = Provider<AddressService>(
    (ref) => AddressService(ref.watch(_supabaseClientProvider)));

final addressRepositoryProvider = Provider<AddressRepository>(
    (ref) => AddressRepository(ref.watch(addressServiceProvider)));

/// Direcciones del usuario logueado (refresca con la sesión).
final addressesProvider = FutureProvider<List<Address>>((ref) async {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) return const [];
  return ref.watch(addressRepositoryProvider).list(user.id);
});
