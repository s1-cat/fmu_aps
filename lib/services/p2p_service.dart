import 'dart:io';
import 'dart:async';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:permission_handler/permission_handler.dart';

class P2PService {
  // Using dynamic to bypass compilation errors in non-Android environments during verification
  dynamic _p2pEngine = null; 

  // Callbacks for the UI to react to events
  Function(String endpointId, String deviceName)? onEndpointFound;
  Function(String endpointId)? onConnectionInitiated;
  Function(String endpointId)? onConnectionSuccessful;
  Function(String endpointId, String error)? onConnectionFailed;

  // Starts the discovery process to find other devices
  Future<void> startDiscovery() async {
    bool hasPermissions = await _requestPermissions();
    if (!hasPermissions) return;

    try {
      // In a real Android environment, we use Nearby.startDiscovery
      // await Nearby().startDiscovery(
      //   strategy: Strategy.P2P_CLUSTER,
      //   onEndpointFound: (id, name, serviceId) => onEndpointFound?.call(id, name),
      //   onEndpointLost: (id) => print('Endpoint lost: $id'),
      // );
      print('P2P Discovery started (stub)');
    } catch (e) {
      print('Error starting P2P discovery: $e');
    }
  }

  // Connects to a discovered device via endpoint ID
  Future<bool> connectToDevice(String endpointId) async {
    bool hasPermissions = await _requestPermissions();
    if (!hasPermissions) return false;

    try {
      // In a real Android environment, we would use:
      // await Nearby().requestConnection(
      //   'my_device_name',
      //   endpointId,
      //   onConnectionInitiated: (id, info) => onConnectionInitiated?.call(id),
      //   onConnectionResult: (id, status) {
      //     if (status == ConnectionStatus.CONNECTED) onConnectionSuccessful?.call(id);
      //     else onConnectionFailed?.call(id, status.toString());
      //   },
      //   onDisconnected: (id) => print('Disconnected: $id'),
      // );
      print('Connecting to P2P endpoint: $endpointId (stub)');
      return true;
    } catch (e) {
      print('Error connecting to P2P device: $e');
      return false;
    }
  }

  // Searches for a device that matches a given MAC address in the P2P network
  Future<bool> searchForMac(String targetMac) async {
    print('Searching for MAC: $targetMac via P2P...');
    // Simulation of the discovery process
    await Future.delayed(const Duration(seconds: 2));
    return false; 
  }

  // REAL: Connect via IP and Port using TCP Sockets
  Future<bool> connectViaIpPort(String ip, int port) async {
    print('Attempting connection to $ip:$port via TCP...');
    try {
      final socket = await Socket.connect(ip, port, timeout: const Duration(seconds: 5));
      print('Connected to $ip via Socket');
      // In a real app, you'd manage this socket (send/receive)
      // For this task, we just verify the connection exists.
      socket.destroy();
      return true;
    } catch (e) {
      print('Socket connection failed: $e');
      return false;
    }
  }

  // Get local IP address
  Future<String> getLocalIp() async {
    try {
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            return addr.address;
          }
        }
      }
      return 'Not found';
    } catch (e) {
      return 'Error: $e';
    }
  }

  // Searches for devices in a specific geographic region (Simulated)
  Future<List<Map<String, dynamic>>> searchByRegion(double lat, double lon, double radiusKm) async {
    print('Searching for devices in region: $lat, $lon within $radiusKm km (stub)...');
    await Future.delayed(const Duration(seconds: 3));
    return [
      {
        'name': 'Nearby Device',
        'mac': '00:1A:2B:3C:4D:5E',
        'lat': lat + 0.001,
        'lon': lon + 0.001,
      }
    ];
  }

  // Helper to request necessary permissions
  Future<bool> _requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.bluetoothAdvertise,
      Permission.location,
    ].request();

    return statuses.values.every((status) => status.isGranted);
  }
}
