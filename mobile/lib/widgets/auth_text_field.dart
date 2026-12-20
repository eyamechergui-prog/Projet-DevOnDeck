import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../config/profile_colors.dart';

/// Champ de saisie des écrans de connexion / inscription.
///
/// [compact] = false : style de la page Login (grands champs arrondis).
/// [compact] = true  : style des pages d'inscription (champs plus petits).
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
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? error;
  final bool isRequired;
  final bool obscureText;
  final bool enabled;
  final bool compact;
  final bool multiline;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final hasError = error != null && error!.isNotEmpty;
    final focusColor = compact ? AuthColors.registerGreen : ProfileColors.green;
    final idleColor = compact
        ? AuthColors.registerInputBorder
        : ProfileColors.inputBorder;
    final errorColor = compact ? AuthColors.registerError : ProfileColors.error;
    final radius = BorderRadius.circular(compact ? 8 : 14);

    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label: label, isRequired: isRequired, compact: compact),
        SizedBox(height: compact ? 6 : 10),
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
          autocorrect: !obscureText,
          enableSuggestions: !obscureText,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: TextStyle(
            color: compact ? const Color(0xFF1F2E26) : ProfileColors.text,
            fontSize: compact ? 14 : 16,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: const Color(0xFF7E9087),
              fontSize: compact ? 14 : 16,
            ),
            counterText: '',
            isDense: true,
            filled: true,
            fillColor: compact ? Colors.white : ProfileColors.inputBackground,
            contentPadding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 18,
              vertical: compact ? 12 : 17,
            ),
            border: border(hasError ? errorColor : idleColor),
            enabledBorder: border(hasError ? errorColor : idleColor),
            disabledBorder: border(idleColor),
            focusedBorder: border(
              hasError ? errorColor : focusColor,
              width: 1.6,
            ),
          ),
        ),
        AuthFieldError(message: error, compact: compact),
      ],
    );
  }
}

/// Libellé d'un champ, avec une étoile rouge si le champ est obligatoire.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.label,
    required this.isRequired,
    required this.compact,
  });

  final String label;
  final bool isRequired;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: label,
        children: [
          if (isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(
                color: compact ? AuthColors.registerError : ProfileColors.error,
              ),
            ),
        ],
      ),
      style: TextStyle(
        color: compact ? AuthColors.registerLabel : ProfileColors.inputLabel,
        fontWeight: compact ? FontWeight.w600 : FontWeight.w700,
        fontSize: compact ? 14 : 16,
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
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        message!,
        style: TextStyle(
          color: compact ? AuthColors.registerError : ProfileColors.error,
          fontSize: compact ? 12 : 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
