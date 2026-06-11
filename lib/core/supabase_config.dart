// Senda — Credenciales de Supabase (clave PUBLISHABLE — segura para el cliente).
//
// IMPORTANTE: NUNCA pongas acá la "service_role" ni una "secret key" (sb_secret_...):
//    dan acceso de administrador y bypasean RLS. Solo van en un servidor.
//
// CÓMO OBTENER LA PUBLISHABLE KEY:
//   1. supabase.com → tu proyecto.
//   2. Project Settings → API Keys.
//   3. Copiá "Project URL" y la "Publishable key" (empieza con sb_publishable_...).
//      (Si tu proyecto es viejo y solo ves "anon public", esa también sirve como
//       publishable; la service_role NO.)
//   4. (Para probar rápido) Authentication → Providers → Email:
//      desactivá "Confirm email" para que el registro inicie sesión al instante.
//
// Podés sobreescribir por línea de comando sin tocar este archivo:
//   flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://hibnhgsietcbibaxmepm.supabase.co',
  );

  /// Clave publishable (cliente). Reemplazá por la tuya (sb_publishable_...).
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_KOSTqXnngUVz1TL0msn_iw_xm9OqBJd',
  );

  /// true cuando ya pegaste credenciales reales.
  static bool get isConfigured =>
      !url.contains('TU-PROYECTO') &&
      publishableKey.isNotEmpty &&
      !publishableKey.endsWith('TU_CLAVE');
}
