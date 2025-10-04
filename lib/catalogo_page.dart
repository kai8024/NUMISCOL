import 'package:flutter/material.dart';

class CatalogoPage extends StatelessWidget {
  const CatalogoPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final catalogo = [
      "assets/images/1centavo.png",
      "assets/images/5centavos.png",
      "assets/images/10centavos.png",
      "assets/images/20centavos.png",
      "assets/images/25centavos.png",
      "assets/images/50centavos.png",
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFA35B),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFA35B),
        elevation: 0,
        title: const Text("Catálogo", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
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
          itemCount: catalogo.length,
          itemBuilder: (context, index) {
            return Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.orange, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(catalogo[index], fit: BoxFit.cover),
              ),
            );
          },
        ),
      ),
    );
  }
}
