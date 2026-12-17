import 'package:flutter/material.dart';

import '../config/profile_colors.dart';

class ProfileCard extends StatelessWidget {
  const ProfileCard({
    required this.title,
    required this.child,
    this.padding = const EdgeInsets.all(32),
    super.key,
  });

  final String title;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: ProfileColors.white,
        border: Border.all(color: ProfileColors.cardBorder),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF134A33).withValues(alpha: 0.08),
            blurRadius: 35,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: ProfileColors.heading,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }
}
