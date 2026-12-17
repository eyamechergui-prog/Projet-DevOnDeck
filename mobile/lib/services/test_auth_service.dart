
import 'dart:convert';
import 'package:http/http.dart' as http;

class TestAuthService {
  static const String baseUrl =
      'http://10.0.2.2:8080/api/auth';

  Future<String> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (data['role'] != 'ORGANISATION') {
        throw Exception(
          'Veuillez utiliser un compte organisation.',
        );
      }

      final token = data['token'];

      if (token is! String || token.isEmpty) {
        throw Exception('Token JWT introuvable.');
      }

      return token;
    }

    if (response.statusCode == 401) {
      throw Exception(
        'Email ou mot de passe incorrect.',
      );
    }

    if (response.statusCode == 400) {
      throw Exception(
        'Veuillez vérifier vos informations.',
      );
    }

    throw Exception('Erreur de connexion au serveur.');
  }
}
