import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/utils/validators.dart';
import '../../../home/domain/entities/location.dart';
import '../../../home/domain/entities/user.dart';
import '../../../home/domain/use_cases/edit_account_uc.dart';
import '../../../home/presentation/bloc/user_bloc.dart';
import '../../../home/presentation/pages/map_screen.dart';
import 'location_preview.dart';
import 'password_field.dart' show SubmitButton;
import 'profile_screen.dart' show SectionHeaderPadding;

class EditProfileScreen extends StatefulWidget {
  final User user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _first = TextEditingController(text: widget.user.firstName);
  late final _last = TextEditingController(text: widget.user.lastName);
  late LocalLocation? _location = widget.user.location;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final picked = await context.push<LocalLocation>(MapScreen(initial: _location));
    if (picked != null) setState(() => _location = picked);
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    context.read<UserBloc>().add(ProfileUpdated(EditAccountParam(
          firstName: _first.text.trim(),
          lastName: _last.text.trim(),
          location: _location,
        )));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserBloc, UserState>(
      listenWhen: (_, s) => s.message != null || s.saved,
      listener: (context, s) {
        if (s.message != null) return context.showError(s.message!);
        context.showSuccess(LocaleKeys.profile_saved.tr());
        context.pop();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(LocaleKeys.profile_edit.tr())),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              TextFormField(
                controller: _first,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                validator: Validators.name,
                decoration: InputDecoration(
                  labelText: LocaleKeys.auth_fields_first_name.tr(),
                  prefixIcon: const Icon(LucideIcons.user),
                ),
              ),
              const SizedBox(height: Insets.md),
              TextFormField(
                controller: _last,
                textCapitalization: TextCapitalization.words,
                validator: Validators.name,
                decoration: InputDecoration(
                  labelText: LocaleKeys.auth_fields_last_name.tr(),
                  prefixIcon: const Icon(LucideIcons.user),
                ),
              ),
              SectionHeaderPadding(LocaleKeys.profile_location.tr()),
              LocationPreview(location: _location, onTap: _pickLocation),
              const SizedBox(height: Insets.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _pickLocation,
                  icon: const Icon(LucideIcons.map),
                  label: Text(_location == null
                      ? LocaleKeys.profile_pick_location.tr()
                      : LocaleKeys.profile_change_location.tr()),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: BlocBuilder<UserBloc, UserState>(
              builder: (context, s) => SubmitButton(
                label: LocaleKeys.profile_save.tr(),
                busy: s.saving,
                onPressed: _save,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
