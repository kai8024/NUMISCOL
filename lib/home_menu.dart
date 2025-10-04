import 'package:flutter/material.dart';

class HomeMenuPage extends StatelessWidget {
  const HomeMenuPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange[300],
      appBar: AppBar(
        title: const Text("¡Bienvenido!"),
        backgroundColor: Colors.orange,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Icon(Icons.person),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Card 1 - Mi colección
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  Image.asset("images/coleccion.jpg", height: 150, fit: BoxFit.cover),
                  const ListTile(
                    title: Text("Ingresar a mi colección"),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent),
                    onPressed: () {
                      Navigator.pushNamed(context, "/coleccion");
                    },
                    child: const Text("Ver más"),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 2 - Mercado
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  Image.asset("images/mercado.jpg", height: 150, fit: BoxFit.cover),
                  const ListTile(
                    title: Text("Mercado"),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent),
                    onPressed: () {
                      Navigator.pushNamed(context, "/mercado");
                    },
                    child: const Text("Ver más"),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 3 - Catálogo
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  Image.asset("images/catalogo.jpg", height: 150, fit: BoxFit.cover),
                  const ListTile(
                    title: Text("Catálogo"),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent),
                    onPressed: () {
                      Navigator.pushNamed(context, "/catalogo");
                    },
                    child: const Text("Ver más"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
