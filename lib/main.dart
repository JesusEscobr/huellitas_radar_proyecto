import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/muro_screen.dart';
import 'theme/colores.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const HuellitasRadarApp());
}

class HuellitasRadarApp extends StatelessWidget {
  const HuellitasRadarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Huellitas Radar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colores.fondo,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colores.cobalto,
          primary: Colores.cobalto,
          secondary: Colores.cielo,
          surface: Colors.white,
        ),
        switchTheme: SwitchThemeData(
          thumbColor: WidgetStateProperty.all(Colors.white),
          trackColor: WidgetStateProperty.resolveWith(
            (estados) => estados.contains(WidgetState.selected)
                ? Colores.cobaltoClaro
                : const Color(0xFFCBD5E1),
          ),
          trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colores.marino,
          contentTextStyle: const TextStyle(color: Colors.white),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      home: const MuroScreen(),
    );
  }
}
