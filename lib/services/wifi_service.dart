import 'dart:async';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import '../../features/home/domain/device_model.dart';

class WifiService {
  final StreamController<double> _progressController = StreamController<double>.broadcast();
  Stream<double> get progressStream => _progressController.stream;

  static const List<int> _commonPorts = [
    21, 22, 23, 25, 53, 80, 110, 135, 139, 443, 445, 5555, 8080, 8443,
  ];

  static const Map<int, String> _portToService = {
    21: 'FTP',
    22: 'SSH',
    23: 'Telnet',
    25: 'SMTP',
    53: 'DNS',
    80: 'HTTP',
    110: 'POP3',
    135: 'RPC',
    139: 'NetBIOS',
    443: 'HTTPS',
    445: 'SMB',
    5555: 'ADB',
    8080: 'HTTP-Alt',
    8443: 'HTTPS-Alt',
  };

  void dispose() {
    _progressController.close();
  }

  Future<List<DeviceModel>> scanNetwork() async {
    List<DeviceModel> discoveredDevices = [];
    _progressController.add(0.0);

    try {
      await [Permission.location, Permission.bluetooth].request();

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
        );
      } catch (e) {
        print('Error getting location: $e');
      }

      String? localIp;
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            localIp = addr.address;
            break;
          }
        }
        if (localIp != null) break;
      }

      if (localIp == null) return [];

      final parts = localIp.split('.');
      if (parts.length != 4) return [];
      final subnet = '${parts[0]}.${parts[1]}.${parts[2]}';

      print('Nmap-style scan starting on subnet: $subnet.0/24');

      int totalHosts = 254;
      int currentHostIndex = 0;

      for (int i = 1; i < 255; i++) {
        final host = '$subnet.$i';
        final Map<int, String> openPortsOnHost = {};

        for (final port in _commonPorts) {
          try {
            final socket = await Socket.connect(host, port, timeout: const Duration(milliseconds: 150));
            socket.destroy();
            openPortsOnHost[port] = _portToService[port] ?? 'Unknown';
          } on SocketException {
          } catch (e) {
          }
        }

        if (openPortsOnHost.isNotEmpty) {
          final serviceList = openPortsOnHost.values.join(', ');
          discoveredDevices.add(DeviceModel(
            id: 'wifi_${host.replaceAll('.', '_')}',
            name: 'Device ($serviceList)',
            macAddress: 'Unknown (Android Privacy)',
            ipAddress: host,
            latitude: position?.latitude,
            longitude: position?.longitude,
            timestamp: DateTime.now(),
          ));
        }

        currentHostIndex++;
        _progressController.add(currentHostIndex / totalHosts);
      }
    } catch (e) {
      print('Error during scan: $e');
    } finally {
      _progressController.add(1.0);
    }

    return discoveredDevices;
  }
}
