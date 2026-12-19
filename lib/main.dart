import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    bool loggedIn = AuthService.getCurrentUser() != null;

    return MaterialApp(
      title: 'Workout Logger',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: loggedIn ? HomeScreen() : LoginScreen(),
    );
  }
}
