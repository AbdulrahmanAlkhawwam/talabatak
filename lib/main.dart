import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'src/app.dart';
import 'src/core/service_locator/service_locator.dart';

Future<void> main() async {
  await initializeApp();
  await _loadFonts();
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

/// The fonts ship with the app (assets/google_fonts). Loading both before the
/// first frame means switching language never lays text out with a stand-in
/// font (which left Arabic chip labels cut off), and it works offline.
Future<void> _loadFonts() async {
  GoogleFonts.config.allowRuntimeFetching = false;
  for (final family in ['cairo', 'poppins']) {
    LicenseRegistry.addLicense(() async* {
      final text = await rootBundle.loadString('assets/google_fonts/OFL-$family.txt');
      yield LicenseEntryWithLineBreaks(['google_fonts'], text);
    });
  }
  // Every weight the app uses (400 to 800).
  for (final weight in [
    FontWeight.w400,
    FontWeight.w500,
    FontWeight.w600,
    FontWeight.w700,
    FontWeight.w800,
  ]) {
    GoogleFonts.cairo(fontWeight: weight);
    GoogleFonts.poppins(fontWeight: weight);
  }
  await GoogleFonts.pendingFonts();
}
