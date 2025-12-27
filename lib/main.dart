import 'package:flutter/material.dart';
import 'services/firebase_service.dart';
import 'screens/login_screen.dart';
// Import các màn hình sau này

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firebaseService = FirebaseService();
  await firebaseService.initializeFirebase();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shop App', // Sẽ sửa title theo MSV ở màn hình Home sau
      theme: ThemeData(primarySwatch: Colors.blue),
      home: LoginScreen(), // Tạm thời
    );
  }
}