import 'package:flutter/material.dart';

import '../theme/appearance.dart';
import '../theme/tokens.dart';

class AppearanceSwitch extends StatefulWidget {
  final bool compact;
  const AppearanceSwitch({super.key, this.compact = false});

  @override
  State<AppearanceSwitch> createState() => _AppearanceSwitchState();
}

class _AppearanceSwitchState extends State<AppearanceSwitch> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final look = AppearanceScope.of(context);
    final dark = look.tone == AppTone.dark;
    final track = dark ? const Color(0xFF1D2533) : const Color(0xFFE8EEF9);
    final hover = dark ? const Color(0x33347FF2) : const Color(0x14347FF2);
    return Semantics(
      button: true,
      toggled: dark,
      label: dark ? 'Темна тема' : 'Світла тема',
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: () => AppearanceController.instance.setTone(dark ? AppTone.light : AppTone.dark),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.ease,
            width: 48,
            height: 24,
            decoration: BoxDecoration(
              color: track,
              borderRadius: BorderRadius.circular(50),
              boxShadow: [
                BoxShadow(
                  color: dark ? const Color(0x73000000) : const Color(0x477084AA),
                  offset: const Offset(3, 3),
                  blurRadius: 7,
                ),
                BoxShadow(
                  color: dark ? const Color(0x0FFFFFFF) : const Color(0xF2FFFFFF),
                  offset: const Offset(-3, -3),
                  blurRadius: 7,
                ),
                if (_hovered || _pressed)
                  BoxShadow(color: hover, blurRadius: _pressed ? 10 : 0, spreadRadius: _pressed ? 1 : 4),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 6,
                  top: 6,
                  child: Icon(
                    Icons.wb_sunny_outlined,
                    size: 12,
                    color: dark ? const Color(0xFFC5CEDD) : const Color(0xFF65748F),
                  ),
                ),
                Positioned(
                  right: 6,
                  top: 6,
                  child: Icon(
                    Icons.dark_mode_outlined,
                    size: 12,
                    color: dark ? Colors.white : const Color(0xFF8B98AE),
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.ease,
                  top: 2,
                  left: dark ? 26 : 2,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.ease,
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: dark ? const Color(0xFF347FF2) : Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: dark ? const Color(0x59347FF2) : const Color(0x477084AA),
                          offset: const Offset(1, 2),
                          blurRadius: 5,
                        ),
                        if (_pressed)
                          const BoxShadow(color: Color(0x73347FF2), blurRadius: 10, spreadRadius: 1),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WaveBackdrop extends StatelessWidget {
  final Widget child;
  const WaveBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final look = AppearanceScope.of(context);
    if (!look.isNew) {
      return ColoredBox(color: look.bg, child: child);
    }
    // Keep the gradient on its own layer. Screens use a transparent scaffold,
    // so a shared layer would repaint the full-screen backdrop on every route frame.
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: _WaveFill(dark: look.tone == AppTone.dark),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _WaveFill extends StatelessWidget {
  final bool dark;
  const _WaveFill({required this.dark});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF172033), Color(0xFF11151D), Color(0xFF0C1016)]
              : const [Color(0xFFEAF0FA), Color(0xFFE4EBF7)],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.7, -0.85),
            radius: 0.9,
            colors: [
              dark ? const Color(0x33438BFF) : const Color(0xCCFFFFFF),
              dark ? const Color(0x0011151D) : const Color(0x00FFFFFF),
            ],
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.84, -0.84),
              radius: 0.72,
              colors: [
                dark ? const Color(0x221558D6) : const Color(0x2E65A5FF),
                dark ? const Color(0x0011151D) : const Color(0x0065A5FF),
              ],
            ),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
