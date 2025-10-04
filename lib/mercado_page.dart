import 'package:flutter/material.dart';

class MercadoPage extends StatelessWidget {
  const MercadoPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 🔹 Lista temporal (esto luego vendrá de Supabase)
    final monedas = [
      {"nombre": "Moneda 50 pesos", "img": "assets/images/50pesos.png"},
      {"nombre": "Moneda 100 pesos", "img": "assets/images/100pesos.png"},
      {"nombre": "Moneda 200 pesos", "img": "assets/images/200pesos.png"},
      {"nombre": "Moneda 500 pesos", "img": "assets/images/500pesos.png"},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFA35B),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFA35B),
        elevation: 0,
        title: const Text("Mercado", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: monedas.length,
          itemBuilder: (context, index) {
            final moneda = monedas[index];
            return Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(moneda["img"]!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 4),
                Text(moneda["nombre"]!, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("Ver"),
                )
              ],
            );
          },
        ),
      ),
    );
  }
}
