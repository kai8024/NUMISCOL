import '../config/mercadopago_config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'checkout_page.dart';
import 'package:flutter/material.dart';

class MarketCoinDetailPage extends StatelessWidget {
  final Map<String, dynamic> moneda;

  const MarketCoinDetailPage({super.key, required this.moneda});

  String _safeString(dynamic v) {
    if (v == null) return '';
    return v.toString();
  }

  // Widget para mostrar la imagen con borde y label
  Widget _imageCard(BuildContext context, String label, String? url) {
    final imageUrl = (url != null && url.isNotEmpty) ? url : null;

    return GestureDetector(
      onTap: imageUrl != null
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FullscreenImagePage(
                    imageUrl: imageUrl,
                    title: label,
                  ),
                ),
              );
            }
          : null,
      child: Column(
        children: [
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.orange, width: 3),
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[100],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: imageUrl != null
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Center(
                        child: Icon(Icons.broken_image,
                            size: 48, color: Colors.grey),
                      ),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                    )
                  : const Center(
                      child: Icon(Icons.camera_alt_outlined,
                          size: 48, color: Colors.grey),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nombre = _safeString(moneda['nombre'] ?? moneda['nombre_personal']);
    final pais = _safeString(moneda['pais']);
    final anio = _safeString(moneda['anio']);
    final valor = _safeString(moneda['valor'] ?? moneda['valor_moneda']);
    final descripcion = _safeString(moneda['descripcion']);
    final precio = _safeString(moneda['precio'] ?? moneda['valor_cop'] ?? '0');

    final urlAnverso = _safeString(moneda['imagen_anverso']);
    final urlReverso = _safeString(moneda['imagen_reverso']);

    return Scaffold(
      backgroundColor: const Color(0xFFFF955F),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF955F),
        title: Text(nombre.isNotEmpty ? nombre : 'Detalle de Moneda'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Imágenes: Anverso / Reverso
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _imageCard(context, 'Anverso',
                      urlAnverso.isNotEmpty ? urlAnverso : null),
                  _imageCard(context, 'Reverso',
                      urlReverso.isNotEmpty ? urlReverso : null),
                ],
              ),

              const SizedBox(height: 18),

              // Nombre
              Text(
                nombre.isNotEmpty ? nombre : 'Moneda sin nombre',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),

              // País - Año - Valor facial
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  if (pais.isNotEmpty) Chip(label: Text('País: $pais')),
                  if (anio.isNotEmpty) Chip(label: Text('Año: $anio')),
                  if (valor.isNotEmpty)
                    Chip(label: Text('Valor facial: $valor')),
                ],
              ),
              const SizedBox(height: 12),

              // Precio
              Text(
                'Precio: \$${precio.isNotEmpty ? precio : '0'} COP',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),

              const SizedBox(height: 18),

              // Descripción
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Descripción:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[900],
                  ),
                ),
              ),
              const SizedBox(height: 8),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  descripcion.isNotEmpty
                      ? descripcion
                      : 'Sin descripción disponible.',
                  style: const TextStyle(fontSize: 15),
                  textAlign: TextAlign.justify,
                ),
              ),

              const SizedBox(height: 24),

              // ✅ Nuevo botón de pago (abre la WebView)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurpleAccent,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 6,
                ),
                onPressed: () async {
                  try {
                    final response = await http.post(
                      Uri.parse('https://numicol-backend.onrender.com/create_preference'),
                      headers: {'Content-Type': 'application/json'},
                      body: jsonEncode({
                        "title": nombre,
                        "quantity": 1,
                        "price": double.tryParse(precio) ?? 0.0,
                        "description": descripcion,
                        "image": urlAnverso.isNotEmpty ? urlAnverso : null,
                      }),
                    );

                    if (response.statusCode == 200) {
                      final data = jsonDecode(response.body);

                      // 🔹 Usa init_point o sandbox_init_point para abrir la WebView
                      final initPoint = data['init_point'] ??
                          data['sandbox_init_point'] ??
                          '';

                      if (initPoint.isNotEmpty) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CheckoutPage(checkoutUrl: initPoint),

                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Error: URL de pago no válida')),
                        );
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                'Error al crear la preferencia: ${response.body}')),
                      );
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error en el pago: $e')),
                    );
                  }
                },
                icon: const Icon(Icons.shopping_cart_checkout_rounded,
                    color: Colors.white),
                label: const Text(
                  'Comprar ahora',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 17),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 🖼 Pantalla de imagen a pantalla completa con zoom
class FullscreenImagePage extends StatelessWidget {
  final String imageUrl;
  final String title;

  const FullscreenImagePage({
    super.key,
    required this.imageUrl,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(title, style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: InteractiveViewer(
          panEnabled: true,
          minScale: 0.8,
          maxScale: 4.0,
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.broken_image,
              color: Colors.white,
              size: 80,
            ),
          ),
        ),
      ),
    );
  }
}
