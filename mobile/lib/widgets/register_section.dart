import 'package:flutter/material.dart';

import '../config/auth_colors.dart';

/// Bloc d'un formulaire d'inscription : titre de section en vert
/// (majuscules), champs espacés, ligne de séparation en dessous.
class RegisterSection extends StatelessWidget {
  const RegisterSection({
    required this.title,
    required this.children,
    super.key,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 18),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AuthColors.sectionDivider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AuthColors.registerGreen,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          for (final child in children) ...[const SizedBox(height: 15), child],
        ],
      ),
    );
  }
}

/// Case à cocher "Afficher les mots de passe".
class ShowPasswordToggle extends StatelessWidget {
  const ShowPasswordToggle({
    required this.value,
    required this.onChanged,
    required this.enabled,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? () => onChanged(!value) : null,
      child: Row(
        children: [
          Checkbox(
            value: value,
            onChanged: enabled
                ? (checked) => onChanged(checked ?? false)
                : null,
            activeColor: AuthColors.registerGreen,
            visualDensity: VisualDensity.compact,
          ),
          const Text(
            'Afficher les mots de passe',
            style: TextStyle(color: Color(0xFF555555), fontSize: 13),
          ),
        ],
      ),
    );
  }
}

/// Case "J'accepte les conditions d'utilisation".
class AcceptTermsCheckbox extends StatelessWidget {
  const AcceptTermsCheckbox({
    required this.value,
    required this.onChanged,
    required this.enabled,
    this.error,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: enabled ? () => onChanged(!value) : null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: value,
                onChanged: enabled
                    ? (checked) => onChanged(checked ?? false)
                    : null,
                activeColor: AuthColors.registerGreen,
                visualDensity: VisualDensity.compact,
              ),
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text.rich(
                    TextSpan(
                      text: "J'accepte les conditions d'utilisation et la politique de confidentialité de DevOnDeck",
                      children: [
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: AuthColors.registerError),
                        ),
                      ],
                    ),
                    style: TextStyle(
                      color: Color(0xFF36493F),
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (error != null && error!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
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
