import 'package:drift/drift.dart';
import '../../../core/database.dart';
import '../domain/device_model.dart';

class DeviceRepository {
  final AppDatabase database;

  DeviceRepository(this.database);

  Future<void> insertDevice(DeviceModel device) async {
    await database.into(database.devices).insert(
      DevicesCompanion(
        id: Value(device.id),
        name: Value(device.name),
        macAddress: Value(device.macAddress),
        ipAddress: Value(device.ipAddress),
        latitude: Value(device.latitude),
        longitude: Value(device.longitude),
        timestamp: Value(device.timestamp),
      ),
      mode: InsertMode.insertOrReplace,
    );
  }

  Future<List<DeviceModel>> getAllDevices() async {
    final rows = await database.select(database.devices).get();
    return rows.map((row) {
      return DeviceModel(
        id: row.id,
        name: row.name,
        macAddress: row.macAddress,
        ipAddress: row.ipAddress,
        latitude: row.latitude,
        longitude: row.longitude,
        timestamp: row.timestamp,
      );
    }).toList();
  }

  Future<DeviceModel?> getDeviceByMac(String mac) async {
    final query = database.select(database.devices)..where((t) => t.macAddress.equals(mac));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return DeviceModel(
      id: row.id,
      name: row.name,
      macAddress: row.macAddress,
      ipAddress: row.ipAddress,
      latitude: row.latitude,
      longitude: row.longitude,
      timestamp: row.timestamp,
    );
  }
}
