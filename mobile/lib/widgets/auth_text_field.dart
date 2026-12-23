import 'package:flutter/material.dart';

import '../config/auth_colors.dart';

/// Champ de saisie des écrans de connexion / inscription.
/// Style plat de Auth.css : bordure fine, coins à 6 px, hauteur 44 px.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.label,
    required this.controller,
    this.hint,
    this.error,
    this.isRequired = false,
    this.obscureText = false,
    this.enabled = true,
    this.compact = false,
    this.multiline = false,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.labelTrailing,
    this.onChanged,
    this.onSubmitted,
    this.borderRadius = 6,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? error;
  final bool isRequired;
  final bool obscureText;
  final bool enabled;

  /// Conservé pour compatibilité : tous les champs auth ont désormais
  /// exactement le même style (celui de Auth.css).
  final bool compact;
  final bool multiline;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  /// Petit widget affiché à droite du libellé (ex : "Afficher le mot de passe").
  final Widget? labelTrailing;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Rayon des coins (6 px sur Auth.css, 8 px sur le profil organisation).
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final hasError = error != null && error!.isNotEmpty;
    final radius = BorderRadius.circular(borderRadius);

    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final borderColor = hasError ? AuthColors.error : AuthColors.border;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: _FieldLabel(label: label, isRequired: isRequired),
            ),
            if (labelTrailing != null) ...[
              const SizedBox(width: 12),
              labelTrailing!,
            ],
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          enabled: enabled,
          obscureText: obscureText,
          maxLength: maxLength,
          minLines: multiline ? 4 : 1,
          maxLines: multiline ? 6 : 1,
          keyboardType:
              keyboardType ??
              (multiline ? TextInputType.multiline : TextInputType.text),
          textInputAction: textInputAction,
          textAlignVertical: multiline ? TextAlignVertical.top : null,
          autocorrect: !obscureText,
          enableSuggestions: !obscureText,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: TextStyle(
            color: enabled ? AuthColors.textMain : AuthColors.textMuted,
            fontSize: 14,
            height: multiline ? 1.5 : null,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: AuthColors.textMuted.withValues(alpha: 0.78),
              fontSize: 14,
            ),
            counterText: '',
            isDense: true,
            filled: true,
            fillColor: enabled ? AuthColors.bgWhite : AuthColors.bgBeigeSubtle,
            constraints: BoxConstraints(minHeight: multiline ? 96 : 44),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: multiline ? 12 : 12.5,
            ),
            border: border(borderColor),
            enabledBorder: border(borderColor),
            disabledBorder: border(borderColor),
            focusedBorder: border(
              hasError ? AuthColors.error : AuthColors.accent,
            ),
          ),
        ),
        AuthFieldError(message: error),
      ],
    );
  }
}

/// Libellé d'un champ, avec une étoile rouge si le champ est obligatoire.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.isRequired});

  final String label;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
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
    );
  }
}

/// Petit message d'erreur affiché sous un champ (rien si [message] est vide).
class AuthFieldError extends StatelessWidget {
  const AuthFieldError({required this.message, this.compact = true, super.key});

  final String? message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        message!,
        style: const TextStyle(
          color: AuthColors.error,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
