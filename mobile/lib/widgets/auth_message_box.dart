import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../config/profile_colors.dart';

/// Encadré de message : rouge pour une erreur, vert pour un succès
/// (mêmes couleurs que les messages de la version web).
class AuthMessageBox extends StatelessWidget {
  const AuthMessageBox({required this.message, this.isError = true, super.key});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final textColor = isError ? ProfileColors.error : AuthColors.registerGreen;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isError ? AuthColors.errorBackground : AuthColors.chipBackground,
        border: Border.all(
          color: isError ? AuthColors.errorBorder : AuthColors.chipBorder,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        message,
        style: TextStyle(
          color: textColor,
          fontSize: 14,
          fontWeight: isError ? FontWeight.w400 : FontWeight.w600,
        ),
      ),
    );
  }
}
