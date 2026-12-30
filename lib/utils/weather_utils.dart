import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeatherUtils {
  WeatherUtils._();

  // Gradients selon les conditions météorologiques
  static List<Color> getGradientColors(String iconCode) {
    if (iconCode.contains('01')) {
      return [const Color(0xFF56CCF2), const Color(0xFF2F80ED)];
    }

    if (iconCode.contains('02') ||
        iconCode.contains('03') ||
        iconCode.contains('04')) {
      return [const Color(0xFF78909C), const Color(0xFF455A64)];
    }

    if (iconCode.contains('09') || iconCode.contains('10')) {
      return [const Color(0xFF4B79A1), const Color(0xFF283E51)];
    }

    if (iconCode.contains('11')) {
      return [const Color(0xFF373B44), const Color(0xFF4286f4)];
    }

    if (iconCode.contains('13')) {
      return [const Color(0xFF83A4D4), const Color(0xFFB6FBFF)];
    }

    if (iconCode.contains('50')) {
      return [const Color(0xFF757F9A), const Color(0xFFD7DDE8)];
    }

    return [const Color(0xFF2193B0), const Color(0xFF6DD5ED)];
  }

  // Emoji représentant le temps
  static String getWeatherEmoji(String iconCode) {
    if (iconCode.startsWith('01')) return '☀️';
    if (iconCode.startsWith('02')) return '🌤️';
    if (iconCode.startsWith('03')) return '☁️';
    if (iconCode.startsWith('04')) return '☁️';
    if (iconCode.startsWith('09')) return '🌧️';
    if (iconCode.startsWith('10')) return '🌦️';
    if (iconCode.startsWith('11')) return '⛈️';
    if (iconCode.startsWith('13')) return '❄️';
    if (iconCode.startsWith('50')) return '🌫️';

    return '🌡️';
  }

  // Formatage de la température
  static String formatTemp(double temperature) {
    return '${temperature.round()}°C';
  }

  // Formatage de l'heure
  static String formatTime(DateTime dateTime) {
    return DateFormat('HH:mm', 'fr_FR').format(dateTime.toLocal());
  }

  // Formatage de la date
  static String formatDate(DateTime dateTime) {
    return DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(dateTime.toLocal());
  }

  // Première lettre en majuscule
  static String capitalize(String text) {
    if (text.isEmpty) return text;

    return text[0].toUpperCase() + text.substring(1);
  }

  // Conversion de la visibilité en kilomètres
  static String formatVisibility(int visibility) {
    return '${(visibility / 1000).toStringAsFixed(1)} km';
  }

  // Conversion de la direction du vent en points cardinaux
  static String getWindDirection(int degree) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];

    final index = ((degree % 360) / 45).round() % 8;
    return directions[index];
  }
}
