import 'package:flutter/material.dart' hide BoxDecoration, BoxShadow;
import 'package:flutter_inset_shadow/flutter_inset_shadow.dart';

import 'appearance.dart';

export 'appearance.dart';

// Status colors stay stable across appearances.
const Color kNameAbbr = Color(0xFFE01B77);
const Color kNotifyBadge = Color(0xDEDC2B7E);
const Color kOnlineMale = Color(0xED1F83FF);
const Color kOnlineFemale = Color(0xFFF9A8D4);
const Color kOnlineDefault = Color(0xFF26B55A);
const Color kDangerRed = Color(0xFFD9534F);
const int kMaxMessageLen = 1000;

Color get kBg => appLook.bg;
Color get kScaffoldBg => appLook.isNew ? const Color(0x00000000) : appLook.bg;
Color get kCard => appLook.card;
Color get kShadowDark => appLook.shadowDark;
Color get kShadowLight => appLook.shadowLight;
Color get kTextMain => appLook.text;
Color get kTextMuted => appLook.textMuted;
Color get kAccentBlue => appLook.primary;
Color get kAccentPink => appLook.accentPink;
Color get kSendGrey => appLook.send;
Color get kOnlineRing => appLook.onlineRing;
Color get kOfflineDot => appLook.onlineOff;
Color get kDivider => appLook.divider;
Color get kScrim => appLook.scrim;
Color get kMyBubble => appLook.myBubble;
Color get kTheirBubble => appLook.theirBubble;
Color get kRandomBubbleMale => appLook.bubbleMale;
Color get kRandomBubbleMaleShadow => appLook.bubbleMaleShadow;
Color get kRandomBubbleFemale => appLook.bubbleFemale;
Color get kRandomBubbleFemaleShadow => appLook.bubbleFemaleShadow;
Color get kTextDark => kTextMain;
Color get kTextGray => kTextMuted;

Color randomBubbleBg(String? gender) =>
    gender == 'female' ? kRandomBubbleFemale : kRandomBubbleMale;

Color randomBubbleShadow(String? gender) =>
    gender == 'female' ? kRandomBubbleFemaleShadow : kRandomBubbleMaleShadow;

Color onlineColorForGender(String? gender) {
  switch (gender) {
    case 'male':
      return kOnlineMale;
    case 'female':
      return kOnlineFemale;
    default:
      return kOnlineDefault;
  }
}

BoxDecoration neuBox({
  bool inset = false,
  double d = 4,
  double b = 8,
  double radius = 20,
  Color? color,
}) {
  final look = appLook;
  final fill = color ?? look.card;
  if (look.isNew) {
    final dist = d < 4 ? 4.0 : d;
    final blur = b < 12 ? 12.0 : b;
    return BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: look.highlight),
      boxShadow: [
        BoxShadow(
          color: look.shadowDark,
          offset: Offset(dist, dist),
          blurRadius: blur,
          inset: inset,
        ),
        BoxShadow(
          color: look.shadowLight,
          offset: Offset(-dist, -dist),
          blurRadius: blur,
          inset: inset,
        ),
      ],
    );
  }

  if (inset) {
    return BoxDecoration(
      color: color ?? look.bg,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: look.shadowDark,
          offset: Offset(d, d),
          blurRadius: b,
          inset: true,
        ),
        BoxShadow(
          color: look.shadowLight,
          offset: Offset(-d, -d),
          blurRadius: b,
          inset: true,
        ),
      ],
    );
  }

  return BoxDecoration(
    color: color ?? look.bg,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(
        color: look.shadowDark.withValues(alpha: 0.9),
        offset: Offset(d, d),
        blurRadius: b,
      ),
      BoxShadow(
        color: look.shadowLight,
        offset: Offset(-d, -d),
        blurRadius: b,
      ),
    ],
  );
}

BoxDecoration neuRaised({double radius = 24}) => neuBox(d: 6, b: 14, radius: radius);
BoxDecoration neuInset({double radius = 30}) => neuBox(inset: true, d: 4, b: 8, radius: radius);

/// Input decoration that keeps inset shadows typed for flutter_inset_shadow.
/// Focus styling must be built here: copying a Material [BoxShadow] into
/// [BoxDecoration.copyWith] crashes the field on tap.
BoxDecoration neuFieldBox({
  required bool focused,
  double d = 4,
  double b = 8,
  double radius = 20,
  Color? color,
}) {
  final base = neuBox(
    inset: true,
    d: d,
    b: b,
    radius: radius,
    color: color,
  );
  if (!focused || !appLook.isNew) return base;

  return BoxDecoration(
    color: base.color,
    borderRadius: base.borderRadius,
    border: Border.all(color: kAccentBlue.withValues(alpha: 0.45)),
    boxShadow: [
      for (final shadow in base.boxShadow ?? const <BoxShadow>[])
        BoxShadow(
          color: shadow.color,
          offset: shadow.offset,
          blurRadius: shadow.blurRadius,
          spreadRadius: shadow.spreadRadius,
          blurStyle: shadow.blurStyle,
          inset: shadow is BoxShadow ? shadow.inset : false,
        ),
      BoxShadow(
        color: kAccentBlue.withValues(alpha: 0.10),
        blurRadius: 0,
        spreadRadius: 3,
      ),
    ],
  );
}

BoxDecoration choiceDecoration(bool active, {double radius = 50}) {
  final look = appLook;
  if (look.isNew && active) {
    return BoxDecoration(
      gradient: look.selectedGradient,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(color: look.primary.withValues(alpha: 0.30), blurRadius: 16, offset: const Offset(0, 7)),
      ],
    );
  }
  if (look.isNew) {
    return neuBox(d: 5, b: 12, radius: radius, color: look.chip);
  }
  return neuBox(inset: active, d: 3, b: 6, radius: radius);
}

Color choiceLabelColor(bool active, {Color? classicActive}) {
  final look = appLook;
  if (look.isNew) return active ? Colors.white : look.chipLabel;
  return active ? (classicActive ?? look.primary) : look.textMuted;
}

class NeuPress extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final double pressedOpacity;

  const NeuPress({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.97,
    this.pressedOpacity = 1.0,
  });

  @override
  State<NeuPress> createState() => _NeuPressState();
}

class _NeuPressState extends State<NeuPress> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    AppearanceScope.of(context);
    final fresh = appLook.isNew;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedSlide(
        offset: fresh && _pressed && !reduce ? const Offset(0, 0.012) : Offset.zero,
        duration: Duration(milliseconds: reduce ? 0 : 120),
        child: AnimatedScale(
          scale: !fresh && _pressed ? widget.pressedScale : 1.0,
          duration: const Duration(milliseconds: 90),
          child: AnimatedOpacity(
            opacity: _pressed ? widget.pressedOpacity : 1.0,
            duration: const Duration(milliseconds: 90),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
