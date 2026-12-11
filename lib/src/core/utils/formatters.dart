import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

extension PriceFormat on num {
  /// "$12.50"
  String get asPrice => '\$${toStringAsFixed(2)}';
}

extension DateFormatting on DateTime {
  /// "Dec 10, 2:30 PM", in the app's language.
  String friendly(BuildContext context) =>
      DateFormat.MMMd(context.locale.languageCode).add_jm().format(toLocal());
}
