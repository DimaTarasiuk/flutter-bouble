import 'dart:io' show Platform;

/// Platform id for /ws/presence?platform=.
String detectClientPlatform() {
  if (Platform.isIOS) return 'ios';
  if (Platform.isAndroid) return 'android';
  if (Platform.isWindows) return 'windows';
  if (Platform.isMacOS) return 'mac';
  return 'android';
}
