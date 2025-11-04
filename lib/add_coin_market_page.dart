import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddCoinMarketPage extends StatefulWidget {
  const AddCoinMarketPage({super.key});

  @override
  State<AddCoinMarketPage> createState() => _AddCoinMarketPageState();
}

class _AddCoinMarketPageState extends State<AddCoinMarketPage> {
  final _nombreController = TextEditingController();
  final _anioController = TextEditingController();
  final _denominacionController = TextEditingController();
  final _paisController = TextEditingController();
  final _valorController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _precioController = TextEditingController();
  String? _estado;

  File? _imageAnverso;
  File? _imageReverso;

  Uint8List? _anversoBytes;
  Uint8List? _reversoBytes;

  bool _loading = false;

  final _picker = ImagePicker();
  final supabase = Supabase.instance.client;

  Future<void> _pickImage(bool isAnverso) async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        if (isAnverso) {
          _imageAnverso = kIsWeb ? null : File(pickedFile.path);
          _anversoBytes = bytes;
        } else {
          _imageReverso = kIsWeb ? null : File(pickedFile.path);
          _reversoBytes = bytes;
        }
      });
    }
  }

  Future<void> _uploadCoin() async {
    if ((_imageAnverso == null && _anversoBytes == null) ||
        (_imageReverso == null && _reversoBytes == null) ||
        _nombreController.text.trim().isEmpty ||
        _anioController.text.trim().isEmpty ||
        _denominacionController.text.trim().isEmpty ||
        _paisController.text.trim().isEmpty ||
        _valorController.text.trim().isEmpty ||
        _descripcionController.text.trim().isEmpty ||
        _precioController.text.trim().isEmpty ||
        _estado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Por favor completa todos los campos e imágenes 📸')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final pathAnverso = '${user.id}/mercado_anverso_$timestamp.jpg';
      final pathReverso = '${user.id}/mercado_reverso_$timestamp.jpg';

      // Subir imágenes
      if (kIsWeb) {
        await supabase.storage
            .from('mercado')
            .uploadBinary(pathAnverso, _anversoBytes!);
        await supabase.storage
            .from('mercado')
            .uploadBinary(pathReverso, _reversoBytes!);
      } else {
        await supabase.storage.from('mercado').upload(pathAnverso, _imageAnverso!);
        await supabase.storage.from('mercado').upload(pathReverso, _imageReverso!);
      }

      final urlAnverso =
          supabase.storage.from('mercado').getPublicUrl(pathAnverso);
      final urlReverso =
          supabase.storage.from('mercado').getPublicUrl(pathReverso);

      // Insertar moneda en la tabla mercado
      await supabase.from('mercado').insert({
        'usuario_id': user.id,
        'nombre': _nombreController.text.trim(),
        'anio': int.tryParse(_anioController.text.trim()) ?? 0,
        'denominacion': _denominacionController.text.trim(),
        'pais': _paisController.text.trim(), // 👈 añadido correctamente
        'valor': _valorController.text.trim(), // ⚠️ ahora se guarda como texto descriptivo
        'estado': _estado,
        'descripcion': _descripcionController.text.trim(),
        'precio': double.tryParse(_precioController.text.trim()) ?? 0,
        'imagen_anverso': urlAnverso,
        'imagen_reverso': urlReverso,
        'fecha_publicacion': DateTime.now().toIso8601String(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Moneda publicada en el mercado')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _buildImageFrame({required bool isAnverso}) {
    final imageBytes = isAnverso ? _anversoBytes : _reversoBytes;
    final label = isAnverso ? 'Anverso (cara principal)' : 'Reverso (cara trasera)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _pickImage(isAnverso),
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.orange, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: imageBytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(imageBytes, fit: BoxFit.cover),
                  )
                : const Center(
                    child: Icon(Icons.camera_alt, size: 80, color: Colors.orange),
                  ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF955F),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF955F),
        elevation: 0,
        title: const Text(
          'Publicar Moneda',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3))],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildImageFrame(isAnverso: true),
              const SizedBox(height: 20),
              _buildImageFrame(isAnverso: false),
              const SizedBox(height: 20),

              TextField(
                controller: _nombreController,
                decoration: const InputDecoration(labelText: 'Nombre de la moneda'),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _denominacionController,
                decoration: const InputDecoration(labelText: 'Denominación'),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _paisController, // 👈 campo de país visible y funcional
                decoration: const InputDecoration(labelText: 'País de origen'),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _anioController,
                decoration: const InputDecoration(labelText: 'Año'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _valorController,
                decoration: const InputDecoration(labelText: 'Valor facial (Ej."1 peso", "100 pesos", "2000 pesos")'),
                
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Estado de conservación'),
                initialValue: _estado,
                items: const [
                  DropdownMenuItem(value: 'RC', child: Text('RC - Regular conservación')),
                  DropdownMenuItem(value: 'BC', child: Text('BC - Buena conservación')),
                  DropdownMenuItem(value: 'MBC', child: Text('MBC - Muy buena conservación')),
                  DropdownMenuItem(value: 'EBC', child: Text('EBC - Extraordinaria conservación')),
                  DropdownMenuItem(value: 'FDC', child: Text('FDC - Flor de cuño')),
                ],
                onChanged: (val) => setState(() => _estado = val),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _descripcionController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              const SizedBox(height: 10),

              TextField(
                controller: _precioController,
                decoration: const InputDecoration(labelText: 'Precio (en pesos colombianos) 💰'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                icon: const Icon(Icons.upload),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF955F),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                label: _loading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Publicar en el Mercado', style: TextStyle(fontSize: 16)),
                onPressed: _loading ? null : _uploadCoin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
