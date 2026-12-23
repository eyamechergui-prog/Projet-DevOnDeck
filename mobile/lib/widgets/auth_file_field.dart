import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../models/selected_file.dart';

/// Champ "choisir un fichier" (photo, logo, CV) des formulaires d'inscription.
/// Reprend la zone `.auth-upload` de Auth.css.
class AuthFileField extends StatelessWidget {
  const AuthFileField({
    required this.label,
    required this.file,
    required this.onPick,
    required this.onClear,
    this.error,
    this.enabled = true,
    super.key,
  });

  final String label;
  final SelectedFile? file;
  final VoidCallback onPick;
  final VoidCallback onClear;
  final String? error;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final hasError = error != null && error!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AuthColors.textMain,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        CustomPaint(
          foregroundPainter: const _DashedRoundedBorderPainter(
            color: AuthColors.borderHover,
            radius: 6,
          ),
          child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AuthColors.bgBeigeSubtle,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              OutlinedButton(
                onPressed: enabled ? onPick : null,
                style: OutlinedButton.styleFrom(
                  backgroundColor: AuthColors.bgWhite,
                  foregroundColor: AuthColors.textMain,
                  side: const BorderSide(color: AuthColors.border),
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: Text(
                  file == null ? 'Choisir un fichier' : 'Changer',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (file != null) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    file!.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AuthColors.accent,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: enabled ? onClear : null,
                  icon: const Icon(Icons.close, size: 16),
                  tooltip: 'Retirer le fichier',
                  color: AuthColors.textMuted,
                  visualDensity: VisualDensity.compact,
                ),
              ] else
                const Expanded(
                  child: Text(
                    'Aucun fichier sélectionné',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AuthColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
        ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              error!,
              style: const TextStyle(
                color: AuthColors.error,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}

/// Bordure pointillée (Auth.css : `border: 1px dashed var(--border-hover)`).
class _DashedRoundedBorderPainter extends CustomPainter {
  const _DashedRoundedBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;
  static const double dashLength = 5;
  static const double gapLength = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
