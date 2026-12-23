// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../models/developer_search_result.dart';

class DeveloperSearchResultCard extends StatelessWidget {
  const DeveloperSearchResultCard({
    required this.developer,
    this.padding = const EdgeInsets.all(22),
    this.onContact,
    super.key,
  });

  final DeveloperSearchResult developer;
  final EdgeInsetsGeometry padding;

  /// Bouton "Contacter" (US-35) : affiché seulement si fourni.
  final VoidCallback? onContact;

  @override
  Widget build(BuildContext context) {
    final matchedLower = developer.matchedCompetences
        .map((c) => c.toLowerCase())
        .toSet();
    final locationText = developer.formattedLocation;

    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AuthColors.webHomeWhite,
        border: Border.all(color: AuthColors.webHomeLine),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A1A1A).withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      developer.fullName,
                      style: const TextStyle(
                        color: AuthColors.webHomeInk,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      developer.title.isNotEmpty
                          ? developer.title
                          : 'Développeur',
                      style: const TextStyle(
                        color: AuthColors.webHomeMuted,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (developer.matchedCompetences.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AuthColors.webHomeBrown,
                        border: Border.all(color: AuthColors.webHomeBrown),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${developer.matchedCompetences.length} correspondante(s)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  if (developer.availability.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AuthColors.webHomeCream,
                        border: Border.all(color: AuthColors.webHomeLine),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        developer.availability,
                        style: const TextStyle(
                          color: AuthColors.webHomeBrown,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          if (locationText.isNotEmpty ||
              developer.experienceLevel.isNotEmpty ||
              developer.yearsOfExperience != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                if (locationText.isNotEmpty)
                  _InfoTag(icon: Icons.location_on_outlined, label: locationText),
                if (developer.experienceLevel.isNotEmpty)
                  _InfoTag(
                    icon: Icons.work_outline,
                    label: developer.experienceLevel,
                  ),
                if (developer.yearsOfExperience != null)
                  _InfoTag(
                    icon: Icons.schedule,
                    label: '${developer.yearsOfExperience} an(s)',
                  ),
              ],
            ),
          ],
          if (developer.bio.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              developer.bio,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AuthColors.webHomeMuted,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ],
          if (developer.competences.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: developer.competences.map((competence) {
                final isMatched = matchedLower.contains(
                  competence.toLowerCase(),
                );
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isMatched
                        ? AuthColors.webHomeBrown
                        : AuthColors.webHomeCream,
                    border: Border.all(
                      color: isMatched
                          ? AuthColors.webHomeBrown
                          : AuthColors.webHomeLine,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    isMatched ? '✓ $competence' : competence,
                    style: TextStyle(
                      color: isMatched
                          ? Colors.white
                          : AuthColors.webHomeInk,
                      fontSize: 12.5,
                      fontWeight: isMatched ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 14),
          const Divider(height: 1, color: AuthColors.webHomeLineSoft),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.mail_outline,
                size: 16,
                color: AuthColors.webHomeMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  developer.email,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AuthColors.webHomeMuted,
                    fontSize: 13,
                  ),
                ),
              ),
              if (onContact != null) ...[
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: onContact,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AuthColors.webHomeBrown,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: const Text(
                    'Contacter',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoTag extends StatelessWidget {
  const _InfoTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AuthColors.webHomeMuted),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: AuthColors.webHomeMuted,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
