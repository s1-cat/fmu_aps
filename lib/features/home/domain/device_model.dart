class DeviceModel {
  final String id;
  final String name;
  final String macAddress;
  final String? ipAddress;
  final double? latitude;
  final double? longitude;
  final DateTime timestamp;

  DeviceModel({
    required this.id,
    required this.name,
    required this.macAddress,
    this.ipAddress,
    this.latitude,
    this.longitude,
    required this.timestamp,
  });
}
