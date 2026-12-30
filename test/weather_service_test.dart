import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:activite_acces_api/services/weather_service.dart';

void main() {
  group('WeatherService', () {
    test('retourne les données météo lorsque le serveur répond 200', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['q'], 'Ouagadougou');
        expect(request.url.queryParameters['units'], 'metric');
        expect(request.url.queryParameters['lang'], 'fr');

        return http.Response(
          jsonEncode({
            'name': 'Ouagadougou',
            'sys': {
              'country': 'BF',
              'sunrise': 1767078000,
              'sunset': 1767121200,
            },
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
          }),
          200,
        );
      });

      final service = WeatherService(client: client, apiKey: 'cle_test');

      final result = await service.getWeather('Ouagadougou');

      expect(result.cityName, 'Ouagadougou');
      expect(result.temperature, 30.5);

      client.close();
    });

    test('signale une ville introuvable avec le code 404', () async {
      final client = MockClient((request) async {
        return http.Response('{"cod":"404","message":"city not found"}', 404);
      });

      final service = WeatherService(client: client, apiKey: 'cle_test');

      expect(
        () => service.getWeather('VilleInconnue'),
        throwsA(predicate((error) => error.toString().contains('introuvable'))),
      );

      client.close();
    });

    test('signale une clé API invalide avec le code 401', () async {
      final client = MockClient((request) async {
        return http.Response('{"message":"Invalid API key"}', 401);
      });

      final service = WeatherService(client: client, apiKey: 'cle_test');

      expect(
        () => service.getWeather('Ouagadougou'),
        throwsA(
          predicate((error) => error.toString().contains('Clé API invalide')),
        ),
      );

      client.close();
    });

    test('signale une erreur serveur avec le code 500', () async {
      final client = MockClient((request) async {
        return http.Response('Erreur serveur', 500);
      });

      final service = WeatherService(client: client, apiKey: 'cle_test');

      expect(
        () => service.getWeather('Ouagadougou'),
        throwsA(
          predicate(
            (error) => error.toString().contains('Erreur serveur (500)'),
          ),
        ),
      );

      client.close();
    });
  });
}
