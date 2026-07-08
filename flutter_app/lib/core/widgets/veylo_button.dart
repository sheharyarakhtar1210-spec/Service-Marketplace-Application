import 'package:flutter/material.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

enum VeyloButtonType { primary, secondary, outlined, ghost, text }

class VeyloButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final VeyloButtonType type;
  final bool isLoading;
  final bool isFullWidth;
  final Widget? icon;

  const VeyloButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = VeyloButtonType.primary,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Widget buttonChild = isLoading
        ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
        : Row(
            mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                icon!,
                const SizedBox(width: 8),
              ],
              Text(text),
            ],
          );

    Widget button;
    switch (type) {
      case VeyloButtonType.primary:
        button = FilledButton(
          onPressed: isLoading ? null : onPressed,
          child: buttonChild,
        );
        break;
      case VeyloButtonType.secondary:
        button = ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          child: buttonChild,
        );
        break;
      case VeyloButtonType.outlined:
        button = OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          child: buttonChild,
        );
        break;
      case VeyloButtonType.ghost:
      case VeyloButtonType.text:
        button = TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.primary,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: buttonChild,
        );
        break;
    }

    if (isFullWidth) {
      return SizedBox(
        width: double.infinity,
        child: button,
      );
    }
    
    return button;
  }
}
