import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:universal_peace_radio/models/story.model.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8080/api/v1';

  Future<List<PlanetStory>> getPlanets() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/planets'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => PlanetStory.fromMap(json)).toList();
      } else {
        throw Exception('Failed to load planets');
      }
    } catch (e) {
      throw Exception('Failed to load planets: $e');
    }
  }

  Future<PlanetStory> generatePlanet() async {
    try {
      // The returned response can be 200 or 206 (partial content)
      final response = await http.post(Uri.parse('$baseUrl/generate-planet'));
      if (response.statusCode == 200 || response.statusCode == 206) {
        return PlanetStory.fromJson(response.body);
      } else {
        throw Exception('Failed to generate planet');
      }
    } catch (e) {
      throw Exception('Failed to generate planet: $e');
    }
  }
}
