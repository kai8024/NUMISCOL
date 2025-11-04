import 'package:flutter/material.dart';
import 'package:numiscol/coin_detail_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'add_coin_page.dart';

class ColeccionPage extends StatefulWidget {
  final int coleccionId;

  const ColeccionPage({super.key, required this.coleccionId});

  @override
  _ColeccionPageState createState() => _ColeccionPageState();
}

class _ColeccionPageState extends State<ColeccionPage> {
  final supabase = Supabase.instance.client;
  List<dynamic> monedas = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    obtenerMonedas();
  }

  /// 🔍 Obtiene las monedas de la colección desde Supabase
  Future<void> obtenerMonedas() async {
    try {
      final List<dynamic> data = await supabase
          .from('monedas')
          .select()
          .eq('coleccion_id', widget.coleccionId);

      setState(() {
        monedas = data;
        loading = false;
      });
    } catch (e) {
      debugPrint('❌ Error al obtener monedas: $e');
      setState(() => loading = false);
    }
  }

  /// 📸 Abre la pantalla para agregar una nueva moneda
  void _abrirAddMonedaPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddCoinPage(coleccionId: widget.coleccionId),
      ),
    );
    obtenerMonedas(); // 🔄 Refresca después de volver
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF955F),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF955F),
        elevation: 0,
        title: const Text(
          'Mi colección',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: obtenerMonedas,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: monedas.length + 1, // +1 para el botón de añadir
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                  ),
                  itemBuilder: (context, index) {
                    if (index < monedas.length) {
                      final moneda = monedas[index];
                      return GestureDetector(
                        onTap: () async {
                          final updated = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CoinDetailPage(moneda: moneda),
                            ),
                          );
                          if (updated == true) obtenerMonedas();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.orange, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              moneda['imagen_anverso'] ??
                                  moneda['imagen_reverso'] ??
                                  'https://via.placeholder.com/150',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    } else {
                      // 📸 Último ítem -> botón para añadir una nueva moneda
                      return GestureDetector(
                        onTap: _abrirAddMonedaPage,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            border: Border.all(color: Colors.orange, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.camera_alt,
                              size: 50,
                              color: Colors.orange,
                            ),
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
            ),
    );
  }
}
