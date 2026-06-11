// Senda — Datos locales que no son catálogo.
// El catálogo (restaurantes, categorías, menú) ahora vive en Supabase.
abstract final class Mock {
  /// Zonas de cobertura (selector del Home). A futuro puede ser una tabla.
  static const zones = ['San Marcos', 'Santa María', 'San Pablo', 'San Lorenzo'];
}
