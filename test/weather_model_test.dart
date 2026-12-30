import 'package:flutter_test/flutter_test.dart';
import 'package:activite_acces_api/models/weather_model.dart';

void main() {
  group('WeatherModel', () {
    test('convertit correctement les données JSON', () {
      final json = {
        'name': 'Ouagadougou',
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

      final weather = WeatherModel.fromJson(json);

      expect(weather.cityName, 'Ouagadougou');
      expect(weather.country, 'BF');
      expect(weather.temperature, 30.5);
      expect(weather.feelsLike, 32.0);
      expect(weather.tempMin, 28.0);
      expect(weather.tempMax, 33.0);
      expect(weather.humidity, 45);
      expect(weather.pressure, 1012);
      expect(weather.windSpeed, 3.5);
      expect(weather.windDegree, 180);
      expect(weather.description, 'ciel dégagé');
      expect(weather.iconCode, '01d');
      expect(weather.visibility, 10000);
      expect(
        weather.sunrise,
        DateTime.fromMillisecondsSinceEpoch(1767078000000),
      );
      expect(
        weather.sunset,
        DateTime.fromMillisecondsSinceEpoch(1767121200000),
      );
    });
  });
}
