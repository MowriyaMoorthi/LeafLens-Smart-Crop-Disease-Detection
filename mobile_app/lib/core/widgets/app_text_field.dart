import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// A reusable text input field used across the app (login, register,
/// farm name entry, chatbot text box, etc.) instead of raw
/// `TextFormField` on every screen.
///
/// Beginner note:
/// This wraps Flutter's built-in `TextFormField` and adds:
/// - A built-in "show/hide password" eye icon when `obscureText` is
///   used (so we don't rebuild that logic on every password field).
/// - Consistent label/hint styling (via the app-wide
///   `InputDecorationTheme` set in app_theme.dart).
///
/// Example usage (used from Module 4's Login screen onward):
/// ```dart
/// AppTextField(
///   label: 'Email',
///   controller: emailController,
///   keyboardType: TextInputType.emailAddress,
/// )
///
/// AppTextField(
///   label: 'Password',
///   controller: passwordController,
///   obscureText: true, // shows a "show/hide" eye icon automatically
/// )
/// ```
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.prefixIcon,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
  });

  /// Floating label shown above the field, e.g. "Email".
  final String label;

  /// Controls and reads the text the user types. The screen that uses
  /// this widget owns and disposes this controller (standard Flutter
  /// pattern — this widget doesn't create it, just displays it).
  final TextEditingController controller;

  /// Optional placeholder text shown when the field is empty.
  final String? hint;

  /// Set to true for password fields — hides typed characters and
  /// automatically adds a show/hide toggle icon.
  final bool obscureText;

  /// Which on-screen keyboard to show, e.g. `TextInputType.emailAddress`
  /// shows the "@" key, `TextInputType.phone` shows a numeric pad.
  final TextInputType? keyboardType;

  /// Optional validation function. Return an error message string if
  /// invalid, or `null` if the input is valid. Used together with a
  /// surrounding `Form` widget's `validate()` call (Module 4).
  final String? Function(String?)? validator;

  /// Optional icon shown at the start of the field, e.g. Icons.email.
  final IconData? prefixIcon;

  /// Set to false to show the field but prevent editing/interaction.
  final bool enabled;

  /// Prevents keyboard input while allowing an optional tap action.
  final bool readOnly;

  /// Optional action invoked when the field is tapped.
  final VoidCallback? onTap;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  // Tracks whether a password field is currently showing plain text
  // (true) or dots (false). Only relevant when widget.obscureText is
  // true — starts hidden by default, same as most apps.
  bool _isObscured = true;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _isObscured,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      style: const TextStyle(fontSize: 16, color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        prefixIcon: widget.prefixIcon != null ? Icon(widget.prefixIcon) : null,
        // Only password fields (obscureText == true) get the
        // show/hide eye icon — normal fields get no suffix icon.
        suffixIcon: widget.obscureText
            ? IconButton(
                icon: Icon(
                  _isObscured ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.textSecondary,
                ),
                onPressed: () {
                  setState(() => _isObscured = !_isObscured);
                },
              )
            : null,
      ),
    );
  }
}
