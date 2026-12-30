import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'controllers/weather_controller.dart';
import 'views/weather_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Chargement de la clé API depuis le fichier .env
  await dotenv.load(fileName: '.env');

  // Initialisation du formatage des dates en français
  await initializeDateFormatting('fr_FR', null);

  // Orientation de l'application
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Personnalisation de la barre de statut Android
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => WeatherController(),
      child: const WeatherApp(),
    ),
  );
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Météo en direct',
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR'), Locale('en', 'US')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F8FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF4F8FC),
          foregroundColor: Color(0xFF17324D),
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const WeatherView(),
    );
  }
}
