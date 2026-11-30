import 'dart:async';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import '../../features/home/domain/device_model.dart';

class WifiService {
  final StreamController<double> _progressController = StreamController<double>.broadcast();
  Stream<double> get progressStream => _progressController.stream;

  /// Ports used for the initial "Is Alive?" probe (fast TCP ping).
  static const List<int> _vitalPorts = [22, 53, 80, 443, 445, 135];

  /// Expanded list of common ports for a deeper scan once a host is found alive.
  static const List<int> _commonPorts = [
    21, 22, 23, 25, 53, 80, 110, 135, 139, 443, 445, 5555, 8080, 8443, 3389, 5900,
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
    3389: 'RDP',
    5900: 'VNC',
  };

  void dispose() {
    _progressController.close();
  }

  /// Performs a quick TCP probe on vital ports to see if a host is responsive.
  /// This acts as a lightweight alternative to ICMP (Ping).
  Future<bool> _isHostAlive(String host) async {
    for (final port in _vitalPorts) {
      try {
        final socket = await Socket.connect(host, port, timeout: const Duration(milliseconds: 200));
        socket.destroy();
        return true;
      } on SocketException {
        continue;
      } catch (e) {
        continue;
      }
    }
    return false;
  }

  /// Scans a single host: first probes if alive, then performs a deep port scan.
  Future<DeviceModel?> _scanSingleHost(String host, Position? position) async {
    // 1. Fast Probe
    final isAlive = await _isHostAlive(host);
    if (!isAlive) return null;

    // 2. Deep Scan
    final Map<int, String> openPortsOnHost = {};
    for (final port in _commonPorts) {
      try {
        final socket = await Socket.connect(host, port, timeout: const Duration(milliseconds: 150));
        socket.destroy();
        openPortsOnHost[port] = _portToService[port] ?? 'Unknown';
      } on SocketException {
        // Port closed
      } catch (e) {
        // Other error
      }
    }

    if (openPortsOnHost.isEmpty) return null;

    final serviceList = openPortsOnHost.values.join(', ');
    return DeviceModel(
      id: 'wifi_${host.replaceAll('.', '_')}',
      name: 'Device ($serviceList)',
      macAddress: 'Unknown (Android Privacy)',
      ipAddress: host,
      latitude: position?.latitude,
      longitude: position?.longitude,
      timestamp: DateTime.now(),
    );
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

      print('Advanced Scan starting on subnet: $subnet.0/24');

      // Generate all host IPs
      final List<String> allHosts = List.generate(254, (i) => '$subnet.${i + 1}');
      final int totalHosts = allHosts.length;
      int completedHosts = 0;

      // Parallel Scan using Chunks to avoid overwhelming the OS/Network
      const int chunkSize = 30; 
      for (int i = 0; i < allHosts.length; i += chunkSize) {
        final int end = (i + chunkSize < allHosts.length) ? i + chunkSize : allHosts.length;
        final List<String> chunk = allHosts.sublist(i, end);

        // Run chunk in parallel
        final results = await Future.wait(
          chunk.map((host) => _scanSingleHost(host, position)),
        );

        // Collect non-null results
        for (final device in results) {
          if (device != null) {
            discoveredDevices.add(device);
          }
        }

        completedHosts += chunk.length;
        _progressController.add(completedHosts / totalHosts);
      }
    } catch (e) {
      print('Error during advanced scan: $e');
    } finally {
      _progressController.add(1.0);
    }

    return discoveredDevices;
  }
}
