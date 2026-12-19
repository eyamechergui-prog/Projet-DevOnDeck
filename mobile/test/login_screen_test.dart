import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/auth_session.dart';
import 'package:mobile/providers/auth_provider.dart';
import 'package:mobile/screens/login_screen.dart';
import 'package:mobile/services/auth_service.dart';
import 'package:mobile/services/session_storage.dart';
import 'package:provider/provider.dart';

class _MemoryStorage implements SessionStorage {
  @override
  Future<void> save(AuthSession session) async {}

  @override
  Future<AuthSession?> read() async => null;

  @override
  Future<void> clear() async {}
}

Widget _buildApp() {
  final service = AuthService();
  return MultiProvider(
    providers: [
      Provider<AuthService>.value(value: service),
      ChangeNotifierProvider(
        create: (_) => AuthProvider(service, _MemoryStorage()),
      ),
    ],
    child: const MaterialApp(home: LoginScreen()),
  );
}

void main() {
  testWidgets('connexion avec champs vides : affiche les erreurs', (
    tester,
  ) async {
    await tester.pumpWidget(_buildApp());

    await tester.ensureVisible(find.text('Se connecter'));
    await tester.tap(find.text('Se connecter'));
    await tester.pump();

    expect(find.text('Veuillez introduire votre email'), findsOneWidget);
    expect(find.text('Veuillez introduire votre mot de passe'), findsOneWidget);
  });

  testWidgets('connexion avec un email invalide : affiche l\'erreur', (
    tester,
  ) async {
    await tester.pumpWidget(_buildApp());

    await tester.enterText(find.byType(TextField).first, 'pas-un-email');
    await tester.enterText(find.byType(TextField).last, 'secret');
    await tester.ensureVisible(find.text('Se connecter'));
    await tester.tap(find.text('Se connecter'));
    await tester.pump();

    expect(find.text('Adresse email invalide'), findsOneWidget);
  });
}
