import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/core/service_locator/service_locator.dart';

Future<void> main() async {
  await initializeApp();
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('ar'), Locale('en')],
      fallbackLocale: const Locale('ar'),
      useOnlyLangCode: true,
      path: 'assets/locales',
      child: const App(),
    ),
  );
}
