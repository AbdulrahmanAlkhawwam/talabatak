import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/use_cases/register_uc.dart';
import '../bloc/auth_bloc.dart';
import 'auth_layout.dart';
import 'password_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    for (final c in [_first, _last, _phone, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    context.read<AuthBloc>().add(RegisterRequested(RegisterParam(
          firstName: _first.text.trim(),
          lastName: _last.text.trim(),
          phone: _phone.text.trim(),
          password: _password.text,
        )));
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration name(String hint) => InputDecoration(hintText: hint);
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (_, s) => s.message != null,
      listener: (context, s) => context.showError(s.message!),
      child: AuthLayout(
        title: LocaleKeys.auth_register_title.tr(),
        image: 'assets/images/register_dish.png',
        showBack: true,
        children: [
          Form(
            key: _form,
            child: AutofillGroup(
              child: Column(
                children: [
                  TextFormField(
                    controller: _first,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.givenName],
                    validator: Validators.name,
                    decoration: name(LocaleKeys.auth_fields_first_name.tr()),
                  ),
                  const SizedBox(height: Insets.md),
                  TextFormField(
                    controller: _last,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.familyName],
                    validator: Validators.name,
                    decoration: name(LocaleKeys.auth_fields_last_name.tr()),
                  ),
                  const SizedBox(height: Insets.md),
                  PhoneField(controller: _phone),
                  const SizedBox(height: Insets.md),
                  PasswordField(controller: _password, onSubmitted: _submit),
                ],
              ),
            ),
          ),
          const SizedBox(height: Insets.xl),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, s) => SubmitButton(
              label: LocaleKeys.auth_register_button.tr(),
              busy: s.submitting,
              onPressed: _submit,
            ),
          ),
          const SizedBox(height: Insets.sm),
          Center(
            child: TextButton(
              style: TextButton.styleFrom(foregroundColor: context.colors.onSurfaceVariant),
              onPressed: () => context.pop(),
              child: Text(LocaleKeys.auth_register_have_account.tr()),
            ),
          ),
        ],
      ),
    );
  }
}
