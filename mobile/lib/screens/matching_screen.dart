import 'package:flutter/material.dart';

import '../models/matching_result.dart';
import '../services/matching_service.dart';
import '../widgets/matching_card.dart';

class MatchingScreen extends StatefulWidget {
  final int offreId;
  final String titreOffre;
  final String token;

  const MatchingScreen({
    super.key,
    required this.offreId,
    required this.titreOffre,
    required this.token,
  });

  @override
  State<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends State<MatchingScreen> {
  final MatchingService _matchingService = MatchingService();

  late Future<List<MatchingResult>> _matchingFuture;

  @override
  void initState() {
    super.initState();
    _matchingFuture = _matchingService.getMatching(
      widget.offreId,
      widget.token,
    );
  }

  void _refreshMatching() {
    setState(() {
      _matchingFuture = _matchingService.getMatching(
        widget.offreId,
        widget.token,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        title: const Text('Matching'),
        backgroundColor: const Color(0xFF146C43),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _refreshMatching,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: FutureBuilder<List<MatchingResult>>(
        future: _matchingFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.green),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 50,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      snapshot.error.toString().replaceFirst('Exception: ', ''),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _refreshMatching,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            );
          }

          final results = snapshot.data ?? [];

          if (results.isEmpty) {
            return const Center(child: Text('Aucun profil trouvé.'));
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.titreOffre.trim(),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${results.length} profils trouvés',
                      style: const TextStyle(color: Colors.grey, fontSize: 15),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    return MatchingCard(result: results[index]);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
