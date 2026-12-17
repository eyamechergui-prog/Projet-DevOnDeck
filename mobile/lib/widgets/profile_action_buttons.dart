import 'package:flutter/material.dart';

import '../config/profile_colors.dart';

class ProfileActionButtons extends StatelessWidget {
  const ProfileActionButtons({
    required this.isWide,
    required this.canSave,
    required this.isSaving,
    required this.onSave,
    required this.onCancel,
    super.key,
  });

  final bool isWide;
  final bool canSave;
  final bool isSaving;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final saveButton = SizedBox(
      width: isWide ? 280 : double.infinity,
      child: _ActionButton(
        label: isSaving ? 'Enregistrement…' : 'Enregistrer les modifications',
        enabled: canSave && !isSaving,
        onPressed: onSave,
        primary: true,
      ),
    );
    final cancelButton = SizedBox(
      width: isWide ? 140 : double.infinity,
      child: _ActionButton(
        label: 'Annuler',
        enabled: !isSaving,
        onPressed: onCancel,
        primary: false,
      ),
    );

    if (isWide) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [saveButton, const SizedBox(width: 12), cancelButton],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [saveButton, const SizedBox(height: 12), cancelButton],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.enabled,
    required this.onPressed,
    required this.primary,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final opacity = enabled ? 1.0 : 0.5;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          decoration: BoxDecoration(
            color: primary ? null : ProfileColors.white,
            gradient: primary
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      ProfileColors.green.withValues(alpha: opacity),
                      ProfileColors.greenEnd.withValues(alpha: opacity),
                    ],
                  )
                : null,
            border: primary
                ? null
                : Border.all(color: ProfileColors.inputBorder),
            borderRadius: BorderRadius.circular(14),
            boxShadow: primary && enabled
                ? [
                    BoxShadow(
                      color: ProfileColors.green.withValues(alpha: 0.16),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: primary ? ProfileColors.white : ProfileColors.green,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
