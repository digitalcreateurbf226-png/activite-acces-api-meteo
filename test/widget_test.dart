import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'package:activite_acces_api/main.dart';
import 'package:activite_acces_api/controllers/weather_controller.dart';

void main() {
  setUp(() async {
    await dotenv.load(fileName: '.env');
  });

  testWidgets('Application météo démarre correctement', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WeatherController(),
        child: const WeatherApp(),
      ),
    );

    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Météo en direct'), findsOneWidget);
    expect(find.text('Découvrez la météo'), findsNWidgets(2));
    expect(
      find.text('Consultez les conditions météorologiques de votre ville.'),
      findsOneWidget,
    );

    await tester.pumpAndSettle();
  });
}
