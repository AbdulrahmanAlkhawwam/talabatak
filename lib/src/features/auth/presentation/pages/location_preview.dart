import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/env.dart';
import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../home/domain/entities/location.dart';

/// A map picture of the delivery location (TomTom, when a key is set),
/// or the coordinates when there is no key.
class LocationPreview extends StatelessWidget {
  final LocalLocation? location;
  final VoidCallback? onTap;

  const LocationPreview({super.key, required this.location, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final loc = location;
    Widget placeholder(IconData icon, String label) => Container(
          color: colors.surfaceContainerHigh,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(Insets.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: colors.primary, size: 32),
              const SizedBox(height: Insets.sm),
              Text(
                label,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        );

    final Widget content;
    if (loc == null) {
      content = placeholder(LucideIcons.mapPinPlus, LocaleKeys.profile_no_location.tr());
    } else if (Env.map.isEmpty) {
      content = placeholder(
        LucideIcons.mapPin,
        '${loc.latitude.toStringAsFixed(5)}, ${loc.longitude.toStringAsFixed(5)}',
      );
    } else {
      final url = Uri.https('api.tomtom.com', '/map/1/staticimage', {
        'layer': 'basic',
        'style': 'main',
        'format': 'png',
        'zoom': '15',
        'center': '${loc.longitude},${loc.latitude}',
        'width': '800',
        'height': '400',
        'view': 'Unified',
        'key': Env.map,
      });
      content = Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            url.toString(),
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => placeholder(LucideIcons.mapPin,
                '${loc.latitude.toStringAsFixed(5)}, ${loc.longitude.toStringAsFixed(5)}'),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 36),
              child: Icon(LucideIcons.mapPin, size: 40, color: colors.primary),
            ),
          ),
        ],
      );
    }
    return Card(
      child: InkWell(
        onTap: onTap,
        child: AspectRatio(aspectRatio: 2, child: content),
      ),
    );
  }
}
