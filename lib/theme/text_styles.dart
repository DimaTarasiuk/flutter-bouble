import 'package:flutter/material.dart';
import 'tokens.dart';

class AppText {
  static TextStyle get h1 => TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: kTextMain);
  static TextStyle get h2 => TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kTextMain);
  static TextStyle get h3 => TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kTextMain);

  static TextStyle get body => TextStyle(fontSize: 15, color: kTextMain);
  static TextStyle get bodyBold => TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kTextMain);
  static TextStyle get bodySmall => TextStyle(fontSize: 13, color: kTextMain);

  static TextStyle get label => TextStyle(fontSize: 12, color: kTextMuted);
  static TextStyle get muted => TextStyle(fontSize: 13, color: kTextMuted);
  static TextStyle get mutedSmall => TextStyle(fontSize: 11.5, color: kTextMuted);

  static const TextStyle button = TextStyle(fontSize: 17, fontWeight: FontWeight.w800);
  static TextStyle get link => TextStyle(fontSize: 14, color: kTextMuted);

  static const TextStyle error = TextStyle(fontSize: 13.5, color: kDangerRed);
  static TextStyle get success => TextStyle(fontSize: 13.5, color: kAccentBlue);

  static const TextStyle badge = TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white);
  static TextStyle get timestamp => TextStyle(fontSize: 10.5, color: kTextMuted);

  static TextStyle get sectionTitle =>
      TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: kTextMain);
}
