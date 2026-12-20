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
                  style: TextStyle(color: AuthColors.registerError),
                ),
            ],
          ),
          style: const TextStyle(
            color: AuthColors.registerLabel,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: hasError
                  ? AuthColors.registerError
                  : AuthColors.registerInputBorder,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: options.contains(value) ? value : null,
              isExpanded: true,
              hint: Text(
                hint,
                style: const TextStyle(color: Color(0xFF7E9087), fontSize: 14),
              ),
              style: const TextStyle(color: Color(0xFF1F2E26), fontSize: 14),
              icon: const Icon(Icons.expand_more, color: Color(0xFF7E9087)),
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
