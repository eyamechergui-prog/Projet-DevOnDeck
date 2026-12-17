import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/offre.dart';

class OffreService {
  static const String baseUrl = 'http://10.0.2.2:8080/api/organisation/offres';

  Future<List<Offre>> getMesOffres(String token) async {
    final response = await http
        .get(
          Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));

      return data
          .map((item) => Offre.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Session expirée.');
    }

    if (response.statusCode == 403) {
      throw Exception('Accès non autorisé.');
    }

    throw Exception('Impossible de récupérer les offres.');
  }
}
