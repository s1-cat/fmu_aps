import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/database.dart';
import '../../../services/bluetooth_service.dart';
import '../../../services/p2p_service.dart';
import '../../../services/wifi_service.dart';
import '../data/device_repository.dart';
import '../domain/device_model.dart';
import 'wifi_scan_loading_dialog.dart';
import 'p2p_connection_screen.dart';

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
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _wifiService.dispose();
    super.dispose();
  }

  Future<void> _loadDevices() async {
    final fetchedDevices = await widget.repository.getAllDevices();
    if (!mounted) return;
    setState(() {
      devices = fetchedDevices;
    });
  }

  Future<void> _handleSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    final localDevice = await widget.repository.getDeviceByMac(query);
    if (!mounted) return;
    if (localDevice != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Found locally: ${localDevice.name} (${localDevice.macAddress})')),
      );
      return;
    }

    final foundInP2P = await _p2pService.searchForMac(query);
    if (!mounted) return;
    if (foundInP2P) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Found in P2P network!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Device not found locally or in P2P.')),
      );
    }
  }

  Future<void> _handleWifiScan() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WifiScanLoadingDialog(
        progressStream: _wifiService.progressStream,
      ),
    );

    try {
      final foundDevices = await _wifiService.scanNetwork();
      
      if (!mounted) return;
      Navigator.of(context).pop();

      if (foundDevices.isNotEmpty) {
        for (var device in foundDevices) {
          await widget.repository.insertDevice(device);
        }
        await _loadDevices();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Found and saved ${foundDevices.length} devices')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No devices found on this Wi-Fi network.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Scan failed: $e')),
      );
    }
  }

  Future<void> _handleBluetoothScan() async {
    final bluetoothDevices = await _bluetoothService.scanDevices();
    if (!mounted) return;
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
      if (!mounted) return;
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

  Future<void> _handleSearchByRegion() async {
    const double lat = -23.5505; 
    const double lon = -46.6333;
    const double radius = 5.0;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Searching in region...')),
    );

    final foundDevices = await _p2pService.searchByRegion(lat, lon, radius);
    
    if (!mounted) return;
    if (foundDevices.isNotEmpty) {
      for (var data in foundDevices) {
        final newDevice = DeviceModel(
          id: DateTime.now().millisecondsSinceEpoch.toString() + data['mac'],
          name: data['name'],
          macAddress: data['mac'],
          ipAddress: 'Unknown',
          latitude: data['lat'],
          longitude: data['lon'],
          timestamp: DateTime.now(),
        );
        await widget.repository.insertDevice(newDevice);
      }
      _loadDevices();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Found ${foundDevices.length} devices in region')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No devices found in this region.')),
      );
    }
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
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by MAC address...',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: _handleSearch,
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _handleSearch(),
                ),
              ),
              Expanded(
                child: devices.isEmpty
                    ? const Center(child: Text('No devices scanned yet.'))
                    : ListView.builder(
                        itemCount: devices.length,
                        itemBuilder: (context, index) {
                          final device = devices[index];
                          return ListTile(
                            leading: const Icon(Icons.devices),
                            title: Text(device.name),
                            subtitle: Text(
                              '${device.macAddress} • ${device.ipAddress}\n${device.latitude != null ? "Loc: ${device.latitude}, ${device.longitude}" : ""}',
                            ),
                            trailing: Text(DateFormat('HH:mm').format(device.timestamp)),
                          );
                        },
                      ),
              ),
            ],
          ),
          Positioned(
            bottom: 10,
            right: 10,
            child: Opacity(
              opacity: 0.5,
              child: Text(
                'v0.8',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        ],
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
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => P2PConnectionScreen(p2pService: _p2pService),
                  ),
                );
              },
              tooltip: 'P2P Discovery',
            ),
            IconButton(
              icon: const Icon(Icons.location_searching),
              onPressed: _handleSearchByRegion,
              tooltip: 'Search by Region',
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _handleSearch,
        tooltip: 'Search by MAC',
        child: const Icon(Icons.search),
      ),
    );
  }
}
