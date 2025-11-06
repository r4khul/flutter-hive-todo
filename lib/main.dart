import 'package:flutter/material.dart';
import 'package:todo_hive/screens/home_screen.dart';
import 'package:todo_hive/services/secure_hive_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final service = SecureHiveService();
  await service.openSecureBox("tasks");
  runApp(HiveTodoApp());
}

class HiveTodoApp extends StatelessWidget {
  const HiveTodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: HomeScreen());
  }
}
