import 'package:flutter/material.dart';
import 'package:crsep25/screen/home_screen.dart';
import 'package:crsep25/screen/login_screen.dart';
import 'package:crsep25/screen/id_card_screen.dart';
import 'package:crsep25/screen/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:screen_protector/screen_protector.dart';

Future<void> main() async {
  // REQUIRED: Initialize Flutter engine BEFORE calling any plugin
  WidgetsFlutterBinding.ensureInitialized();

  // 🔒 Disable screenshots & screen recording
  await ScreenProtector.preventScreenshotOn();
  await ScreenProtector.protectDataLeakageOn();

  // Start the app
  runApp(const MyApp());

  // Start background sync service after app launch
  SyncService().startSyncTimer();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<bool> _checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final isOtpVerified = prefs.getBool('isOtpVerified') ?? false;
    return isLoggedIn && isOtpVerified;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SKR',
      theme: ThemeData(primarySwatch: Colors.blue),
      routes: {
        '/home': (_) => HomeScreen(),
        '/login': (_) => const LoginScreen(),
        '/idcard': (_) => const IDCardScreen(),
      },
      home: FutureBuilder<bool>(
        future: _checkLogin(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.data == true) {
            return HomeScreen();
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}
