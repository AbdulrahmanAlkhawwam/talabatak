import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/utils/validators.dart';

class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final TextInputAction action;
  final VoidCallback? onSubmitted;

  const PasswordField({
    super.key,
    required this.controller,
    this.action = TextInputAction.done,
    this.onSubmitted,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: widget.controller,
        obscureText: _hidden,
        textInputAction: widget.action,
        autofillHints: const [AutofillHints.password],
        validator: Validators.password,
        onFieldSubmitted: (_) => widget.onSubmitted?.call(),
        decoration: InputDecoration(
          hintText: LocaleKeys.auth_fields_password.tr(),
          suffixIcon: IconButton(
            tooltip: _hidden
                ? LocaleKeys.auth_fields_show_password.tr()
                : LocaleKeys.auth_fields_hide_password.tr(),
            onPressed: () => setState(() => _hidden = !_hidden),
            icon: Icon(_hidden ? LucideIcons.eye : LucideIcons.eyeOff),
          ),
        ),
      );
}

class PhoneField extends StatelessWidget {
  final TextEditingController controller;

  const PhoneField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.telephoneNumber],
        maxLength: 10,
        validator: Validators.phone,
        // Phone numbers read left to right in Arabic too.
        textDirection: ui.TextDirection.ltr,
        // A plain hint like the other fields; the error explains the 09… format.
        decoration: InputDecoration(
          hintText: LocaleKeys.auth_fields_phone.tr(),
          counterText: '',
        ),
      );
}

/// Full-width button that shows a spinner while [busy].
class SubmitButton extends StatelessWidget {
  final String label;
  final bool busy;
  final VoidCallback onPressed;

  const SubmitButton({super.key, required this.label, required this.busy, required this.onPressed});

  /// A pill narrower than the fields, centred, as in the design.
  @override
  Widget build(BuildContext context) => FractionallySizedBox(
        widthFactor: 0.8,
        child: FilledButton(
          onPressed: busy ? null : onPressed,
          child: busy
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : Text(label),
        ),
      );
}
