import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';

/// First-run screen, after the design file. "Get started" calls [onStart],
/// which remembers it was seen and shows the login screen.
class WelcomeScreen extends StatefulWidget {
  final VoidCallback onStart;

  const WelcomeScreen({super.key, required this.onStart});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

/// The rider drives in and stops with a small bounce, then idles; the title
/// drops in and the button rises after it.
class _WelcomeScreenState extends State<WelcomeScreen> with TickerProviderStateMixin {
  late final _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
    ..forward();
  late final _idle = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))
    ..repeat(reverse: true);

  late final _drive = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0, 0.7, curve: Curves.easeOutBack),
  );
  late final _title = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.35, 0.8, curve: Curves.easeOut),
  );
  late final _button = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.6, 1, curve: Curves.easeOut),
  );

  @override
  void dispose() {
    _intro.dispose();
    _idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // In Arabic the rider comes from the right, the way the text reads.
    final from = Directionality.of(context) == ui.TextDirection.rtl ? 1.0 : -1.0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.red,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth;
              final h = box.maxHeight;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // The rider from the design, larger than the screen so it
                  // runs off both edges.
                  Positioned(
                    top: h * 0.16,
                    left: -w * 0.22,
                    width: w * 1.5,
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_drive, _idle]),
                      builder: (context, child) => Transform.translate(
                        offset: Offset(
                          from * w * 1.2 * (1 - _drive.value),
                          // A small engine shake once it has stopped.
                          -2.5 * _idle.value * _intro.value,
                        ),
                        child: child,
                      ),
                      child: Image.asset(
                        'assets/images/rider.webp',
                        excludeFromSemantics: true,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Positioned(
                      top: h * 0.08,
                      left: Insets.xl,
                      right: Insets.xl,
                      child: FadeTransition(
                        opacity: _title,
                        child: SlideTransition(
                          position:
                              Tween(begin: const Offset(0, -0.3), end: Offset.zero).animate(_title),
                          child: Text(
                            LocaleKeys.welcome_title.tr(),
                            textAlign: TextAlign.center,
                            style: context.textTheme.displayMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                              shadows: const [Shadow(color: Color(0x55000000), blurRadius: 12)],
                            ),
                          ),
                        ),
                      )),
                  Positioned(
                      left: 0,
                      right: 0,
                      bottom: Insets.xl,
                      child: FadeTransition(
                        opacity: _button,
                        child: SlideTransition(
                          position:
                              Tween(begin: const Offset(0, 0.6), end: Offset.zero).animate(_button),
                          child: FractionallySizedBox(
                            widthFactor: 0.8,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.red,
                              ),
                              onPressed: widget.onStart,
                              child: Text(LocaleKeys.welcome_start.tr()),
                            ),
                          ),
                        ),
                      )),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
