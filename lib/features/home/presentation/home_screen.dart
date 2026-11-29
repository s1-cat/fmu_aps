import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/database.dart';
import '../../../services/bluetooth_service.dart';
import '../../../services/p2p_service.dart';
import '../../../services/wifi_service.dart';
import '../data/device_repository.dart';
import '../domain/device_model.dart';

class HomeScreen extends StatefulWidget {
  final DeviceRepository repository;
  final AppDatabase database;

  const HomeScreen({
    super.key, 
    required this.repository,
    required this.database,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<DeviceModel> devices = [];
  final WifiService _wifiService = WifiService();
  final BluetoothService _bluetoothService = BluetoothService();
  final P2PService _p2pService = P2PService();

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    final fetchedDevices = await widget.repository.getAllDevices();
    setState(() {
      devices = fetchedDevices;
    });
  }

  Future<void> _handleWifiScan() async {
    final mac = await _wifiService.getMacAddress();
    if (mac != null) {
      final newDevice = DeviceModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'Wi-Fi Device',
        macAddress: mac,
        ipAddress: 'Unknown',
        timestamp: DateTime.now(),
      );
      await widget.repository.insertDevice(newDevice);
      _loadDevices();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wi-Fi Device scanned and saved')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to get MAC address')),
      );
    }
  }

  Future<void> _handleBluetoothScan() async {
    final bluetoothDevices = await _bluetoothService.scanDevices();
    if (bluetoothDevices.isNotEmpty) {
      final first = bluetoothDevices.first;
      final newDevice = DeviceModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: first.name ?? 'Unknown Device',
        macAddress: first.address,
        ipAddress: 'N/A',
        timestamp: DateTime.now(),
      );
      await widget.repository.insertDevice(newDevice);
      _loadDevices();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved ${first.name}')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No Bluetooth devices found')),
      );
    }
  }

  Future<void> _handleP2PDiscovery() async {
    await _p2pService.startDiscovery();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('P2P Discovery started')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanned Devices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDevices,
          ),
        ],
      ),
      body: devices.isEmpty
          ? const Center(child: Text('No devices scanned yet.'))
          : ListView.builder(
              itemCount: devices.length,
              itemBuilder: (context, index) {
                final device = devices[index];
                return ListTile(
                  leading: const Icon(Icons.devices),
                  title: Text(device.name),
                  subtitle: Text('${device.macAddress} • ${device.ipAddress}'),
                  trailing: Text(DateFormat('HH:mm').format(device.timestamp)),
                );
              },
            ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.wifi),
              onPressed: _handleWifiScan,
              tooltip: 'Scan Wi-Fi',
            ),
            IconButton(
              icon: const Icon(Icons.bluetooth),
              onPressed: _handleBluetoothScan,
              tooltip: 'Scan Bluetooth',
            ),
            IconButton(
              icon: const Icon(Icons.router),
              onPressed: _handleP2PDiscovery,
              tooltip: 'P2P Discovery',
            ),
          ],
        ),
      ),
    );
  }
}
