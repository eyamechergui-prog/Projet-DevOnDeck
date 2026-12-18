import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../models/selected_file.dart';

/// Champ "choisir un fichier" (photo, logo, CV) des formulaires d'inscription.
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
            color: AuthColors.registerLabel,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: enabled ? onPick : null,
              icon: const Icon(Icons.attach_file, size: 18),
              label: Text(file == null ? 'Choisir un fichier' : 'Changer'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AuthColors.registerGreen,
                side: const BorderSide(color: AuthColors.registerGreen),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(width: 10),
            if (file != null) ...[
              Expanded(
                child: Text(
                  file!.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AuthColors.registerGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                onPressed: enabled ? onClear : null,
                icon: const Icon(Icons.close, size: 18),
                tooltip: 'Retirer le fichier',
                color: AuthColors.registerMuted,
              ),
            ],
          ],
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              error!,
              style: const TextStyle(
                color: AuthColors.registerError,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}
