import 'package:flutter/material.dart';

const Duration kAppRouteDuration = Duration(milliseconds: 140);
const Duration kAppRouteReverseDuration = Duration(milliseconds: 120);

Widget buildAppRouteTransition(Animation<double> animation, Widget child) {
  return SlideTransition(
    position: animation.drive(
      Tween<Offset>(
        begin: const Offset(0.08, 0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
    ),
    child: RepaintBoundary(child: child),
  );
}

/// Cheap slide: no fade/zoom, and the page is cached as a texture so blurred
/// cards are not re-rasterized on every transition frame.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return buildAppRouteTransition(animation, child);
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
      return buildAppRouteTransition(animation, child);
    },
  );
}
