import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String kDesignKey = 'booblify_design';
const String kThemeKey = 'booblify_theme';

enum AppDesign { classic, fresh }

enum AppTone { light, dark }

class AppLook {
  final AppDesign design;
  final AppTone tone;
  final Color bg;
  final Color card;
  final Color chip;
  final Color input;
  final Color text;
  final Color textMuted;
  final Color textSecondary;
  final Color chipLabel;
  final Color primary;
  final Color accentPink;
  final Color shadow;
  final Color shadowDark;
  final Color shadowLight;
  final Color highlight;
  final Color selectedFrom;
  final Color selectedTo;
  final Color divider;
  final Color scrim;
  final Color send;
  final Color myBubble;
  final Color theirBubble;
  final Color bubbleMale;
  final Color bubbleMaleShadow;
  final Color bubbleFemale;
  final Color bubbleFemaleShadow;
  final Color onlineRing;
  final Color onlineOff;
  final Color femaleChip;
  final Color femaleCta;
  final Color logoShadowLight;
  final Color logoShadowTint;

  const AppLook({
    required this.design,
    required this.tone,
    required this.bg,
    required this.card,
    required this.chip,
    required this.input,
    required this.text,
    required this.textMuted,
    required this.textSecondary,
    required this.chipLabel,
    required this.primary,
    required this.accentPink,
    required this.shadow,
    required this.shadowDark,
    required this.shadowLight,
    required this.highlight,
    required this.selectedFrom,
    required this.selectedTo,
    required this.divider,
    required this.scrim,
    required this.send,
    required this.myBubble,
    required this.theirBubble,
    required this.bubbleMale,
    required this.bubbleMaleShadow,
    required this.bubbleFemale,
    required this.bubbleFemaleShadow,
    required this.onlineRing,
    required this.onlineOff,
    required this.femaleChip,
    required this.femaleCta,
    required this.logoShadowLight,
    required this.logoShadowTint,
  });

  bool get isNew => design == AppDesign.fresh;

