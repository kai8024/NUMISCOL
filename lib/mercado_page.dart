import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'add_coin_market_page.dart';
import 'market_coin_detail_page.dart';
import 'edit_coin_market_page.dart'; // nueva pantalla de edición

class MercadoPage extends StatefulWidget {
  const MercadoPage({super.key});

  @override
  _MercadoPageState createState() => _MercadoPageState();
}

class _MercadoPageState extends State<MercadoPage> {
  final supabase = Supabase.instance.client;
  List<dynamic> monedas = [];
  bool mostrarMisMonedas = false;

  @override
  void initState() {
    super.initState();
    obtenerMonedas();
  }

  Future<void> obtenerMonedas() async {
    try {
      final user = supabase.auth.currentUser;
      final List<dynamic> data;

      if (mostrarMisMonedas && user != null) {
        // Solo las monedas del usuario
        data = await supabase
            .from('mercado')
            .select()
            .eq('usuario_id', user.id)
            .order('fecha_publicacion', ascending: false);
      } else {
        // Todas las monedas disponibles
        data = await supabase
            .from('mercado')
            .select()
            .order('fecha_publicacion', ascending: false);
      }

      setState(() {
        monedas = data;
      });
    } catch (e) {
      print('Error al obtener monedas del mercado: $e');
    }
  }

  Future<void> eliminarMoneda(dynamic moneda) async {
    final confirmacion = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar moneda'),
        content: const Text('¿Seguro que deseas eliminar esta publicación?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmacion == true) {
      try {
        await supabase.from('mercado').delete().eq('id', moneda['id']);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Moneda eliminada')),
        );
        obtenerMonedas();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFF955F),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF955F),
        elevation: 0,
        title: const Text(
          'Mercado',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            onPressed: () async {
              if (user == null) return;
              await Navigator.push(
                context,
                MaterialPageRoute(
                builder: (context) => const AddCoinMarketPage()),

              );
              obtenerMonedas();
            },
          ),
          IconButton(
            icon: Icon(
              mostrarMisMonedas ? Icons.list_alt : Icons.person_outline,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                mostrarMisMonedas = !mostrarMisMonedas;
              });
              obtenerMonedas();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: monedas.isEmpty
              ? const Center(
                  child: Text(
                    'No hay monedas disponibles',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: monedas.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.9,
                  ),
                  itemBuilder: (context, index) {
                    final moneda = monedas[index];
                    return Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.orange, width: 2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.network(
                            moneda['imagen_anverso']?.isNotEmpty == true
                                ? moneda['imagen_anverso']
                                : 'https://via.placeholder.com/150',
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.image_not_supported,
                                    size: 60, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            moneda['nombre'] ?? 'Moneda',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            '${moneda['pais'] ?? ''} - ${moneda['anio'] ?? ''}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '\$${moneda['precio']?.toString() ?? '0'} COP',
                            style: const TextStyle(
                                fontSize: 13,
                                color: Colors.green,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          if (mostrarMisMonedas)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.blueAccent),
                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => EditCoinMarketPage(
                                          moneda: moneda,
                                          usuarioId: user!.id,
                                        ),
                                      ),
                                    );
                                    obtenerMonedas();
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.redAccent),
                                  onPressed: () => eliminarMoneda(moneda),
                                ),
                              ],
                            )
                          else
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20)),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        MarketCoinDetailPage(moneda: moneda),
                                  ),
                                );
                              },
                              child: const Text('Ver Detalles'),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
