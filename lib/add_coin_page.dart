import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddCoinPage extends StatefulWidget {
  final int coleccionId;

  const AddCoinPage({super.key, required this.coleccionId});

  @override
  State<AddCoinPage> createState() => _AddCoinPageState();
}

class _AddCoinPageState extends State<AddCoinPage> {
  final _nombreController = TextEditingController();
  final _anioController = TextEditingController();
  final _denominacionController = TextEditingController();
  final _descripcionController = TextEditingController();
  String? _estado;

  File? _imageAnverso;
  File? _imageReverso;

  bool _loading = false;

  final _picker = ImagePicker();
  final supabase = Supabase.instance.client;

  Future<void> _pickImage(bool isAnverso) async {
    final pickedFile = await _picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        if (isAnverso) {
          _imageAnverso = File(pickedFile.path);
        } else {
          _imageReverso = File(pickedFile.path);
        }
      });
    }
  }

  Future<void> _uploadCoin() async {
    // Validación completa
    if (_imageAnverso == null ||
        _imageReverso == null ||
        _nombreController.text.trim().isEmpty ||
        _anioController.text.trim().isEmpty ||
        _denominacionController.text.trim().isEmpty ||
        _descripcionController.text.trim().isEmpty ||
        _estado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos e imágenes 📸')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final pathAnverso = '${user.id}/anverso_$timestamp.jpg';
      final pathReverso = '${user.id}/reverso_$timestamp.jpg';

      await supabase.storage.from('monedas').upload(pathAnverso, _imageAnverso!);
      await supabase.storage.from('monedas').upload(pathReverso, _imageReverso!);

      final urlAnverso = supabase.storage.from('monedas').getPublicUrl(pathAnverso);
      final urlReverso = supabase.storage.from('monedas').getPublicUrl(pathReverso);

      await supabase.from('monedas').insert({
        'coleccion_id': widget.coleccionId,
        'nombre': _nombreController.text.trim(),
        'anio': _anioController.text.trim(),
        'denominacion': _denominacionController.text.trim(),
        'estado': _estado,
        'descripcion': _descripcionController.text.trim(),
        'imagen_anverso': urlAnverso,
        'imagen_reverso': urlReverso,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Moneda añadida correctamente')),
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
    final imageFile = isAnverso ? _imageAnverso : _imageReverso;
    final label = isAnverso ? 'Anverso (cara principal)' : 'Reverso (cara trasera)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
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
            child: imageFile != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(imageFile, fit: BoxFit.cover),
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
          'Añadir Moneda',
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
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
            ],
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
                controller: _anioController,
                decoration: const InputDecoration(labelText: 'Año'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _denominacionController,
                decoration: const InputDecoration(labelText: 'Denominación'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Estado'),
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
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF955F),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                label: _loading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Guardar Moneda', style: TextStyle(fontSize: 16)),
                onPressed: _loading ? null : _uploadCoin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
