// Senda — Repository: expone el profile como modelo de dominio (AppUser).
import 'package:senda/data/services/profile_service.dart';
import 'package:senda/domain/models/app_user.dart';

class ProfileRepository {
  final ProfileService _service;
  ProfileRepository(this._service);

  Future<AppUser?> fetch(String id) async {
    final row = await _service.fetch(id);
    return row == null ? null : AppUser.fromRow(row);
  }

  Future<void> update({
    required String id,
    required String fullName,
    required String cedula,
    required String phone,
  }) =>
      _service.update(id, fullName: fullName, cedula: cedula, phone: phone);
}
