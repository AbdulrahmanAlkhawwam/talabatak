import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../helpers/http_helper.dart';
import '../service_locator/service_locator.dart';
import '../utils/app_context.dart';

/// A picture served by the API, with a soft placeholder while it loads.
/// If the server can't serve it, the app's own copy of the demo pictures
/// (assets/demo) is shown, and failing that an icon.
class AppImage extends StatelessWidget {
  /// Path relative to the API, such as `images/products/burger.jpg`.
  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const AppImage(
    this.path, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      color: context.colors.surfaceContainerHigh,
      alignment: Alignment.center,
      child: Icon(LucideIcons.utensils, color: context.colors.outline),
    );
    final image = path.isEmpty
        ? fallback
        : Image.network(
            sl<HttpHelper>().fileUrl(path),
            width: width,
            height: height,
            fit: fit,
            gaplessPlayback: true,
            frameBuilder: (context, child, frame, sync) => sync
                ? child
                : AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 250),
                    child: child,
                  ),
            errorBuilder: (_, __, ___) => Image.asset(
              'assets/demo/$path',
              width: width,
              height: height,
              fit: fit,
              errorBuilder: (_, __, ___) => fallback,
            ),
          );
    return borderRadius == null ? image : ClipRRect(borderRadius: borderRadius!, child: image);
  }
}
