import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Which visual style the button should use.
///
/// Beginner note:
/// An `enum` is just a fixed, named list of options — here, "primary"
/// (solid green, for the main action on a screen, like "Login") and
/// "secondary" (outlined, for a less important action, like "Cancel").
enum AppButtonType { primary, secondary }

/// A reusable button used across the whole app instead of raw
/// `ElevatedButton`/`OutlinedButton` on every screen.
///
/// Why this exists:
/// Screens all over the app need buttons (Login, Register, Save Farm,
/// Send OTP...). If every screen built its own `ElevatedButton` from
/// scratch, changing the loading-spinner behavior or button height
/// later would mean editing dozens of files. `AppButton` centralizes
/// that once, here.
///
/// Example usage (used from Module 4's Login screen onward):
/// ```dart
/// AppButton(
///   label: 'Login',
///   onPressed: () => doLogin(),
///   isLoading: isSubmitting,
/// )
/// ```
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = AppButtonType.primary,
    this.isLoading = false,
    this.icon,
  });

  /// Text shown on the button, e.g. "Login".
  final String label;

  /// Called when the button is tapped. Pass `null` to disable the
  /// button (Flutter automatically greys it out when onPressed is null).
  final VoidCallback? onPressed;

  /// Visual style — solid (primary) or outlined (secondary).
  final AppButtonType type;

  /// When true, shows a small spinner instead of the label and
  /// disables tapping — used while a network request (e.g. login) is
  /// in progress, so the farmer can't accidentally tap twice.
  final bool isLoading;

  /// Optional icon shown before the label, e.g. Icons.camera_alt for
  /// a "Take Photo" button.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    // While loading, we disable the button by passing `null` as
    // onPressed, no matter what the caller originally passed in.
    final effectiveOnPressed = isLoading ? null : onPressed;

    final child = isLoading
        ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    if (type == AppButtonType.secondary) {
      return OutlinedButton(
        onPressed: effectiveOnPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          foregroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: child,
      );
    }

    // Default: primary — picks up the app-wide ElevatedButtonTheme
    // set in app_theme.dart, so no need to repeat styling here.
    return ElevatedButton(onPressed: effectiveOnPressed, child: child);
  }
}
