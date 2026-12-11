import 'package:flutter/material.dart';

import '../../domain/use_cases/theme_uc.dart';

class ThemeNotifier with ChangeNotifier {
  final GetThemeUC getThemeUC;
  final SetThemeUC setThemeUC;

  ThemeMode themeMode = ThemeMode.system;

  ThemeNotifier({required this.getThemeUC, required this.setThemeUC}) {
    themeMode = getThemeUC().getOrElse(() => ThemeMode.system);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    await setThemeUC(param: mode);
  }
}
