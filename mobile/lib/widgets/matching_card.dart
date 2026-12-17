import 'package:flutter/material.dart';

import '../models/matching_result.dart';

class MatchingCard extends StatelessWidget {
  final MatchingResult result;

  const MatchingCard({super.key, required this.result});

  Color getScoreColor(double? score) {
    if (score == null) return Colors.grey;
    if (score >= 75) return Colors.green;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final score = result.score;
    final color = getScoreColor(score);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 25,
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.person, color: Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result.fullName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        result.title.trim().isEmpty
                            ? 'Développeur'
                            : result.title,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Text(
                  score == null ? 'N/A' : '${score.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (score != null)
              LinearProgressIndicator(
                value: (score / 100).clamp(0.0, 1.0).toDouble(),
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
            const SizedBox(height: 8),
            Text(
              score == null ? 'Score non disponible' : 'Score de compatibilité',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
