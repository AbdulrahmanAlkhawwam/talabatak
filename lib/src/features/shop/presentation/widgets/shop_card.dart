import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/common.dart';
import '../../domain/entities/shop.dart';
import '../pages/shop_details_screen.dart';

/// A wide banner with the shop's picture, name and address.
class ShopCard extends StatelessWidget {
  final Shop shop;
  final double height;

  const ShopCard(this.shop, {super.key, this.height = 170});

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    return Card(
      child: InkWell(
        onTap: () => context.push(ShopDetailsScreen(shop: shop)),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(tag: 'shop-${shop.id}', child: AppImage(shop.imagePath)),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC000000)],
                    stops: [0.35, 1],
                  ),
                ),
              ),
              PositionedDirectional(
                top: Insets.md,
                end: Insets.md,
                child: ShopStatusBadge(isOpen: shop.isOpen, onImage: true),
              ),
              PositionedDirectional(
                start: Insets.lg,
                end: Insets.lg,
                bottom: Insets.md,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleLarge
                          ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                    Row(
                      children: [
                        const Icon(LucideIcons.mapPin, size: 16, color: Colors.white70),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            shop.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ShopStatusBadge extends StatelessWidget {
  final bool isOpen;
  final bool onImage;

  const ShopStatusBadge({super.key, required this.isOpen, this.onImage = false});

  @override
  Widget build(BuildContext context) => StatusBadge(
        label: isOpen ? LocaleKeys.shops_open.tr() : LocaleKeys.shops_closed.tr(),
        icon: isOpen ? Icons.circle : LucideIcons.clock,
        // On the dark page background the dark green text would disappear.
        color: isOpen
            ? (!onImage && context.isDark ? AppColors.green : const Color(0xFF0B6B47))
            : context.colors.onErrorContainer,
        background: onImage
            ? (isOpen ? const Color(0xFFD6F8EA) : context.colors.errorContainer)
            : (isOpen ? AppColors.green.withValues(alpha: 0.18) : context.colors.errorContainer),
      );
}
