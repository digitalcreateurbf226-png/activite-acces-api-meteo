import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../controllers/weather_controller.dart';
import '../models/weather_model.dart';
import '../utils/weather_utils.dart';
import '../widgets/weather_widgets.dart';

class WeatherView extends StatefulWidget {
  const WeatherView({super.key});

  @override
  State<WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<WeatherView>
    with SingleTickerProviderStateMixin {
  final TextEditingController _cityController = TextEditingController();

  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  DateTime? _lastUpdated;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _cityController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _searchWeather() {
    FocusScope.of(context).unfocus();
    _performSearch(_cityController.text);
  }

  void _retrySearch() {
    _performSearch(_cityController.text);
  }

  Future<void> _performSearch(String city) async {
    await context.read<WeatherController>().fetchWeather(city);

    if (!mounted) return;

    final controller = context.read<WeatherController>();

    if (controller.status == WeatherStatus.success) {
      setState(() {
        _lastUpdated = DateTime.now();
      });

      _fadeController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherController>(
      builder: (context, controller, child) {
        final weather = controller.weather;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Météo en direct',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Découvrez la météo',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF17324D),
                    ),
                  ).animate().fadeIn().slideX(begin: -0.1),

                  const SizedBox(height: 8),

                  const Text(
                    'Consultez les conditions météorologiques de votre ville.',
                    style: TextStyle(color: Colors.blueGrey),
                  ),

                  const SizedBox(height: 22),

                  WeatherSearchBar(
                    controller: _cityController,
                    onSearch: _searchWeather,
                    suggestions: controller.searchHistory,
                    isLoading: controller.isLoading,
                  ),

                  const SizedBox(height: 24),

                  if (controller.isLoading)
                    const SizedBox(height: 300, child: WeatherLoadingWidget())
                  else if (controller.hasError)
                    SizedBox(
                      height: 300,
                      child: WeatherErrorWidget(
                        message:
                            controller.errorMessage ??
                            'Une erreur est survenue.',
                        onRetry: _retrySearch,
                      ),
                    )
                  else if (weather != null)
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: _buildWeatherContent(weather),
                    )
                  else
                    const SizedBox(height: 300, child: WeatherInitialWidget()),

                  const SizedBox(height: 20),

                  const Center(
                    child: Text(
                      'Weather data provided by OpenWeather',
                      style: TextStyle(fontSize: 11, color: Colors.blueGrey),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWeatherContent(WeatherModel weather) {
    final colors = WeatherUtils.getGradientColors(weather.iconCode);

    final updateText = _lastUpdated == null
        ? ''
        : DateFormat('EEEE d MMMM yyyy à HH:mm', 'fr_FR').format(_lastUpdated!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 900),
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.location_on, color: Colors.white),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      '${weather.cityName}, ${weather.country}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                updateText,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),

              const SizedBox(height: 18),

              Text(
                WeatherUtils.getWeatherEmoji(weather.iconCode),
                style: const TextStyle(fontSize: 75),
              ).animate().fadeIn().scale(),

              const SizedBox(height: 10),

              Text(
                WeatherUtils.formatTemp(weather.temperature),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 55,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                WeatherUtils.capitalize(weather.description),
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),

              const SizedBox(height: 18),

              Text(
                'Ressenti : ${WeatherUtils.formatTemp(weather.feelsLike)}',
                style: const TextStyle(color: Colors.white),
              ),

              const SizedBox(height: 8),

              Text(
                'Min : ${WeatherUtils.formatTemp(weather.tempMin)}'
                '     Max : ${WeatherUtils.formatTemp(weather.tempMax)}',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'Détails météorologiques',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Color(0xFF17324D),
          ),
        ),

        const SizedBox(height: 14),

        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.9,
          children: [
            WeatherDetailCard(
              icon: Icons.water_drop,
              label: 'Humidité',
              value: '${weather.humidity} %',
            ),

            WeatherDetailCard(
              icon: Icons.air,
              label: 'Vent',
              value:
                  '${weather.windSpeed} m/s\n'
                  '${WeatherUtils.getWindDirection(weather.windDegree)}',
            ),

            WeatherDetailCard(
              icon: Icons.compress,
              label: 'Pression',
              value: '${weather.pressure} hPa',
            ),

            WeatherDetailCard(
              icon: Icons.visibility,
              label: 'Visibilité',
              value: WeatherUtils.formatVisibility(weather.visibility),
            ),
          ],
        ),

        const SizedBox(height: 24),

        const Text(
          'Soleil',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Color(0xFF17324D),
          ),
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: WeatherDetailCard(
                icon: Icons.wb_sunny_outlined,
                label: 'Lever du soleil',
                value: WeatherUtils.formatTime(weather.sunrise),
                iconColor: Colors.orange,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: WeatherDetailCard(
                icon: Icons.nights_stay_outlined,
                label: 'Coucher du soleil',
                value: WeatherUtils.formatTime(weather.sunset),
                iconColor: Colors.deepPurple,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
