import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config/developer_profile_colors.dart';

class ProfileFormField extends StatefulWidget {
  const ProfileFormField({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.error,
    this.maxLength,
    this.hintText,
    this.onSubmitted,
    this.multiline = false,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? error;
  final int? maxLength;
  final String? hintText;
  final ValueChanged<String>? onSubmitted;
  final bool multiline;

  @override
  State<ProfileFormField> createState() => _ProfileFormFieldState();
}

class _ProfileFormFieldState extends State<ProfileFormField> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  void _onFocusChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final hasError = widget.error != null && widget.error!.isNotEmpty;
    final isFocused = _focusNode.hasFocus;
    final borderColor = hasError
        ? DeveloperProfileColors.error
        : isFocused
        ? DeveloperProfileColors.accent
        : DeveloperProfileColors.inputBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            color: DeveloperProfileColors.inputLabel,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: isFocused
                ? DeveloperProfileColors.white
                : DeveloperProfileColors.inputBackground,
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(6),
            boxShadow: isFocused
                ? [
                    BoxShadow(
                      color: DeveloperProfileColors.accent.withValues(
                        alpha: 0.12,
                      ),
                      blurRadius: 0,
                      spreadRadius: 4,
                    ),
                  ]
                : null,
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            maxLength: widget.maxLength,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  required maxLength,
                }) => null,
            minLines: widget.multiline ? 5 : 1,
            maxLines: widget.multiline ? 5 : 1,
            keyboardType: widget.multiline
                ? TextInputType.multiline
                : TextInputType.text,
            textAlignVertical: widget.multiline
                ? TextAlignVertical.top
                : TextAlignVertical.center,
            style: const TextStyle(color: DeveloperProfileColors.text),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: const TextStyle(
                color: DeveloperProfileColors.inputHint,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 16,
              ),
              isDense: true,
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(
            widget.error!,
            style: const TextStyle(
              color: DeveloperProfileColors.error,
              fontSize: 13,
            ),
          ),
        ],
      ],
    );
  }
}
