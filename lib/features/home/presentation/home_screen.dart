import 'package:flutter/material.dart';
import '../domain/device_model.dart';
import '../data/device_repository.dart';

class HomeScreen extends StatefulWidget {
  final DeviceRepository repository;

  const HomeScreen({super.key, required this.repository});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<DeviceModel> devices = [];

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanned Devices'),
      ),
      body: ListView.builder(
        itemCount: devices.length,
        itemBuilder: (context, index) {
          final device = devices[index];
          return ListTile(
            title: Text(device.name),
            subtitle: Text('${device.macAddress} • ${device.ipAddress ?? "No IP"}'),
            trailing: Text(device.timestamp.toString().substring(0, 16)),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Action to scan
        },
        child: const Icon(Icons.search),
      ),
    );
  }
}