  LinearGradient get selectedGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isNew ? [selectedFrom, primary, selectedTo] : [selectedFrom, selectedTo],
      );

  static const classic = AppLook(
    design: AppDesign.classic,
    tone: AppTone.light,
    bg: Color(0xFFE0E5EC),
    card: Color(0xFFE0E5EC),
    chip: Color(0xFFE0E5EC),
    input: Color(0xFFE0E5EC),
    text: Color(0xFF4B5563),
    textMuted: Color(0xFF9CA3AF),
    textSecondary: Color(0xFF6B7280),
    chipLabel: Color(0xFF9CA3AF),
    primary: Color(0xFF6B8FB5),
    accentPink: Color(0xFFC084A0),
    shadow: Color(0xFFB8BEC7),
    shadowDark: Color(0xFFB8BEC7),
    shadowLight: Color(0xFFFFFFFF),
    highlight: Color(0xFFFFFFFF),
    selectedFrom: Color(0xFF6B8FB5),
    selectedTo: Color(0xFF6B8FB5),
    divider: Color.fromRGBO(163, 177, 198, 0.35),
    scrim: Color.fromRGBO(75, 85, 99, 0.25),
    send: Color(0xFF868E99),
    myBubble: Color(0xFFFFFFFF),
    theirBubble: Color(0xFFF5E8EE),
    bubbleMale: Color(0xFFDBEAFE),
    bubbleMaleShadow: Color(0xFFA9BFDC),
    bubbleFemale: Color(0xFFFCE7F3),
    bubbleFemaleShadow: Color(0xFFE0B4CC),
    onlineRing: Color(0xFFE0E5EC),
    onlineOff: Color(0xFFC5CAD3),
    femaleChip: Color.fromRGBO(236, 42, 131, 0.7),
    femaleCta: Color.fromRGBO(229, 69, 195, 0.79),
    logoShadowLight: Color(0xE6FFFFFF),
    logoShadowTint: Color(0x596B8FB5),
  );

  static const light = AppLook(
    design: AppDesign.fresh,
    tone: AppTone.light,
    bg: Color(0xFFEAF0FA),
    card: Color(0xFFE8EEF9),
    chip: Color(0xFFE8EEF9),
    input: Color(0xFFE8EEF9),
    text: Color(0xFF17233D),
    textMuted: Color(0xFF8B98AE),
    textSecondary: Color(0xFF65748F),
    chipLabel: Color(0xFF65748F),
    primary: Color(0xFF347FF2),
    accentPink: Color(0xFFE75FA8),
    shadow: Color.fromRGBO(112, 132, 170, 0.22),
    shadowDark: Color.fromRGBO(112, 132, 170, 0.22),
    shadowLight: Color.fromRGBO(255, 255, 255, 0.95),
    highlight: Color(0xD9FFFFFF),
    selectedFrom: Color(0xFF65A5FF),
    selectedTo: Color(0xFF155DDB),
    divider: Color.fromRGBO(112, 132, 170, 0.22),
    scrim: Color.fromRGBO(23, 35, 61, 0.28),
    send: Color(0xFF347FF2),
    myBubble: Color(0xFFF2F6FF),
    theirBubble: Color(0xFFE7EEFB),
    bubbleMale: Color(0xFFDBEAFE),
    bubbleMaleShadow: Color.fromRGBO(112, 132, 170, 0.28),
    bubbleFemale: Color(0xFFFCE7F3),
    bubbleFemaleShadow: Color.fromRGBO(196, 91, 140, 0.22),
    onlineRing: Color(0xFFEAF0FA),
    onlineOff: Color(0xFFB7C2D6),
    femaleChip: Color(0xFF347FF2),
    femaleCta: Color(0xFF347FF2),
    logoShadowLight: Color(0xE6FFFFFF),
    logoShadowTint: Color(0x59347FF2),
  );

  static const dark = AppLook(
    design: AppDesign.fresh,
    tone: AppTone.dark,
    bg: Color(0xFF11151D),
    card: Color(0xFF1C2432),
    chip: Color(0xFF243044),
    input: Color(0xFF161C28),
    text: Color(0xFFF4F7FC),
    textMuted: Color(0xFFA8B3C7),
    textSecondary: Color(0xFFC5CEDD),
    chipLabel: Color(0xFFF4F7FC),
    primary: Color(0xFF2878F0),
    accentPink: Color(0xFFE08BB4),
    shadow: Color.fromRGBO(0, 0, 0, 0.45),
    shadowDark: Color.fromRGBO(0, 0, 0, 0.45),
    shadowLight: Color.fromRGBO(255, 255, 255, 0.08),
    highlight: Color.fromRGBO(186, 204, 232, 0.22),
    selectedFrom: Color(0xFF438BFF),
    selectedTo: Color(0xFF1558D6),
    divider: Color.fromRGBO(168, 179, 199, 0.18),
    scrim: Color.fromRGBO(0, 0, 0, 0.55),
    send: Color(0xFF2878F0),
    myBubble: Color(0xFF2A3850),
    theirBubble: Color(0xFF243044),
    bubbleMale: Color(0xFF1E3354),
    bubbleMaleShadow: Color.fromRGBO(0, 0, 0, 0.35),
    bubbleFemale: Color(0xFF3A2740),
    bubbleFemaleShadow: Color.fromRGBO(0, 0, 0, 0.35),
    onlineRing: Color(0xFF11151D),
    onlineOff: Color(0xFF5C677A),
    femaleChip: Color(0xFF2878F0),
    femaleCta: Color(0xFF2878F0),
    logoShadowLight: Color(0x73000000),
    logoShadowTint: Color(0x59438BFF),
  );

  static AppLook resolve(AppDesign design, AppTone tone) {
    if (design == AppDesign.classic) return classic;
    return tone == AppTone.dark ? dark : light;
  }
}

class AppearanceController extends ChangeNotifier {
  AppearanceController._();
  static final AppearanceController instance = AppearanceController._();

  AppDesign design = AppDesign.fresh;
  AppTone tone = AppTone.light;

  AppLook get look => AppLook.resolve(design, tone);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(kThemeKey);
    // Classic look stays in AppLook. The visible switch only changes light and dark.
    design = AppDesign.fresh;
    tone = savedTheme == 'dark' ? AppTone.dark : AppTone.light;
  }

  Future<void> setDesign(AppDesign next) async {
    design = next;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kDesignKey, next == AppDesign.classic ? 'classic' : 'new');
  }

  Future<void> setTone(AppTone next) async {
    tone = next;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kThemeKey, next == AppTone.dark ? 'dark' : 'light');
  }
}

AppLook get appLook => AppearanceController.instance.look;

class AppearanceScope extends InheritedNotifier<AppearanceController> {
  const AppearanceScope({
    super.key,
    required AppearanceController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppLook of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppearanceScope>();
    return scope?.notifier?.look ?? appLook;
  }
}
