import 'dart:async';
import 'package:flutter/material.dart';

class WifiScanLoadingDialog extends StatefulWidget {
  final Stream<double> progressStream;
  const WifiScanLoadingDialog({super.key, required this.progressStream});

  @override
  State<WifiScanLoadingDialog> createState() => _WifiScanLoadingDialogState();
}

class _WifiScanLoadingDialogState extends State<WifiScanLoadingDialog> {
  double _progress = 0.0;
  StreamSubscription<double>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.progressStream.listen((value) {
      if (mounted) {
        setState(() {
          _progress = value;
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Scanning Network'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Searching for nearby devices...'),
          const SizedBox(height: 20),
          LinearProgressIndicator(value: _progress),
          const SizedBox(height: 10),
          Text('${(_progress * 100).toStringAsFixed(0)}%'),
        ],
      ),
    );
  }
}
