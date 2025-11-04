import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import 'coleccion_page.dart';
import 'configuracion_page.dart'; // 👈 Nueva importación

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final user = Supabase.instance.client.auth.currentUser;
  String? profileImageUrl;
  String nombreUsuario = 'Usuario';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  /// Carga nombre y foto desde la BD
  Future<void> _loadUserData() async {
    if (user == null) return;

    try {
      final response = await Supabase.instance.client
          .from('usuarios')
          .select('nombre, foto_url')
          .eq('id', user!.id)
          .maybeSingle();

      if (response != null) {
        setState(() {
          nombreUsuario = response['nombre'] ?? 'Usuario';
          profileImageUrl = response['foto_url'];
        });
      }
    } catch (e) {
      debugPrint('Error al cargar datos del usuario: $e');
    }
  }

  Future<void> _uploadProfileImage() async {
    if (user == null) return;

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final file = File(picked.path);
    final fileName = 'profile_${user!.id}.jpg';

    try {
      await Supabase.instance.client.storage
          .from('fotos_perfil')
          .upload(fileName, file, fileOptions: const FileOptions(upsert: true));

      final publicUrl = Supabase.instance.client.storage
          .from('fotos_perfil')
          .getPublicUrl(fileName);

      await Supabase.instance.client
          .from('usuarios')
          .update({'foto_url': publicUrl})
          .eq('id', user!.id);

      setState(() {
        profileImageUrl = publicUrl;
      });
    } catch (e) {
      debugPrint('Error al subir la foto de perfil: $e');
    }
  }

  Future<void> _abrirMiColeccion() async {
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay usuario autenticado')),
      );
      return;
    }

    try {
      final coleccion = await Supabase.instance.client
          .from('colecciones')
          .select('id')
          .eq('usuario_id', user!.id)
          .maybeSingle();

      if (coleccion == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se encontró tu colección')),
        );
        return;
      }

      final coleccionId = coleccion['id'];
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ColeccionPage(coleccionId: coleccionId),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar la colección: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF914D),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF914D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Mi Perfil',
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          children: [
            GestureDetector(
              onTap: _uploadProfileImage,
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white,
                backgroundImage: profileImageUrl != null
                    ? NetworkImage(profileImageUrl!)
                    : const AssetImage('assets/images/default_profile.png')
                        as ImageProvider,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              nombreUsuario,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  _buildMenuOption(
                    icon: Icons.collections,
                    text: "Mi colección",
                    onTap: _abrirMiColeccion,
                  ),
                  _buildMenuOption(
                    icon: Icons.store,
                    text: "Mercado",
                    onTap: () => Navigator.pushNamed(context, '/mercado'),
                  ),
                  _buildMenuOption(
                    icon: Icons.book,
                    text: "Catálogo",
                    onTap: () => Navigator.pushNamed(context, '/catalogo'),
                  ),
                  _buildMenuOption(
                    icon: Icons.settings,
                    text: "Configuración",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ConfiguracionPerfilPage()),
                      ).then((_) => _loadUserData());
                    },
                  ),
                  _buildMenuOption(
                    icon: Icons.logout,
                    text: "Cerrar sesión",
                    color: Colors.red,
                    onTap: () async {
                      await Supabase.instance.client.auth.signOut();
                      if (context.mounted) {
                        Navigator.pushReplacementNamed(context, '/login');
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    Color color = Colors.black87,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(text, style: TextStyle(color: color, fontSize: 16)),
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }
}
