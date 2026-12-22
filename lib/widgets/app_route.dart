import 'package:flutter/material.dart';

import 'appearance_switch.dart';

const Duration kAppRouteDuration = Duration(milliseconds: 180);
const Duration kAppRouteReverseDuration = Duration(milliseconds: 150);

Widget buildAppRouteTransition(
  BuildContext context,
  Animation<double> animation,
  Widget child,
) {
  // Opaque page fill so the previous screen never shows through the fade.
  final page = RepaintBoundary(
    child: WaveBackdrop(child: child),
  );

  if (MediaQuery.disableAnimationsOf(context)) {
    return page;
  }

  final fade = animation.drive(CurveTween(curve: Curves.easeOutCubic));
  final rise = animation.drive(
    Tween<Offset>(
      begin: const Offset(0, 0.016),
      end: Offset.zero,
    ).chain(CurveTween(curve: Curves.easeOutCubic)),
  );

  return FadeTransition(
    opacity: fade,
    child: SlideTransition(
      position: rise,
      child: page,
    ),
  );
}

/// Soft fade-up used by the web client (`fadeUp 0.25s`). The page is cached
/// as a texture, so the GPU only changes opacity and a short offset.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Duration get transitionDuration => kAppRouteDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return buildAppRouteTransition(context, animation, child);
  }
}

Route<T> appPageRoute<T>({
  required WidgetBuilder builder,
  RouteSettings? settings,
}) {
  return PageRouteBuilder<T>(
    settings: settings,
    opaque: true,
    transitionDuration: kAppRouteDuration,
    reverseTransitionDuration: kAppRouteReverseDuration,
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return buildAppRouteTransition(context, animation, child);
    },
  );
}
