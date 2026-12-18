import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../config/profile_colors.dart';

/// Logo texte "DevOnDeck" et slogan, comme sur la version web.
class DevOnDeckBrand extends StatelessWidget {
  const DevOnDeckBrand({this.fontSize = 38, super.key});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'DevOnDeck',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: ProfileColors.green,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Le recrutement tech, pensé autrement.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AuthColors.slogan,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
