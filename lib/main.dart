import 'package:flutter/material.dart';
import 'core/database.dart';
import 'features/home/data/device_repository.dart';
import 'features/home/presentation/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  final repository = DeviceRepository(database);

  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  final DeviceRepository repository;

  const MyApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FMU APS P2P',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: HomeScreen(repository: repository),
    );
  }
}
