import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart'; // Para Android/iOS
import 'package:sqflite_common_ffi/sqflite_ffi.dart'; // Para escritorio
import 'screens/home_screen.dart'; // Ajusta según tu estructura

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Detecta si estamos en escritorio (Windows, Linux, macOS)
  if (kIsWeb) {
    // Para web, sqflite no funciona directamente
    // Aquí podrías usar hive o sembast si quieres base de datos en web
    print("Corriendo en Web: sqflite no está disponible.");
  } else if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS) {
    // Inicializa SQLite FFI para escritorio
    sqfliteFfiInit(); // Función definida en sqflite_common_ffi
    databaseFactory = databaseFactoryFfi;
    print("Usando sqflite_common_ffi en escritorio.");
  } else {
    // Android o iOS: sqflite normal
    print("Usando sqflite normal en Android/iOS.");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Notes App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomeScreen(),
    );
  }
}
