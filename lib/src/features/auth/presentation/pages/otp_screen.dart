import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/env.dart';
import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../bloc/auth_bloc.dart';
import 'auth_layout.dart';
import 'password_field.dart';

/// Six boxes for the code sent by text message after signing up.
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const _length = 6;
  final _code = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _code.addListener(() {
      setState(() {});
      if (_code.text.length == _length) _submit();
    });
    // The sign-up that opened this screen may have brought a demo code.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final code = context.read<AuthBloc>().state.demoCode;
      if (mounted && code != null) _showCode(code);
    });
  }

  /// The demo server sends no text message, so its code is shown here instead.
  void _showCode(String code) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 12),
        content: Row(
          children: [
            Icon(LucideIcons.messageSquareText, color: context.colors.onInverseSurface),
            const SizedBox(width: Insets.md),
            Expanded(
              child: Text(
                LocaleKeys.auth_otp_demo_code.tr(args: [code]),
                style: TextStyle(
                  color: context.colors.onInverseSurface,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: LocaleKeys.auth_otp_fill.tr(),
          onPressed: () => _code.text = code,
        ),
      ));
  }

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    if (_code.text.length != _length) return;
    context.read<AuthBloc>().add(OtpSubmitted(_code.text));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final phone = auth.user?.displayPhone ?? '';
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (_, s) => s.message != null || s.codeSent,
      listener: (context, s) {
        if (s.message != null) {
          context.showError(s.message!);
        } else if (s.demoCode != null) {
          _showCode(s.demoCode!);
        } else {
          context.showSuccess(LocaleKeys.auth_otp_resent.tr());
        }
        _code.clear();
        _focus.requestFocus();
      },
      child: AuthLayout(
        title: LocaleKeys.auth_otp_title.tr(),
        subtitle: LocaleKeys.auth_otp_body.tr(args: [phone]),
        children: [
          GestureDetector(
            onTap: _focus.requestFocus,
            child: Stack(
              children: [
                // The real input is invisible; the boxes only draw its text.
                Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: _code,
                    focusNode: _focus,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(_length),
                    ],
                  ),
                ),
                Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Row(
                    children: [
                      for (var i = 0; i < _length; i++) ...[
                        if (i > 0) const SizedBox(width: Insets.sm),
                        Expanded(child: _box(context, i)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (Env.demo) ...[
            const SizedBox(height: Insets.lg),
            DemoHint(LocaleKeys.auth_demo_otp.tr()),
          ],
          const SizedBox(height: Insets.xl),
          SubmitButton(
            label: LocaleKeys.auth_otp_verify.tr(),
            busy: auth.submitting,
            onPressed: _submit,
          ),
          const SizedBox(height: Insets.sm),
          Center(
            child: TextButton.icon(
              onPressed: auth.submitting
                  ? null
                  : () => context.read<AuthBloc>().add(CodeResendRequested()),
              icon: const Icon(LucideIcons.refreshCw, size: 18),
              label: Text(LocaleKeys.auth_otp_resend.tr()),
            ),
          ),
          Center(
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: context.colors.onSurfaceVariant),
              onPressed: () => context.read<AuthBloc>().add(LogoutRequested()),
              child: Text(LocaleKeys.auth_otp_change_number.tr()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(BuildContext context, int index) {
    final text = _code.text;
    final active = _focus.hasFocus &&
        (index == text.length || (index == _length - 1 && text.length == _length));
    final colors = context.colors;
    return AspectRatio(
      aspectRatio: 0.85,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? colors.primaryContainer : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Radii.md),
          border: Border.all(
            color: active ? colors.primary : colors.outlineVariant,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Text(
          index < text.length ? text[index] : '',
          style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
