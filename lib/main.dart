import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'kit/kit.dart';
import 'screens/splash.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Z.bg,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const ZingoApp());
}

/// Zingo — food delivery customer app (UI/UX demo) — Developed by Israr
class ZingoApp extends StatelessWidget {
  const ZingoApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zingo',
      debugShowCheckedModeBanner: false,
      theme: Z.theme(),
      home: const SplashScreen(),
    );
  }
}
