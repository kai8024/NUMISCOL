import 'package:flutter/material.dart';

class CoinCatalogDetailPage extends StatelessWidget {
  final Map<String, dynamic> moneda;

  const CoinCatalogDetailPage({super.key, required this.moneda});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF955F),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF955F),
        elevation: 0,
        title: Text(
          moneda['nombre'] ?? 'Detalle de Moneda',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🪙 Imágenes de la moneda
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildImageCard(
                    title: "Anverso",
                    imageUrl: moneda['imagen_anverso'],
                  ),
                  _buildImageCard(
                    title: "Reverso",
                    imageUrl: moneda['imagen_reverso'],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              /// 🧾 Datos de la moneda
              Text(
                moneda['nombre'] ?? 'Sin nombre',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'País: ${moneda['pais'] ?? '-'}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Denominación: ${moneda['denominacion'] ?? '-'}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Año: ${moneda['anio']?.toString() ?? '-'}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Referencia / Código: ${moneda['referencia_codigo'] ?? '-'}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),

              /// 📖 Descripción
              const Text(
                'Descripción:',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange),
              ),
              const SizedBox(height: 4),
              Text(
                moneda['notas'] ?? 'Sin descripción disponible.',
                style: const TextStyle(fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🖼️ Widget auxiliar para mostrar cada imagen con borde y título
  Widget _buildImageCard({required String title, required String? imageUrl}) {
    return Column(
      children: [
        Container(
          width: 130,
          height: 130,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.orange, width: 3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: imageUrl != null && imageUrl.isNotEmpty
                ? Image.network(imageUrl, fit: BoxFit.cover)
                : Image.network('https://via.placeholder.com/150',
                    fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}