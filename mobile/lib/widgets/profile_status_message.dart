import 'package:flutter/material.dart';

import '../config/profile_colors.dart';

class ProfileStatusMessage extends StatelessWidget {
  const ProfileStatusMessage({
    required this.message,
    required this.isSuccess,
    this.successColor = ProfileColors.green,
    super.key,
  });

  final String message;
  final bool isSuccess;
  final Color successColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        message,
        style: TextStyle(
          color: isSuccess ? successColor : ProfileColors.error,
          fontSize: 15,
        ),
      ),
    );
  }
}
