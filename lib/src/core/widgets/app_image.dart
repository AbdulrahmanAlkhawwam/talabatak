import 'package:flutter/material.dart';

import '../helpers/http_helper.dart';
import '../service_locator/service_locator.dart';
import '../utils/app_context.dart';

/// A picture served by the API, with a soft placeholder while it loads and
/// an icon if it can't be loaded.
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
      child: Icon(Icons.restaurant_rounded, color: context.colors.outline),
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
            errorBuilder: (_, __, ___) => fallback,
          );
    return borderRadius == null ? image : ClipRRect(borderRadius: borderRadius!, child: image);
  }
}
