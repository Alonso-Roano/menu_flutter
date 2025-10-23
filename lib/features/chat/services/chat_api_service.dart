import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatApiService {
  final String _baseUrl = "https://menurag-production.up.railway.app"; 

  Future<String> askQuestion(String question) async {
    final url = Uri.parse('$_baseUrl/ask');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "question": question,
          "include_sources": false,
        }),
      );

      final responseBody = utf8.decode(response.bodyBytes);

      if (response.statusCode == 200) {
        final data = json.decode(responseBody);
        return data['answer'] ?? "No se recibió respuesta.";
      } else {
        try {
          final errorData = json.decode(responseBody);
          return "Error: ${errorData['detail'] ?? 'Error desconocido'}";
        } catch (e) {
          return "Error: ${response.statusCode} - ${response.reasonPhrase}";
        }
      }
    } catch (e) {
      print("Error en ChatApiService: $e");
      return "Error de conexión. ¿Estás conectado a internet?";
    }
  }
}