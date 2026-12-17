import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/matching_result.dart';

class MatchingService {
  static const String baseUrl = 'http://10.0.2.2:8080/api/organisation/offres';

  Future<List<MatchingResult>> getMatching(int offreId, String token) async {
    final url = Uri.parse('$baseUrl/$offreId/matching');

    final response = await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));

      return data
          .map((item) => MatchingResult.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (response.statusCode == 401) {
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }

    if (response.statusCode == 403) {
      throw Exception('Accès non autorisé.');
    }

    if (response.statusCode == 404) {
      throw Exception('Offre introuvable.');
    }

    throw Exception('Erreur lors de la récupération du matching.');
  }
}
