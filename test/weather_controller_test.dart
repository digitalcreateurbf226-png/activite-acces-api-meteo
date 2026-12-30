import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:activite_acces_api/controllers/weather_controller.dart';
import 'package:activite_acces_api/services/weather_service.dart';

Map<String, dynamic> weatherJson(String city) {
  return {
    'name': city,
    'sys': {'country': 'BF', 'sunrise': 1767078000, 'sunset': 1767121200},
    'main': {
      'temp': 30.5,
      'feels_like': 32.0,
      'temp_min': 28.0,
      'temp_max': 33.0,
      'humidity': 45,
      'pressure': 1012,
    },
    'wind': {'speed': 3.5, 'deg': 180},
    'weather': [
      {'description': 'ciel dégagé', 'icon': '01d'},
    ],
    'visibility': 10000,
  };
}

WeatherController createController() {
  final client = MockClient((request) async {
    final city = request.url.queryParameters['q'] ?? '';

    if (city == 'VilleInconnue') {
      return http.Response('{"cod":"404","message":"city not found"}', 404);
    }

    return http.Response(jsonEncode(weatherJson(city)), 200);
  });

  return WeatherController(
    weatherService: WeatherService(client: client, apiKey: 'cle_test'),
  );
}

void main() {
  group('WeatherController', () {
    test('commence dans l’état initial', () {
      final controller = createController();

      expect(controller.status, WeatherStatus.initial);
      expect(controller.weather, isNull);
      expect(controller.errorMessage, isNull);
      expect(controller.searchHistory, isEmpty);
      expect(controller.isLoading, false);
      expect(controller.hasData, false);
      expect(controller.hasError, false);

      controller.dispose();
    });

    test('refuse une recherche vide', () async {
      final controller = createController();

      await controller.fetchWeather('   ');

      expect(controller.status, WeatherStatus.error);
      expect(controller.errorMessage, contains('Veuillez saisir'));
      expect(controller.hasError, true);

      controller.dispose();
    });

    test('récupère correctement la météo', () async {
      final controller = createController();

      await controller.fetchWeather('Ouagadougou');

      expect(controller.status, WeatherStatus.success);
      expect(controller.weather?.cityName, 'Ouagadougou');
      expect(controller.weather?.temperature, 30.5);
      expect(controller.hasData, true);
      expect(controller.errorMessage, isNull);

      controller.dispose();
    });

    test('ajoute les villes à l’historique sans doublon', () async {
      final controller = createController();

      await controller.fetchWeather('Ouagadougou');
      await controller.fetchWeather('Abidjan');
      await controller.fetchWeather('Ouagadougou');

      expect(controller.searchHistory, ['Ouagadougou', 'Abidjan']);

      controller.dispose();
    });

    test('conserve uniquement les cinq dernières villes', () async {
      final controller = createController();

      for (final city in [
        'Ouagadougou',
        'Abidjan',
        'Paris',
        'Londres',
        'Dakar',
        'Bamako',
      ]) {
        await controller.fetchWeather(city);
      }

      expect(controller.searchHistory.length, 5);
      expect(controller.searchHistory.first, 'Bamako');
      expect(controller.searchHistory.last, 'Abidjan');

      controller.dispose();
    });

    test('gère correctement une ville introuvable', () async {
      final controller = createController();

      await controller.fetchWeather('VilleInconnue');

      expect(controller.status, WeatherStatus.error);
      expect(controller.hasError, true);
      expect(controller.errorMessage, contains('introuvable'));

      controller.dispose();
    });
  });
}
