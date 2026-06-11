// Senda — Repository: expone direcciones como modelos de dominio (Address).
import 'package:senda/data/models.dart';
import 'package:senda/data/services/address_service.dart';

class AddressRepository {
  final AddressService _service;
  AddressRepository(this._service);

  Future<List<Address>> list(String userId) async {
    final rows = await _service.list(userId);
    return rows.map(Address.fromRow).toList();
  }

  Future<Address> create({
    required String userId,
    required String label,
    required String reference,
    double? lat,
    double? lng,
    bool isDefault = false,
  }) async {
    final row = await _service.create(
      userId: userId,
      label: label,
      reference: reference,
      lat: lat,
      lng: lng,
      isDefault: isDefault,
    );
    return Address.fromRow(row);
  }

  Future<void> delete(String id) => _service.delete(id);

  Future<void> setDefault(String id) => _service.setDefault(id);
}
