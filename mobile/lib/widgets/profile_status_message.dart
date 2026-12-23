import 'package:flutter/material.dart';

import '../config/auth_colors.dart';

class ProfileStatusMessage extends StatelessWidget {
  const ProfileStatusMessage({
    required this.message,
    required this.isSuccess,
    this.successColor = AuthColors.webHomeBrown,
    this.errorColor = AuthColors.error,
    super.key,
  });

  final String message;
  final bool isSuccess;
  final Color successColor;
  final Color errorColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        message,
        style: TextStyle(
          color: isSuccess ? successColor : errorColor,
          fontSize: 15,
        ),
      ),
    );
  }
}
