import 'package:flutter_p2p_engine/flutter_p2p_engine.dart';

class P2PService {
  final FlutterP2PEngine _p2pEngine = FlutterP2PEngine();

  // Starts the discovery process to find other devices
  Future<void> startDiscovery() async {
    try {
      await _p2pEngine.startDiscovery();
    } catch (e) {
      print('Error starting P2P discovery: $e');
    }
  }

  // Connects to a discovered device via MAC address
  Future<void> connectToDevice(String macAddress) async {
    try {
      await _p2pEngine.connect(macAddress);
    } catch (e) {
      print('Error connecting to P2P device: $e');
    }
  }
}
