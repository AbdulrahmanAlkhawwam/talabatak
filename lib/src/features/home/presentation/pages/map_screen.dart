import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../domain/entities/location.dart';

/// Pick a delivery location by moving the map under a fixed pin.
/// Returns a [LocalLocation], or nothing if the user goes back.
class MapScreen extends StatefulWidget {
  final LocalLocation? initial;

  const MapScreen({super.key, this.initial});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  /// Damascus, used when the user has no location yet.
  static final _fallback = GeoPoint(latitude: 33.5138, longitude: 36.2765);

  // OpenStreetMap tiles. Note: their servers refuse apps whose id starts
  // with com.example, so the Android applicationId must be a real one.
  late final MapController _controller = MapController(
    initPosition: widget.initial == null
        ? _fallback
        : GeoPoint(latitude: widget.initial!.latitude, longitude: widget.initial!.longitude),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final center = await _controller.centerMap;
    if (!mounted) return;
    context.pop(LocalLocation(latitude: center.latitude, longitude: center.longitude));
  }

  @override
  Widget build(BuildContext context) {
    Widget zoom(IconData icon, Future<void> Function() onTap) => IconButton.filledTonal(
          style: IconButton.styleFrom(backgroundColor: context.colors.surfaceContainerLow),
          onPressed: onTap,
          icon: Icon(icon),
        );
    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.map_title.tr())),
      body: Stack(
        children: [
          OSMFlutter(
            controller: _controller,
            osmOption: const OSMOption(
              zoomOption: ZoomOption(initZoom: 15, minZoomLevel: 3, maxZoomLevel: 19, stepZoom: 1),
            ),
          ),
          // The pin's tip marks the centre of the map.
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 44),
                child: Icon(LucideIcons.mapPin, size: 48, color: context.colors.primary),
              ),
            ),
          ),
          PositionedDirectional(
            top: Insets.lg,
            start: Insets.lg,
            end: Insets.lg,
            child: Material(
              color: context.colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(Radii.md),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(Insets.md),
                child: Row(
                  children: [
                    Icon(LucideIcons.pointer, color: context.colors.primary),
                    const SizedBox(width: Insets.sm),
                    Expanded(
                        child: Text(LocaleKeys.map_hint.tr(), style: context.textTheme.bodyMedium)),
                  ],
                ),
              ),
            ),
          ),
          // Attribution required by the OpenStreetMap licence.
          PositionedDirectional(
            start: Insets.sm,
            bottom: Insets.xs,
            child: Text(
              '© OpenStreetMap contributors',
              style: context.textTheme.labelSmall?.copyWith(color: Colors.black54),
            ),
          ),
          PositionedDirectional(
            end: Insets.lg,
            bottom: Insets.lg,
            child: Column(
              children: [
                zoom(LucideIcons.plus, _controller.zoomIn),
                const SizedBox(height: Insets.sm),
                zoom(LucideIcons.minus, _controller.zoomOut),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton.icon(
            onPressed: _confirm,
            icon: const Icon(LucideIcons.check),
            label: Text(LocaleKeys.map_use.tr()),
          ),
        ),
      ),
    );
  }
}
