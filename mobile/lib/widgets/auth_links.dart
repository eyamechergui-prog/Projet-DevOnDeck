import 'package:flutter/material.dart';

import '../config/auth_colors.dart';

/// Lien texte souligné, couleur accent (Auth.css `.auth-footer-link a`,
/// `.auth-inline-btn` et `.auth-toggle-password`).
class AuthInlineButton extends StatelessWidget {
  const AuthInlineButton({
    required this.label,
    required this.onPressed,
    this.fontSize = 14,
    this.textAlign,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final double fontSize;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Text(
        label,
        textAlign: textAlign,
        style: TextStyle(
          color: enabled
              ? AuthColors.accent
              : AuthColors.accent.withValues(alpha: 0.55),
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          height: 1.2,
          decoration: TextDecoration.underline,
          decorationColor: enabled
              ? AuthColors.accent
              : AuthColors.accent.withValues(alpha: 0.55),
          decorationThickness: 1,
        ),
      ),
    );
  }
}

/// Séparateur "ou" avec deux traits fins (Auth.css `.auth-divider`).
class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 18),
      child: Row(
        children: [
          const Expanded(child: Divider(height: 1, color: AuthColors.border)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'ou',
              style: TextStyle(color: AuthColors.textMuted, fontSize: 12),
            ),
          ),
          const Expanded(child: Divider(height: 1, color: AuthColors.border)),
        ],
      ),
    );
  }
}

/// Ligne centrée "Vous n'avez pas de compte ? Créer un compte"
/// (Auth.css `.auth-footer-link`).
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    required this.prompt,
    required this.linkLabel,
    required this.onTap,
    this.fontSize = 14,
    this.topSpacing = 0,
    super.key,
  });

  final String prompt;
  final String linkLabel;
  final VoidCallback? onTap;
  final double fontSize;
  final double topSpacing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topSpacing),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            prompt,
            style: TextStyle(
              color: AuthColors.textMuted,
              fontSize: fontSize,
              height: 1.4,
            ),
          ),
          AuthInlineButton(
            label: linkLabel,
            onPressed: onTap,
            fontSize: fontSize,
          ),
        ],
      ),
    );
  }
}
