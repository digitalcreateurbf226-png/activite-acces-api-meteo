import 'package:flutter/foundation.dart';

import '../models/weather_model.dart';
import '../services/weather_service.dart';

enum WeatherStatus { initial, loading, success, error }

class WeatherController extends ChangeNotifier {
  final WeatherService _weatherService;

  WeatherController({WeatherService? weatherService})
    : _weatherService = weatherService ?? WeatherService();

  WeatherStatus _status = WeatherStatus.initial;
  WeatherModel? _weather;
  String? _errorMessage;
  final List<String> _searchHistory = [];

  WeatherStatus get status => _status;
  WeatherModel? get weather => _weather;
  String? get errorMessage => _errorMessage;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);

  bool get isLoading => _status == WeatherStatus.loading;
  bool get hasData => _weather != null;
  bool get hasError => _status == WeatherStatus.error;

  Future<void> fetchWeather(String city) async {
    final searchedCity = city.trim();

    if (searchedCity.isEmpty) {
      _errorMessage = 'Veuillez saisir le nom d’une ville.';
      _status = WeatherStatus.error;
      notifyListeners();
      return;
    }

    _status = WeatherStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _weatherService.getWeather(searchedCity);

      _weather = result;
      _status = WeatherStatus.success;

      // Ajouter la ville à l'historique sans doublon.
      _searchHistory.removeWhere(
        (item) => item.toLowerCase() == result.cityName.toLowerCase(),
      );

      _searchHistory.insert(0, result.cityName);

      // Conserver uniquement les cinq dernières villes.
      if (_searchHistory.length > 5) {
        _searchHistory.removeLast();
      }
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      _status = WeatherStatus.error;
    }

    notifyListeners();
  }
}
