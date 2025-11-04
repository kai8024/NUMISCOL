import 'dart:convert';
import 'package:http/http.dart' as http;

class MercadoPagoService {
  static const String baseUrl = "http://localhost:3000"; // ⚠️ Cambia si estás en dispositivo físico

  static Future<String?> crearPreferencia({
    required String title,
    required int quantity,
    required double price,
  }) async {
    final url = Uri.parse('$baseUrl/crear_preferencia');
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "title": title,
        "quantity": quantity,
        "price": price,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["id"];
    } else {
      print("Error: ${response.body}");
      return null;
    }
  }
}