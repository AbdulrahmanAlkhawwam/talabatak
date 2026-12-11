import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_context.dart';

/// Shown while the saved login is checked. It continues the system launch
/// screen (the helmet on red): the helmet pops in, then bobs like it's riding.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..forward();
  late final _ride = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat();

  @override
  void dispose() {
    _intro.dispose();
    _ride.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pop = CurvedAnimation(parent: _intro, curve: Curves.elasticOut);
    final fade =
        CurvedAnimation(parent: _intro, curve: const Interval(0.4, 1, curve: Curves.easeOut));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.red,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: Listenable.merge([_intro, _ride]),
                builder: (context, child) {
                  final t = _ride.value * 2 * math.pi;
                  return Transform.translate(
                    offset: Offset(0, math.sin(t) * 4 * _intro.value),
                    child: Transform.rotate(
                      angle: math.sin(t + 0.6) * 0.04 * _intro.value,
                      child: Transform.scale(scale: pop.value, child: child),
                    ),
                  );
                },
                child:
                    Image.asset('assets/images/helmet.png', width: 120, excludeFromSemantics: true),
              ),
              const SizedBox(height: 20),
              FadeTransition(
                opacity: fade,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(fade),
                  child: Text(
                    LocaleKeys.app_name.tr(),
                    style: context.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
