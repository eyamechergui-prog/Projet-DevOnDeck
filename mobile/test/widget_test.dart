import 'package:flutter_test/flutter_test.dart';
import 'package:devondeck_mobile/main.dart';

void main() {
  testWidgets('Affichage de la connexion organisation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const DevOnDeckApp());

    expect(find.text('DevOnDeck'), findsOneWidget);

    expect(find.text('Connexion Organisation'), findsOneWidget);

    expect(find.text('Se connecter'), findsOneWidget);
  });
}
