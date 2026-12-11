import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../favorite/presentation/bloc/favorite_bloc.dart';
import '../../domain/entities/product.dart';
import '../pages/product_details_screen.dart';

/// A dish in a list: picture, name, short description, price and heart.
class ProductTile extends StatelessWidget {
  final Product product;
  final Widget? trailing;

  const ProductTile(this.product, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    return Card(
      child: InkWell(
        onTap: () => context.push(ProductDetailsScreen(product: product)),
        child: Padding(
          padding: const EdgeInsets.all(Insets.sm),
          child: Row(
            children: [
              Hero(
                tag: 'product-${product.id}',
                child: AppImage(
                  product.image,
                  width: 84,
                  height: 84,
                  borderRadius: BorderRadius.circular(Radii.sm),
                ),
              ),
              const SizedBox(width: Insets.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if ((product.description ?? '').isNotEmpty)
                      Text(
                        product.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                      ),
                    const SizedBox(height: Insets.xs),
                    Text(
                      product.price.asPrice,
                      style: text.titleSmall?.copyWith(
                        color: context.colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              trailing ?? FavoriteButton(product),
            ],
          ),
        ),
      ),
    );
  }
}

/// A heart that adds or removes the dish from favorites.
class FavoriteButton extends StatelessWidget {
  final Product product;
  final bool filledBackground;

  const FavoriteButton(this.product, {super.key, this.filledBackground = false});

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<FavoriteBloc, bool>((b) => b.state.contains(product.id));
    final icon = Icon(
      isFavorite ? Icons.favorite_rounded : LucideIcons.heart,
      color: isFavorite ? context.colors.primary : context.colors.onSurfaceVariant,
    );
    void toggle() => context.read<FavoriteBloc>().add(FavoriteToggled(product));
    return filledBackground
        ? IconButton.filledTonal(
            style: IconButton.styleFrom(backgroundColor: context.colors.surfaceContainerLow),
            onPressed: toggle,
            icon: icon,
          )
        : IconButton(onPressed: toggle, icon: icon);
  }
}
