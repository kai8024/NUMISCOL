import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_links/app_links.dart';

// Importa tus pantallas
import 'login_page.dart';
import 'register_page.dart';
import 'home_menu.dart';
import 'coleccion_page.dart';
import 'mercado_page.dart';
import 'catalogo_page.dart';
import 'perfil_page.dart';
import 'add_coin_page.dart';
import 'terminos_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: "assets/.env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSub;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  /// 🔗 Inicializa y escucha los enlaces (Deep Links)
  Future<void> _initDeepLinks() async {
    try {
      _appLinks = AppLinks();

      // 1️⃣ Detecta si la app se abrió desde un deep link
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        debugPrint('🚀 App abierta desde deep link: $initialUri');
        _handleIncomingLink(initialUri);
      }

      // 2️⃣ Escucha nuevos enlaces mientras la app está abierta
      _linkSub = _appLinks.uriLinkStream.listen((Uri uri) {
        debugPrint('🔗 Enlace recibido en ejecución: $uri');
        _handleIncomingLink(uri);
      }, onError: (err) {
        debugPrint('❌ Error escuchando enlaces: $err');
      });
    } catch (e) {
      debugPrint('❌ Error inicializando deep links: $e');
    }
  }

  /// 👇 Procesa los enlaces recibidos (por ejemplo, login callback de Supabase)
  Future<void> _handleIncomingLink(Uri uri) async {
    debugPrint('📩 Procesando enlace: $uri');

    // Ejemplo de deep link: numiscol://login-callback#access_token=xxx
    if (uri.scheme == 'numiscol' && uri.host == 'login-callback') {
      try {
        final res =
            await Supabase.instance.client.auth.getSessionFromUrl(uri);

        debugPrint('✅ Sesión iniciada correctamente.');
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        }
            } catch (e) {
        debugPrint('❌ Error al procesar el enlace de Supabase: $e');
      }
    } else {
      debugPrint('🔸 Enlace no reconocido: ${uri.toString()}');
    }
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    super.dispose();
  }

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
        '/mercado': (context) => const MercadoPage(),
        '/catalogo': (context) => const CatalogoPage(),
        '/perfil': (context) => const PerfilPage(),
        '/terminos': (context) => const TerminosPage(),
      },
    );
  }
}
