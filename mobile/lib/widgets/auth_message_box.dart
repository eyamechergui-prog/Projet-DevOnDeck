import 'package:flutter/material.dart';

import '../config/auth_colors.dart';

/// Encadré de message façon Auth.css : rouge très clair pour une erreur,
/// beige pour un succès.
class AuthMessageBox extends StatelessWidget {
  const AuthMessageBox({required this.message, this.isError = true, super.key});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isError ? AuthColors.errorBg : AuthColors.bgBeige,
        border: Border.all(
          color: isError ? AuthColors.errorBorder : AuthColors.border,
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: isError ? AuthColors.error : AuthColors.textMain,
          fontSize: isError ? 13 : 13.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
