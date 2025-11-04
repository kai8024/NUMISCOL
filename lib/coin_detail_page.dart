// lib/coin_detail_page.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CoinDetailPage extends StatefulWidget {
  final Map<String, dynamic> moneda;

  const CoinDetailPage({super.key, required this.moneda});

  @override
  State<CoinDetailPage> createState() => _CoinDetailPageState();
}

class _CoinDetailPageState extends State<CoinDetailPage> {
  final supabase = Supabase.instance.client;

  bool editando = false;
  bool cargando = false;

  late TextEditingController nombreController;
  late TextEditingController anioController;
  late TextEditingController denominacionController;
  late TextEditingController descripcionController;
  String estado = '';

  File? nuevaImagenAnverso;
  File? nuevaImagenReverso;
  Uint8List? nuevaImagenAnversoBytes;
  Uint8List? nuevaImagenReversoBytes;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    nombreController = TextEditingController(text: widget.moneda['nombre'] ?? '');
    anioController = TextEditingController(text: widget.moneda['anio']?.toString() ?? '');
    denominacionController = TextEditingController(text: widget.moneda['denominacion'] ?? '');
    descripcionController = TextEditingController(text: widget.moneda['descripcion'] ?? '');
    estado = widget.moneda['estado'] ?? '';
  }

  @override
  void dispose() {
    nombreController.dispose();
    anioController.dispose();
    denominacionController.dispose();
    descripcionController.dispose();
    super.dispose();
  }

  /// 📸 Capturar imagen desde cámara (en Web solo galería)
  Future<void> _pickImage(bool esAnverso) async {
    try {
      final picked = await _picker.pickImage(
        source: kIsWeb ? ImageSource.gallery : ImageSource.camera,
        imageQuality: 85,
      );
      if (picked == null) return;

      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() {
          if (esAnverso) {
            nuevaImagenAnversoBytes = bytes;
            nuevaImagenAnverso = null;
          } else {
            nuevaImagenReversoBytes = bytes;
            nuevaImagenReverso = null;
          }
        });
      } else {
        setState(() {
          if (esAnverso) {
            nuevaImagenAnverso = File(picked.path);
            nuevaImagenAnversoBytes = null;
          } else {
            nuevaImagenReverso = File(picked.path);
            nuevaImagenReversoBytes = null;
          }
        });
      }
    } catch (e) {
      debugPrint('Error al tomar imagen: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al capturar imagen: $e')));
      }
    }
  }

  /// ☁️ Subir imagen a Supabase Storage
  Future<String> _uploadImage({
    required String path,
    File? file,
    Uint8List? bytes,
  }) async {
    try {
      if (kIsWeb && bytes != null) {
        await supabase.storage.from('monedas').uploadBinary(
              path,
              bytes,
              fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
            );
      } else if (file != null) {
        await supabase.storage.from('monedas').upload(
              path,
              file,
              fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
            );
      } else {
        throw Exception('No hay imagen válida para subir.');
      }

      return supabase.storage.from('monedas').getPublicUrl(path);
    } catch (e) {
      debugPrint('Error al subir imagen: $e');
      rethrow;
    }
  }

  /// 💾 Guardar los cambios realizados
  Future<void> _guardarCambios() async {
    setState(() => cargando = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      String? urlAnverso = widget.moneda['imagen_anverso'];
      String? urlReverso = widget.moneda['imagen_reverso'];

      // Subir nuevas imágenes si existen
      if (nuevaImagenAnverso != null || nuevaImagenAnversoBytes != null) {
        final path = '${user.id}/anverso_edit_${DateTime.now().millisecondsSinceEpoch}.jpg';
        urlAnverso = await _uploadImage(path: path, file: nuevaImagenAnverso, bytes: nuevaImagenAnversoBytes);
      }

      if (nuevaImagenReverso != null || nuevaImagenReversoBytes != null) {
        final path = '${user.id}/reverso_edit_${DateTime.now().millisecondsSinceEpoch}.jpg';
        urlReverso = await _uploadImage(path: path, file: nuevaImagenReverso, bytes: nuevaImagenReversoBytes);
      }

      final dataToUpdate = {
        'nombre': nombreController.text,
        'anio': anioController.text,
        'denominacion': denominacionController.text,
        'descripcion': descripcionController.text,
        'estado': estado,
        'imagen_anverso': urlAnverso,
        'imagen_reverso': urlReverso,
      };

      debugPrint('🔄 Actualizando moneda id=${widget.moneda['id']} con: $dataToUpdate');

      final response = await supabase.from('monedas').update(dataToUpdate).eq('id', widget.moneda['id']).select();

      if ((response.isEmpty)) {
        throw Exception('No se actualizó la moneda (respuesta vacía).');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Moneda actualizada correctamente')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint('Error al actualizar moneda: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error al actualizar: $e')));
    } finally {
      setState(() => cargando = false);
    }
  }

  Future<void> _eliminarMoneda() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Eliminar moneda"),
        content: const Text("¿Seguro que deseas eliminar esta moneda? Esta acción no se puede deshacer."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancelar")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Eliminar")),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await supabase.from('monedas').delete().eq('id', widget.moneda['id']);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🗑️ Moneda eliminada')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error al eliminar: $e')));
    }
  }

  /// 🖼️ Mostrar marco con la imagen de cada cara
  /// - Si editando -> al tocar abre pickImage
  /// - Si no editando -> al tocar abre fullscreen con Hero + InteractiveViewer
  Widget _buildImageFrame({
    required String title,
    required String? imageUrl,
    required bool esAnverso,
  }) {
    // URL guardada en DB
    final remoteUrl = (imageUrl != null && imageUrl.isNotEmpty) ? imageUrl : null;

    // Locales tomadas recientemente
    final nuevaBytes = esAnverso ? nuevaImagenAnversoBytes : nuevaImagenReversoBytes;
    final nuevaLocal = esAnverso ? nuevaImagenAnverso : nuevaImagenReverso;

    // Hero tag único por moneda y cara
    final heroTag = 'moneda-${widget.moneda['id']}-${esAnverso ? 'anverso' : 'reverso'}';

    Widget imageWidget;

    if (kIsWeb) {
      if (nuevaBytes != null) {
        imageWidget = Image.memory(nuevaBytes, fit: BoxFit.cover);
      } else if (remoteUrl != null) {
        imageWidget = Image.network(remoteUrl, fit: BoxFit.cover);
      } else {
        imageWidget = Image.network('https://via.placeholder.com/150', fit: BoxFit.cover);
      }
    } else {
      if (nuevaLocal != null) {
        imageWidget = Image.file(nuevaLocal, fit: BoxFit.cover);
      } else if (remoteUrl != null) {
        imageWidget = Image.network(remoteUrl, fit: BoxFit.cover);
      } else {
        imageWidget = Image.network('https://via.placeholder.com/150', fit: BoxFit.cover);
      }
    }

    return GestureDetector(
      onTap: () {
        if (editando) {
          // en modo edición -> permitir seleccionar nueva imagen
          _pickImage(esAnverso);
        } else {
          // en modo visualización -> abrir fullscreen solo si hay imagen remota/local
          final hasImage = (kIsWeb ? (nuevaBytes != null || remoteUrl != null) : (nuevaLocal != null || remoteUrl != null));
          if (!hasImage) return;

          // calcular qué mostrar: preferir la versión local si existe
          String? showUrl;
          Uint8List? showBytes;
          File? showFile;
          if (kIsWeb) {
            if (nuevaBytes != null) {
              showBytes = nuevaBytes;
            } else if (remoteUrl != null) {
              showUrl = remoteUrl;
            }
          } else {
            if (nuevaLocal != null) {
              showFile = nuevaLocal;
            } else if (remoteUrl != null) {
              showUrl = remoteUrl;
            }
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FullscreenImagePage(
                heroTag: heroTag,
                imageUrl: showUrl,
                imageBytes: showBytes,
                imageFile: showFile,
                title: title,
              ),
            ),
          );
        }
      },
      child: Column(
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.orange, width: 3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Hero(
                tag: heroTag,
                child: SizedBox.expand(
                  child: imageWidget,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF955F),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF955F),
        title: Text(editando ? 'Editar Moneda' : 'Detalle de Moneda'),
        actions: [
          IconButton(
            icon: Icon(editando ? Icons.save : Icons.edit),
            onPressed: editando ? _guardarCambios : () => setState(() => editando = true),
          ),
          IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: _eliminarMoneda),
        ],
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildImageFrame(
                          title: 'Anverso',
                          imageUrl: widget.moneda['imagen_anverso'],
                          esAnverso: true,
                        ),
                        _buildImageFrame(
                          title: 'Reverso',
                          imageUrl: widget.moneda['imagen_reverso'],
                          esAnverso: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: nombreController,
                      enabled: editando,
                      decoration: const InputDecoration(labelText: 'Nombre'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: anioController,
                      enabled: editando,
                      decoration: const InputDecoration(labelText: 'Año'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: denominacionController,
                      enabled: editando,
                      decoration: const InputDecoration(labelText: 'Denominación'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: estado.isNotEmpty ? estado : null,
                      decoration: const InputDecoration(labelText: 'Estado'),
                      items: const [
                        DropdownMenuItem(value: 'RC', child: Text('Regular conservación')),
                        DropdownMenuItem(value: 'BC', child: Text('Buena conservación')),
                        DropdownMenuItem(value: 'MBC', child: Text('Muy buena conservación')),
                        DropdownMenuItem(value: 'EBC', child: Text('Extraordinaria conservación')),
                        DropdownMenuItem(value: 'FDC', child: Text('Flor de cuño')),
                      ],
                      onChanged: editando ? (v) => setState(() => estado = v ?? '') : null,
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descripcionController,
                      enabled: editando,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Descripción'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Pantalla full screen que soporta:
/// - imageUrl (network)
/// - imageBytes (web)
/// - imageFile (mobile local)
class FullscreenImagePage extends StatelessWidget {
  final String heroTag;
  final String? imageUrl;
  final Uint8List? imageBytes;
  final File? imageFile;
  final String title;

  const FullscreenImagePage({
    super.key,
    required this.heroTag,
    this.imageUrl,
    this.imageBytes,
    this.imageFile,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    Widget buildImage() {
      if (imageBytes != null) {
        return Image.memory(imageBytes!, fit: BoxFit.contain);
      }
      if (imageFile != null) {
        return Image.file(imageFile!, fit: BoxFit.contain);
      }
      if (imageUrl != null && imageUrl!.isNotEmpty) {
        return Image.network(imageUrl!, fit: BoxFit.contain);
      }
      return const Icon(Icons.broken_image, size: 120, color: Colors.white);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(title, style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Hero(
          tag: heroTag,
          child: InteractiveViewer(
            panEnabled: true,
            minScale: 0.8,
            maxScale: 4.0,
            child: buildImage(),
          ),
        ),
      ),
    );
  }
}