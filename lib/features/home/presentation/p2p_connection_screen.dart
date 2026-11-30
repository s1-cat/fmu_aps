import 'package:flutter/material.dart';
import '../../../services/p2p_service.dart';

class P2PConnectionScreen extends StatefulWidget {
  final P2PService p2pService;

  const P2PConnectionScreen({
    super.key,
    required this.p2pService,
  });

  @override
  State<P2PConnectionScreen> createState() => _P2PConnectionScreenState();
}

class _P2PConnectionScreenState extends State<P2PConnectionScreen> {
  final _ipController = TextEditingController();
  final _portController = TextEditingController();
  String _localIp = 'Loading...';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadLocalIp();
  }

  Future<void> _loadLocalIp() async {
    final ip = await widget.p2pService.getLocalIp();
    setState(() {
      _localIp = ip;
    });
  }

  Future<void> _handleAutoDiscovery() async {
    setState(() => _isSearching = true);
    await widget.p2pService.startDiscovery();
    // Simulation delay
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isSearching = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Discovery process finished (Check nearby devices)')),
      );
    }
  }

  Future<void> _handleIpConnection() async {
    final ip = _ipController.text.trim();
    final portText = _portController.text.trim();
    final port = int.tryParse(portText) ?? 0;

    if (ip.isEmpty || port == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid IP and Port')),
      );
      return;
    }

    setState(() => _isSearching = true);
    final success = await widget.p2pService.connectViaIpPort(ip, port);
    setState(() => _isSearching = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? 'Connected to $ip:$port' : 'Connection failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('P2P Connection'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Local Info Card
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text('Your Local IP Address',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(_localIp,
                        style: Theme.of(context).textTheme.headlineMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Section 1: Automatic Discovery
            const Text('Automatic Discovery',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _isSearching ? null : _handleAutoDiscovery,
              icon: _isSearching
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.router),
              label: Text(_isSearching ? 'Searching...' : 'Start Auto-Discovery'),
            ),
            const Divider(height: 40),

            // Section 2: Direct IP/Port Connection
            const Text('Direct Connection',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _ipController,
              decoration: const InputDecoration(
                labelText: 'IP Address',
                border: OutlineInputBorder(),
                hintText: 'e.g. 192.168.1.5',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _portController,
              decoration: const InputDecoration(
                labelText: 'Port',
                border: OutlineInputBorder(),
                hintText: 'e.g. 8080',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isSearching ? null : _handleIpConnection,
              icon: const Icon(Icons.link),
              label: const Text('Connect via IP/Port'),
            ),
          ],
        ),
      ),
    );
  }
}
