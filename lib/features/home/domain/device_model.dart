class DeviceModel {
  final String id;
  final String name;
  final String macAddress;
  final String ipAddress;
  final DateTime timestamp;

  DeviceModel({
    required this.id,
    required this.name,
    required this.macAddress,
    required this.ipAddress,
    required this.timestamp,
  });
}
