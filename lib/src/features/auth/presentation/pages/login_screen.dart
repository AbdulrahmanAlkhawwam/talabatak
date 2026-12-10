import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/env.dart';
import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../domain/use_cases/login_uc.dart';
import '../bloc/auth_bloc.dart';
import 'auth_layout.dart';
import 'password_field.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    context.read<AuthBloc>().add(
          LoginRequested(LoginParam(phone: _phone.text.trim(), password: _password.text)),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (_, s) => s.message != null,
      listener: (context, s) => context.showError(s.message!),
      child: AuthLayout(
        title: LocaleKeys.auth_login_title.tr(),
        image: 'assets/images/login_dish.png',
        children: [
          Form(
            key: _form,
            child: AutofillGroup(
              child: Column(
                children: [
                  PhoneField(controller: _phone),
                  const SizedBox(height: Insets.md),
                  PasswordField(controller: _password, onSubmitted: _submit),
                ],
              ),
            ),
          ),
          if (Env.demo) ...[
            const SizedBox(height: Insets.md),
            DemoHint(LocaleKeys.auth_demo_login.tr()),
          ],
          const SizedBox(height: Insets.xl),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, s) => SubmitButton(
              label: LocaleKeys.auth_login_button.tr(),
              busy: s.submitting,
              onPressed: _submit,
            ),
          ),
          const SizedBox(height: Insets.sm),
          Center(
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: context.colors.onSurfaceVariant),
              onPressed: () => context.push(const RegisterScreen()),
              child: Text(LocaleKeys.auth_login_no_account.tr()),
            ),
          ),
        ],
      ),
    );
  }
}
