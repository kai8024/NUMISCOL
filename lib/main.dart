import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Importa tus pantallas
import 'login_page.dart';
import 'register_page.dart';
import 'home_menu.dart';
import 'coleccion_page.dart';
import 'mercado_page.dart';
import 'catalogo_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Carga las variables de entorno desde assets/.env
  await dotenv.load(fileName: "assets/.env");

  // Inicializa Supabase
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NumisCOL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.teal),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomeMenuPage(),
        '/coleccion': (context) => const ColeccionPage(),
        '/mercado': (context) => const MercadoPage(),
        '/catalogo': (context) => const CatalogoPage(),
      },
    );
  }
}
