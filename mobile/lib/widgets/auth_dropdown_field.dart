import 'package:flutter/material.dart';

import '../config/auth_colors.dart';

/// Liste déroulante des formulaires d'inscription (équivalent des <select> web).
class AuthDropdownField extends StatelessWidget {
  const AuthDropdownField({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.hint = 'Sélectionnez',
    this.error,
    this.isRequired = false,
    this.enabled = true,
    this.borderRadius = 6,
    super.key,
  });

  final String label;
  final List<String> options;

  /// Valeur choisie, ou chaîne vide si rien n'est sélectionné.
  final String value;
  final ValueChanged<String> onChanged;
  final String hint;
  final String? error;
  final bool isRequired;
  final bool enabled;

  /// Rayon des coins (6 px sur Auth.css, 8 px sur le profil organisation).
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final hasError = error != null && error!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            children: [
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: AuthColors.error),
                ),
            ],
          ),
          style: const TextStyle(
            color: AuthColors.textMain,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: enabled ? AuthColors.bgWhite : AuthColors.bgBeigeSubtle,
            border: Border.all(
              color: hasError ? AuthColors.error : AuthColors.border,
            ),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: options.contains(value) ? value : null,
              isExpanded: true,
              isDense: true,
              hint: Text(
                hint,
                style: TextStyle(
                  color: AuthColors.textMuted.withValues(alpha: 0.78),
                  fontSize: 14,
                ),
              ),
              style: TextStyle(
                color: enabled ? AuthColors.textMain : AuthColors.textMuted,
                fontSize: 14,
              ),
              icon: const Icon(
                Icons.expand_more,
                color: AuthColors.textMuted,
                size: 20,
              ),
              items: [
                for (final option in options)
                  DropdownMenuItem(
                    value: option,
                    child: Text(option, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: enabled
                  ? (selected) {
                      if (selected != null) onChanged(selected);
                    }
                  : null,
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
