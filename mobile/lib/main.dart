import 'package:flutter/material.dart';
import 'app.dart';

// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart'; // generate via `flutterfire configure`

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Aktifkan setelah project Firebase dibuat (untuk push notification FCM):
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const LmsApp());
}
