import 'package:flutter/material.dart';

import '../config/developer_profile_colors.dart';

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
        color: DeveloperProfileColors.white,
        border: Border.all(color: DeveloperProfileColors.cardBorder),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: DeveloperProfileColors.heading,
              fontSize: 20,
              letterSpacing: -0.3,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}
