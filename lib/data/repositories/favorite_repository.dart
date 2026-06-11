// Senda — Repository de favoritos.
import 'package:senda/data/services/favorite_service.dart';

class FavoriteRepository {
  final FavoriteService _service;
  FavoriteRepository(this._service);

  Future<List<String>> list(String userId) => _service.list(userId);

  Future<void> add(String userId, String restaurantId) =>
      _service.add(userId, restaurantId);

  Future<void> remove(String userId, String restaurantId) =>
      _service.remove(userId, restaurantId);
}
