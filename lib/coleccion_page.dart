import 'package:flutter/material.dart';

class ColeccionPage extends StatelessWidget {
  const ColeccionPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // 🔹 Temporalmente algunas monedas fijas de ejemplo
    final coleccion = [
      "assets/images/50pesos.png",
      "assets/images/100pesos.png",
      "assets/images/200pesos.png",
      "assets/images/500pesos.png",
      "assets/images/1000pesos.png",
      null, // este es el cuadro vacío
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFA35B),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFA35B),
        elevation: 0,
        title: const Text("Mi colección", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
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
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: coleccion.length,
          itemBuilder: (context, index) {
            final moneda = coleccion[index];
            if (moneda == null) {
              return GestureDetector(
                onTap: () {
                  // Aquí luego conectamos con Supabase para agregar
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Agregar nueva moneda")),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.orange, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                  ),
                ),
              );
            }
            return Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.orange, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(moneda, fit: BoxFit.cover),
              ),
            );
          },
        ),
      ),
    );
  }
}
