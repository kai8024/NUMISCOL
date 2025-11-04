import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final supabase = Supabase.instance.client;
  String? fotoPerfilUrl;
  String? nombreUsuario;
  bool loadingProfile = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => loadingProfile = true);
    try {
      final authUser = supabase.auth.currentUser;
      if (authUser == null) {
        // no hay sesión
        setState(() {
          fotoPerfilUrl = null;
          nombreUsuario = null;
        });
        return;
      }

      // Intentamos obtener el registro de 'usuarios' por email o por id,
      // según cómo tengas la relación. Aquí se consulta por email primero.
      final email = authUser.email;
      if (email != null) {
        final List<dynamic> resp = await supabase
            .from('usuarios')
            .select('id, nombre, foto_perfil_url')
            .eq('email', email)
            .limit(1);
        if (resp.isNotEmpty) {
          final row = Map<String, dynamic>.from(resp.first as Map);
          setState(() {
            fotoPerfilUrl = row['foto_perfil_url'] as String?;
            nombreUsuario = row['nombre'] as String? ?? authUser.email;
          });
          return;
        }
      }

      // Si no encontramos por email, intentamos por id si tu tabla 'usuarios' guarda el auth id
      // (esto puede variar según tu diseño).
      // En caso de no encontrar, mostramos el email del auth.
      setState(() {
        fotoPerfilUrl = null;
        nombreUsuario = authUser.email ?? 'Usuario';
      });
    } catch (e) {
      // error al cargar perfil: mostramos valores por defecto
      setState(() {
        fotoPerfilUrl = null;
        nombreUsuario = supabase.auth.currentUser?.email ?? 'Usuario';
      });
      debugPrint('Error cargando perfil: $e');
    } finally {
      if (mounted) setState(() => loadingProfile = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = supabase.auth.currentUser?.email ?? 'usuario';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFA35B),
        title: const Text('NumisCOL - Inicio'),
        actions: [
          // Botón de cierre de sesión
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
            },
          ),

          // Espacio entre botones
          const SizedBox(width: 6),

          // Avatar (tappable) -> abre /perfil
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: GestureDetector(
              onTap: () {
                // Navegar a la página de perfil
                Navigator.pushNamed(context, '/perfil').then((_) {
                  // cuando regrese del perfil, recargamos los datos por si el usuario cambió la foto
                  _loadProfile();
                });
              },
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                child: ClipOval(
                  child: loadingProfile
                      ? const SizedBox(width: 32, height: 32, child: CircularProgressIndicator(strokeWidth: 2))
                      : (fotoPerfilUrl != null && fotoPerfilUrl!.isNotEmpty)
                          ? Image.network(
                              fotoPerfilUrl!,
                              width: 36,
                              height: 36,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Image.asset('assets/default_user.png', width: 36, height: 36),
                            )
                          : Image.asset('assets/default_user.png', width: 36, height: 36),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: Text('Bienvenido, ${nombreUsuario ?? userEmail}'),
      ),
    );
  }
}
