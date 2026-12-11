import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../localization/keys.g.dart';
import '../theme/app_theme.dart';
import '../utils/app_context.dart';

/// The rounded search bar used on Home and on the Search screen.
///
/// On Home it is a button ([onTap]); opening search with [SearchRoute] makes it
/// grow into the Search screen's bar, which is the same widget with a
/// [controller], so the two always look alike.
class AppSearchBar extends StatelessWidget {
  static const heroTag = 'app-search-bar';
  static const height = 52.0;

  final String? hint;
  final VoidCallback? onTap;
  final TextEditingController? controller;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  /// A button that opens search.
  const AppSearchBar.button({super.key, this.hint, required this.onTap})
      : controller = null,
        autofocus = false,
        onChanged = null,
        onClear = null;

  /// The editable bar on the Search screen.
  const AppSearchBar.field({
    super.key,
    this.hint,
    required this.controller,
    this.autofocus = false,
    this.onChanged,
    this.onClear,
  }) : onTap = null;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hintStyle = context.textTheme.bodyLarge?.copyWith(color: colors.outline);
    final text = hint ?? LocaleKeys.search_hint.tr();
    final field = controller;
    return Hero(
      tag: heroTag,
      // While it flies, show a plain bar (a text field can't be drawn twice).
      flightShuttleBuilder: (_, animation, __, ___, ____) =>
          _Shell(child: _Hint(text: text, style: hintStyle)),
      child: _Shell(
        onTap: onTap,
        child: field == null
            ? _Hint(text: text, style: hintStyle)
            : ValueListenableBuilder<TextEditingValue>(
                valueListenable: field,
                builder: (context, value, _) => Row(
                  children: [
                    Icon(LucideIcons.search, color: colors.onSurfaceVariant),
                    const SizedBox(width: Insets.md),
                    Expanded(
                      child: TextField(
                        controller: field,
                        // The hero builds the field again when it lands, so the
                        // keyboard opens once the bar is in place.
                        autofocus: autofocus,
                        onChanged: onChanged,
                        textInputAction: TextInputAction.search,
                        style: context.textTheme.bodyLarge,
                        decoration: InputDecoration(
                          hintText: text,
                          hintStyle: hintStyle,
                          isCollapsed: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                    if (value.text.isNotEmpty)
                      IconButton(
                        tooltip: LocaleKeys.common_close.tr(),
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(LucideIcons.x),
                        onPressed: () {
                          field.clear();
                          onClear?.call();
                        },
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _Shell extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _Shell({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: AppSearchBar.height,
        child: Material(
          color: context.colors.surfaceContainerLow,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 18, end: 8),
              child: Align(alignment: AlignmentDirectional.centerStart, child: child),
            ),
          ),
        ),
      );
}

class _Hint extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const _Hint({required this.text, this.style});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(LucideIcons.search, color: context.colors.onSurfaceVariant),
          const SizedBox(width: Insets.md),
          Expanded(child: Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis)),
        ],
      );
}

/// Opens the Search screen: the page fades in while the search bar grows into
/// place (see [AppSearchBar]).
class SearchRoute<T> extends PageRouteBuilder<T> {
  SearchRoute(Widget page)
      : super(
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (_, __, ___) => page,
          transitionsBuilder: (_, animation, __, child) => FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          ),
        );
}
