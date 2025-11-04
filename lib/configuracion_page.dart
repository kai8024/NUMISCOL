import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ConfiguracionPerfilPage extends StatefulWidget {
  const ConfiguracionPerfilPage({super.key});

  @override
  State<ConfiguracionPerfilPage> createState() => _ConfiguracionPerfilPageState();
}

class _ConfiguracionPerfilPageState extends State<ConfiguracionPerfilPage> {
  final supabase = Supabase.instance.client;
  bool editando = false;
  bool cargando = false;

  final ImagePicker _picker = ImagePicker();

TextEditingController nombreController = TextEditingController();
TextEditingController telefonoController = TextEditingController();

  String email = '';
  String? fotoUrl;

  File? nuevaFoto;
  Uint8List? nuevaFotoBytes;

  @override
  void initState() {
    super.initState();
    _cargarDatosUsuario();
  }

  /// 🔹 Cargar datos del usuario desde Supabase
  Future<void> _cargarDatosUsuario() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception("Usuario no autenticado");

      final response = await supabase
          .from('usuarios')
          .select('nombre, telefono, foto_url')
          .eq('id', user.id)
          .maybeSingle();

      if (response == null) throw Exception("No se encontraron datos del usuario");

      setState(() {
        nombreController = TextEditingController(text: response['nombre'] ?? '');
        telefonoController = TextEditingController(text: response['telefono'] ?? '');
        email = user.email ?? '';
        fotoUrl = response['foto_url'];
      });
    } catch (e) {
      debugPrint('Error al cargar datos del usuario: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error al cargar datos del usuario: $e')));
    }
  }

  /// 📸 Cambiar foto de perfil
  Future<void> _cambiarFoto() async {
    try {
      final picked = await _picker.pickImage(
        source: kIsWeb ? ImageSource.gallery : ImageSource.camera,
        imageQuality: 85,
      );
      if (picked == null) return;

      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() => nuevaFotoBytes = bytes);
      } else {
        setState(() => nuevaFoto = File(picked.path));
      }
    } catch (e) {
      debugPrint('Error al seleccionar foto: $e');
    }
  }

  /// ☁️ Subir imagen a Supabase Storage
  Future<String> _subirImagen({
    required String path,
    File? file,
    Uint8List? bytes,
  }) async {
    try {
      if (kIsWeb && bytes != null) {
        await supabase.storage.from('fotos_perfil').uploadBinary(
              path,
              bytes,
              fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
            );
      } else if (file != null) {
        await supabase.storage.from('fotos_perfil').upload(
              path,
              file,
              fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
            );
      } else {
        throw Exception('No hay imagen válida para subir.');
      }

      return supabase.storage.from('fotos_perfil').getPublicUrl(path);
    } catch (e) {
      debugPrint('Error al subir imagen: $e');
      rethrow;
    }
  }

  /// 💾 Guardar cambios
  Future<void> _guardarCambios() async {
    setState(() => cargando = true);
    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception("Usuario no autenticado");

      String? nuevaUrl = fotoUrl;

      if (nuevaFoto != null || nuevaFotoBytes != null) {
        final path = 'perfil_${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        nuevaUrl = await _subirImagen(
          path: path,
          file: nuevaFoto,
          bytes: nuevaFotoBytes,
        );
      }

      await supabase.from('usuarios').update({
        'nombre': nombreController.text,
        'telefono': telefonoController.text,
        'foto_url': nuevaUrl,
      }).eq('id', user.id);

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('✅ Perfil actualizado con éxito')));

      setState(() {
        editando = false;
        fotoUrl = nuevaUrl;
      });
    } catch (e) {
      debugPrint('Error al guardar cambios: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error al guardar cambios: $e')));
    } finally {
      setState(() => cargando = false);
    }
  }

  /// 🗑️ Eliminar cuenta y todos sus datos relacionados
  Future<void> _eliminarCuenta() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Eliminar cuenta"),
        content: const Text(
            "¿Estás seguro de que deseas eliminar tu cuenta? Esta acción es permanente y eliminará todas tus colecciones, monedas y datos."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception("Usuario no autenticado");

      // 🔹 1. Obtener todas las colecciones del usuario
      final colecciones = await supabase
          .from('colecciones')
          .select('id')
          .eq('usuario_id', user.id);

      // 🔹 2. Eliminar todas las monedas asociadas a cada colección
      for (var coleccion in colecciones) {
        final coleccionId = coleccion['id'];
        await supabase.from('monedas').delete().eq('coleccion_id', coleccionId);
      }

      // 🔹 3. Eliminar las colecciones
      await supabase.from('colecciones').delete().eq('usuario_id', user.id);

      // 🔹 4. Eliminar el usuario de la tabla 'usuarios'
      await supabase.from('usuarios').delete().eq('id', user.id);

      // 🔹 5. Cerrar sesión
      await supabase.auth.signOut();

      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Cuenta y datos eliminados correctamente')));

      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } catch (e) {
      debugPrint('Error al eliminar cuenta: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error al eliminar cuenta: $e')));
    }
  }

  /// 🧱 UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF955F),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF955F),
        title: Text(editando ? 'Editar Perfil' : 'Configuración'),
        actions: [
          IconButton(
            icon: Icon(editando ? Icons.save : Icons.edit),
            onPressed: editando ? _guardarCambios : () => setState(() => editando = true),
          ),
        ],
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: editando ? _cambiarFoto : null,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundImage: nuevaFotoBytes != null
                            ? MemoryImage(nuevaFotoBytes!)
                            : (nuevaFoto != null
                                ? FileImage(nuevaFoto!)
                                : (fotoUrl != null
                                    ? NetworkImage(fotoUrl!)
                                    : const AssetImage('assets/images/default_profile.png')
                                        as ImageProvider)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: nombreController,
                      enabled: editando,
                      decoration: const InputDecoration(labelText: 'Nombre completo'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: telefonoController,
                      enabled: editando,
                      decoration: const InputDecoration(labelText: 'Teléfono'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      enabled: false,
                      decoration: InputDecoration(
                        labelText: 'Correo electrónico',
                        hintText: email,
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton.icon(
                      onPressed: _eliminarCuenta,
                      icon: const Icon(Icons.delete, color: Colors.white),
                      label: const Text('Eliminar cuenta'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[800],
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
