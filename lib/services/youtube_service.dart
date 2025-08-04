import 'dart:convert';
import 'package:http/http.dart' as http;

class YoutubeService {
 // static const String apiKey = "AIzaSyD--Ylgg3WZjRHEQ7AMSbIA0F3-JuB1Al4"; // 🔑 Usa tu API Key válida.
  static const String apiKey = "AIzaSyBNKl4B2StAyX2aq_zuRJZApAuPrROyU0w"; // 🔑 Usa tu API Key válida.
  static const String baseUrl = "https://www.googleapis.com/youtube/v3/search";

  /// Busca videos en YouTube según el texto ingresado, con cantidad configurable
  static Future<List<Map<String, String>>> searchVideos(String query, {int maxResults = 50}) async {
    final url = Uri.parse(
      "$baseUrl?part=snippet&type=video&maxResults=$maxResults&q=$query&key=$apiKey",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      // ✅ Evitar error si "items" no está presente o es nulo
      if (data["items"] == null) return [];

      final List items = data["items"];

      return items.map<Map<String, String>>((item) {
        final id = item["id"]?["videoId"] ?? ""; // Maneja valores nulos
        final snippet = item["snippet"] ?? {};

        return {
          "videoId": id,
          "title": snippet["title"] ?? "Sin título",
          "thumbnail": snippet["thumbnails"]?["high"]?["url"] ??
              "https://via.placeholder.com/120x90.png?text=No+Image",
        };
      }).toList();
    } else {
      throw Exception("Error al buscar en YouTube: ${response.statusCode}");
    }
  }
  /// Obtener detalles de un video específico
  static Future<Map<String, String>> getVideoDetails(String videoId) async {
    final url = Uri.parse(
        "https://www.googleapis.com/youtube/v3/videos?part=snippet&id=$videoId&key=$apiKey");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final snippet = data["items"][0]["snippet"];
      return {
        "title": snippet["title"] ?? "",
        "channel": snippet["channelTitle"] ?? "",
      };
    } else {
      throw Exception("Error al obtener detalles del video");
    }
  }

}
