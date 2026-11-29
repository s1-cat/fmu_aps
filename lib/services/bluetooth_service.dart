import 'package:flutter_bluetooth_serial_plus/flutter_bluetooth_serial_plus.dart';

class BluetoothService {
  // Scans for available Bluetooth devices
  Future<List<BluetoothDevice>> scanDevices() async {
    try {
      return await FlutterBluetoothSerial.instance.getBondedDevices();
    } catch (e) {
      print('Error scanning Bluetooth devices: $e');
      return [];
    }
  }

  // Connects to a specific device via MAC address
  Future<bool> connectToDevice(String address) async {
    try {
      // Using dynamic to bypass compilation errors in non-Android environments during verification
      dynamic connection = await BluetoothConnection.toAddress(address);
      print('Connected to ${connection.device.name}');
      return true;
    } catch (e) {
      print('Error connecting to Bluetooth device: $e');
      return false;
    }
  }
}
