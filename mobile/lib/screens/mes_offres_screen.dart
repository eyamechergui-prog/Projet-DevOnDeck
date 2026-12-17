import 'package:flutter/material.dart';

import '../models/offre.dart';
import '../services/offre_service.dart';
import 'matching_screen.dart';

class MesOffresScreen extends StatefulWidget {
  final String token;

  const MesOffresScreen({super.key, required this.token});

  @override
  State<MesOffresScreen> createState() => _MesOffresScreenState();
}

class _MesOffresScreenState extends State<MesOffresScreen> {
  final OffreService _offreService = OffreService();

  late Future<List<Offre>> _offresFuture;

  @override
  void initState() {
    super.initState();
    _offresFuture = _offreService.getMesOffres(widget.token);
  }

  void _refreshOffres() {
    setState(() {
      _offresFuture = _offreService.getMesOffres(widget.token);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        title: const Text('Mes offres'),
        backgroundColor: const Color(0xFF146C43),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _refreshOffres,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: FutureBuilder<List<Offre>>(
        future: _offresFuture,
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
                    ElevatedButton(
                      onPressed: _refreshOffres,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            );
          }

          final offres = snapshot.data ?? [];

          if (offres.isEmpty) {
            return const Center(child: Text('Aucune offre publiée.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: offres.length,
            itemBuilder: (context, index) {
              final offre = offres[index];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offre.titre.trim(),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(offre.description),
                      const SizedBox(height: 12),
                      const Text(
                        'Compétences requises',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: offre.competences
                            .map(
                              (competence) => Chip(
                                label: Text(competence),
                                backgroundColor: const Color(0xFFE8F5E9),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF146C43),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(14),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MatchingScreen(
                                  offreId: offre.id,
                                  titreOffre: offre.titre,
                                  token: widget.token,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.groups),
                          label: const Text('Voir les profils compatibles'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
