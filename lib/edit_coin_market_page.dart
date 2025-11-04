import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditCoinMarketPage extends StatefulWidget {
  final dynamic moneda;
  final String usuarioId;

  const EditCoinMarketPage({
    super.key,
    required this.moneda,
    required this.usuarioId,
  });

  @override
  State<EditCoinMarketPage> createState() => _EditCoinMarketPageState();
}

class _EditCoinMarketPageState extends State<EditCoinMarketPage> {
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

  final _picker = ImagePicker();
  final supabase = Supabase.instance.client;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final moneda = widget.moneda;
    _nombreController.text = moneda['nombre'] ?? '';
    _anioController.text = moneda['anio']?.toString() ?? '';
    _denominacionController.text = moneda['denominacion'] ?? '';
    _paisController.text = moneda['pais'] ?? '';
    _valorController.text = moneda['valor'] ?? '';
    _estado = moneda['estado'];
    _descripcionController.text = moneda['descripcion'] ?? '';
    _precioController.text = moneda['precio']?.toString() ?? '';
  }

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

  Future<void> _updateCoin() async {
    if (_nombreController.text.trim().isEmpty ||
        _anioController.text.trim().isEmpty ||
        _denominacionController.text.trim().isEmpty ||
        _paisController.text.trim().isEmpty ||
        _valorController.text.trim().isEmpty ||
        _descripcionController.text.trim().isEmpty ||
        _precioController.text.trim().isEmpty ||
        _estado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos 📋')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final moneda = widget.moneda;
      String urlAnverso = moneda['imagen_anverso'];
      String urlReverso = moneda['imagen_reverso'];

      // Si el usuario reemplazó las imágenes, las subimos
      if (_anversoBytes != null || _reversoBytes != null) {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        if (_anversoBytes != null) {
          final pathAnverso =
              '${widget.usuarioId}/mercado_anverso_edit_$timestamp.jpg';
          await supabase.storage
              .from('mercado')
              .uploadBinary(pathAnverso, _anversoBytes!);
          urlAnverso = supabase.storage.from('mercado').getPublicUrl(pathAnverso);
        }
        if (_reversoBytes != null) {
          final pathReverso =
              '${widget.usuarioId}/mercado_reverso_edit_$timestamp.jpg';
          await supabase.storage
              .from('mercado')
              .uploadBinary(pathReverso, _reversoBytes!);
          urlReverso = supabase.storage.from('mercado').getPublicUrl(pathReverso);
        }
      }

      // Actualizar moneda
      await supabase.from('mercado').update({
        'nombre': _nombreController.text.trim(),
        'anio': int.tryParse(_anioController.text.trim()) ?? 0,
        'denominacion': _denominacionController.text.trim(),
        'pais': _paisController.text.trim(),
        'valor': _valorController.text.trim(),
        'estado': _estado,
        'descripcion': _descripcionController.text.trim(),
        'precio': double.tryParse(_precioController.text.trim()) ?? 0,
        'imagen_anverso': urlAnverso,
        'imagen_reverso': urlReverso,
      }).eq('id', moneda['id']);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Moneda actualizada correctamente')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error al actualizar: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _buildImageFrame({required bool isAnverso}) {
    final moneda = widget.moneda;
    final imageBytes = isAnverso ? _anversoBytes : _reversoBytes;
    final urlActual = isAnverso
        ? moneda['imagen_anverso']
        : moneda['imagen_reverso'];
    final label =
        isAnverso ? 'Anverso (cara principal)' : 'Reverso (cara trasera)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
                : Image.network(
                    urlActual ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Center(
                            child: Icon(Icons.image, size: 80, color: Colors.orange)),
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
          'Editar Moneda',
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
              TextField(controller: _nombreController, decoration: const InputDecoration(labelText: 'Nombre')),
              const SizedBox(height: 10),
              TextField(controller: _denominacionController, decoration: const InputDecoration(labelText: 'Denominación')),
              const SizedBox(height: 10),
              TextField(controller: _paisController, decoration: const InputDecoration(labelText: 'País')),
              const SizedBox(height: 10),
              TextField(controller: _anioController, decoration: const InputDecoration(labelText: 'Año'), keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              TextField(controller: _valorController, decoration: const InputDecoration(labelText: 'Valor facial')),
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
              TextField(controller: _descripcionController, maxLines: 3, decoration: const InputDecoration(labelText: 'Descripción')),
              const SizedBox(height: 10),
              TextField(controller: _precioController, decoration: const InputDecoration(labelText: 'Precio (COP)'), keyboardType: TextInputType.number),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.save),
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
                    : const Text('Guardar Cambios', style: TextStyle(fontSize: 16)),
                onPressed: _loading ? null : _updateCoin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
