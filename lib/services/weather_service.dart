import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

class WeatherService {
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  final http.Client _client;
  final String _apiKey;

  WeatherService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey = apiKey ?? dotenv.env['OPENWEATHER_API_KEY'] ?? '';

  Future<WeatherModel> getWeather(String city) async {
    if (_apiKey.isEmpty) {
      throw Exception('Clé API absente. Vérifiez votre fichier .env.');
    }

    try {
      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'q': city,
          'appid': _apiKey,
          'units': 'metric',
          'lang': 'fr',
        },
      );

      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      switch (response.statusCode) {
        case 200:
          final Map<String, dynamic> data = jsonDecode(response.body);
          return WeatherModel.fromJson(data);

        case 401:
          throw Exception('Clé API invalide. Vérifiez votre configuration.');

        case 404:
          throw Exception('Ville "$city" introuvable. Vérifiez l’orthographe.');

        case 429:
          throw Exception('Limite de requêtes atteinte. Réessayez plus tard.');

        default:
          throw Exception('Erreur serveur (${response.statusCode}).');
      }
    } catch (e) {
      if (e.toString().startsWith('Exception:')) {
        rethrow;
      }

      throw Exception(
        'Impossible de contacter le serveur. '
        'Vérifiez votre connexion Internet.',
      );
    }
  }
}
