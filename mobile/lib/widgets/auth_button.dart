import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../config/profile_colors.dart';

/// Bouton principal des écrans d'authentification.
/// Pendant le chargement il est désactivé (pas de double envoi)
/// et affiche une roue de chargement.
class AuthButton extends StatelessWidget {
  const AuthButton({
    required this.label,
    required this.loadingLabel,
    required this.isLoading,
    required this.onPressed,
    this.compact = false,
    super.key,
  });

  final String label;
  final String loadingLabel;
  final bool isLoading;
  final VoidCallback onPressed;

  /// true : style des pages d'inscription (vert uni), false : style Login (dégradé).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(compact ? 8 : 14);

    return Opacity(
      opacity: isLoading ? 0.6 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: radius,
          child: Ink(
            padding: EdgeInsets.symmetric(vertical: compact ? 14 : 17),
            decoration: BoxDecoration(
              color: compact ? AuthColors.registerGreen : null,
              gradient: compact
                  ? null
                  : const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [ProfileColors.green, ProfileColors.greenEnd],
                    ),
              borderRadius: radius,
              boxShadow: compact || isLoading
                  ? null
                  : [
                      BoxShadow(
                        color: ProfileColors.green.withValues(alpha: 0.18),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading) ...[
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Flexible(
                  child: Text(
                    isLoading ? loadingLabel : label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: compact ? FontWeight.w600 : FontWeight.w700,
                      fontSize: compact ? 15 : 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
