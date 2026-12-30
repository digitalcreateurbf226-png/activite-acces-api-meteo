                                     Application Flutter – Météo en direct
                    Activité n°4 - Développement mobile, niveau approfondi
Sujet : Accès à l'API OpenWeather pour consulter les données météorologiques.
1.	Présentation du projet
Cette application mobile Flutter permet de consulter les conditions météorologiques d'une ville en temps réel grâce à l'API REST OpenWeather.
Elle a été réalisée dans le cadre de l'activité pratique n°4 du cours de Développement Mobile Niveau approfondi.
2.	Fonctionnalités

	Recherche météorologique par nom de ville.
	Affichage de la température actuelle et de la température ressentie.
	Affichage de la température minimale et maximale.
	Présentation de l'humidité, de la pression atmosphérique et de la visibilité.
	Affichage de la vitesse et de la direction du vent.
	Affichage des heures de lever et de coucher du soleil.
	Historique des cinq dernières villes recherchées.
	Gestion des erreurs réseau et des erreurs de l'API.
	Interface avec dégradé dynamique et animations.

3.	 Architecture du projet
Le projet suit une architecture MVC avec Provider :
	lib/
	main.dart
	models/ : weather_model.dart
	views/ : weather_view.dart
	controllers/ : weather_controller.dart
	services/ : weather_service.dart
	utils/ : weather_utils.dart
	widgets/ : weather_widgets.dart
Models : représentation et conversion des données météorologiques.
Views : interface utilisateur.
Controllers : gestion de l'état avec ChangeNotifier.
Services : communication HTTP avec OpenWeather.
Utils : fonctions de formatage et d'aide.
Widgets : composants graphiques réutilisables.

4.	 Technologies utilisées

	Le Flutter et Dart
	L’API OpenWeather
	Le http
	Le Provider
	L’Intl
	Le Flutter Animate
	Le Flutter Dotenv

5.	 Installation et configuration
Prérequis
Installation
	Récupérer le projet.
	Ouvrir le dossier du projet dans VS Code.
	Installer les dépendances :
flutter pub get
	Copier le fichier .env.example et créer un fichier nommé .env à la racine du projet.
	Ajouter sa propre clé API dans le fichier .env :
	OPENWEATHER_API_KEY=votre_cle_api
	Lancer l'application : flutter run

6.	Vérification
Les vérifications réalisées sur le projet comprennent :
	flutter analyze : aucune erreur détectée.
	flutter test : 12 tests automatisés réussis.
	Tests du modèle météorologique.
	Tests du service HTTP avec des réponses simulées.
	Tests du contrôleur et de l'historique des recherches.
	Test de démarrage de l'interface.
	Exécution sur un téléphone Android physique.
	Recherche de plusieurs villes et utilisation de l'historique.

7.	 Conclusion
Cette activité a permis de mettre en pratique les appels HTTP, le parsing JSON, l'architecture MVC, la gestion d'état avec Provider et la création d'une interface Flutter animée.
Le projet a été analysé, testé et exécuté sur un appareil Android physique.
