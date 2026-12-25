// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../models/candidature_recue.dart';

/// Carte d'une candidature reçue par l'organisation.
/// Même charte que les autres écrans de l'espace organisation
/// (AuthColors : beige, brun, cartes blanches).
class CandidatureRecueCard extends StatelessWidget {
  const CandidatureRecueCard({
    required this.candidature,
    this.onContact,
    super.key,
  });

  final CandidatureRecue candidature;
  final VoidCallback? onContact;

  @override
  Widget build(BuildContext context) {
    final localisation = candidature.formattedLocation;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
              CircleAvatar(
                radius: 23,
                backgroundColor: AuthColors.webHomeBrown,
                child: Text(
                  candidature.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      candidature.fullName,
                      style: const TextStyle(
                        color: AuthColors.webHomeInk,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      candidature.title.isNotEmpty
                          ? candidature.title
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
              if (candidature.availability.isNotEmpty) ...[
                const SizedBox(width: 8),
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
                    candidature.availability,
                    style: const TextStyle(
                      color: AuthColors.webHomeBrown,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              if (candidature.email.isNotEmpty)
                _MetaChip(
                  icon: Icons.mail_outline,
                  label: candidature.email,
                ),
              if (localisation.isNotEmpty)
                _MetaChip(
                  icon: Icons.location_on_outlined,
                  label: localisation,
                ),
              if (candidature.experienceLevel.isNotEmpty)
                _MetaChip(
                  icon: Icons.work_outline,
                  label: candidature.experienceLevel,
                ),
              if (candidature.yearsOfExperience != null)
                _MetaChip(
                  icon: Icons.schedule,
                  label: '${candidature.yearsOfExperience} an(s) d\'exp.',
                ),
            ],
          ),
          if (candidature.bio.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              candidature.bio,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AuthColors.webHomeMuted,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 14),
          const Text(
            'Compétences :',
            style: TextStyle(
              color: AuthColors.webHomeInk,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (candidature.competences.isEmpty)
            const Text(
              'Non renseignées',
              style: TextStyle(
                color: AuthColors.webHomeMuted,
                fontSize: 13,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: candidature.competences
                  .map(
                    (competence) => Container(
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
                        competence,
                        style: const TextStyle(
                          color: AuthColors.webHomeBrown,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AuthColors.webHomeLineSoft),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Offre : ${candidature.offreTitre}',
                style: const TextStyle(
                  color: AuthColors.webHomeInk,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (candidature.formattedDate.isNotEmpty)
                Text(
                  'Postulé le ${candidature.formattedDate}',
                  style: const TextStyle(
                    color: AuthColors.webHomeMuted,
                    fontSize: 12.5,
                  ),
                ),
              if (candidature.statutLabel.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AuthColors.webHomeCream,
                    border: Border.all(color: AuthColors.webHomeLine),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    candidature.statutLabel,
                    style: const TextStyle(
                      color: AuthColors.webHomeBrown,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (onContact != null) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: onContact,
                icon: const Icon(Icons.mail_outline, size: 18),
                label: const Text('Contacter'),
                style: FilledButton.styleFrom(
                  backgroundColor: AuthColors.webHomeBrown,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AuthColors.webHomeMuted),
        const SizedBox(width: 5),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 260),
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AuthColors.webHomeMuted,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
