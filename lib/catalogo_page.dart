import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'coin_catalog_detail_page.dart';

class CatalogoPage extends StatefulWidget {
  const CatalogoPage({super.key});

  @override
  _CatalogoPageState createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  final supabase = Supabase.instance.client;
  List<dynamic> monedas = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    obtenerMonedas();
  }

  Future<void> obtenerMonedas() async {
    try {
      final List<dynamic> data = await supabase.from('coin_catalog').select();
      setState(() {
        monedas = data;
        cargando = false;
      });
    } catch (e) {
      print('Error al obtener monedas del catálogo: $e');
      setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF955F),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF955F),
        elevation: 0,
        title: const Text(
          'Catálogo de Monedas',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : monedas.isEmpty
              ? const Center(
                  child: Text(
                    'No hay monedas en el catálogo.',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: monedas.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.8,
                      ),
                      itemBuilder: (context, index) {
                        final moneda = monedas[index];
                        final imagenUrl = moneda['imagen_anverso'];

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CoinCatalogDetailPage(moneda: moneda),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.orange, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // 🖼️ Imagen principal de la moneda
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: imagenUrl != null &&
                                            imagenUrl.isNotEmpty
                                        ? Image.network(
                                            imagenUrl,
                                            height: 90,
                                            width: 90,
                                            fit: BoxFit.cover,
                                          )
                                        : Image.network(
                                            'https://via.placeholder.com/90',
                                            height: 90,
                                            width: 90,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    moneda['nombre'] ?? 'Sin nombre',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    moneda['pais'] ?? 'País desconocido',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Año: ${moneda['anio'] ?? '-'}',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    moneda['denominacion'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
    );
  }
}