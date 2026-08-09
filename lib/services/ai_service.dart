import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AiService {
  static String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';

  static Future<String> analyzeClothing(Uint8List imageBytes) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-3.6-flash',
        apiKey: _apiKey,
      );

      // El nuevo prompt exigiendo los 5 datos clave
      final prompt = TextPart(
          'Eres un experto en moda y personal shopper. Analiza esta prenda de ropa. '
          'Devuélveme SOLO 5 datos separados estrictamente por el símbolo "|" en este orden exacto:\n'
          '1. Categoría (ej. Pantalón cargo, Camiseta oversize)\n'
          '2. Color principal\n'
          '3. Estilo (ej. Streetwear, Casual, Y2K)\n'
          '4. Marca (Si ves el logo o reconoces la prenda dinos la marca. Si no, pon "Desconocida")\n'
          '5. Link (Si sabes qué modelo exacto es, pon una URL real de compra. Si no, devuelve "Sin link").\n'
          'No digas nada más, solo los 5 datos separados por |.'
      );

      final imagePart = DataPart('image/jpeg', imageBytes);

      final response = await model.generateContent([
        Content.multi([prompt, imagePart])
      ]);

      return response.text ?? 'Error|Error|Error|Error|Error';
    } catch (e) {
      return 'Fallo|Fallo|Fallo|Fallo|Fallo';
    }
  }
}