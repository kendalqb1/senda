// Senda — Caché local del catálogo en SharedPreferences (con sello de tiempo).
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Resultado de leer el caché: las filas crudas + si están "viejas" (pasó el TTL).
typedef CachedList = ({List<Map<String, dynamic>> rows, bool stale});
typedef CachedMap = ({Map<String, dynamic> map, bool stale});

class CatalogCache {
  final SharedPreferences _prefs;
  CatalogCache(this._prefs);

  // Pasado este tiempo, se refresca en segundo plano (igual se muestra el caché).
  static const _ttl = Duration(minutes: 15);

  CachedList? readList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    final m = jsonDecode(raw) as Map<String, dynamic>;
    final rows = (m['rows'] as List).cast<Map<String, dynamic>>();
    return (rows: rows, stale: _isStale(m['ts'] as num?));
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> rows) =>
      _prefs.setString(
          key,
          jsonEncode({
            'ts': DateTime.now().millisecondsSinceEpoch,
            'rows': rows,
          }));

  CachedMap? readMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    final m = jsonDecode(raw) as Map<String, dynamic>;
    return (
      map: (m['data'] as Map).cast<String, dynamic>(),
      stale: _isStale(m['ts'] as num?)
    );
  }

  Future<void> writeMap(String key, Map<String, dynamic> data) =>
      _prefs.setString(
          key,
          jsonEncode({
            'ts': DateTime.now().millisecondsSinceEpoch,
            'data': data,
          }));

  bool _isStale(num? ts) {
    if (ts == null) return true;
    final saved = DateTime.fromMillisecondsSinceEpoch(ts.toInt());
    return DateTime.now().difference(saved) > _ttl;
  }
}
