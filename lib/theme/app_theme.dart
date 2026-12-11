import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// ألوان الثيم — ألوان آبل الرسمية
class ThemeColor {
  final String id;
  final String nameAr;
  final String nameEn;
  final Color color;
  const ThemeColor(this.id, this.nameAr, this.nameEn, this.color);
}

const themeColors = <ThemeColor>[
  ThemeColor('blue', 'أزرق', 'Blue', Color(0xFF007AFF)),
  ThemeColor('green', 'أخضر', 'Green', Color(0xFF34C759)),
  ThemeColor('red', 'أحمر', 'Red', Color(0xFFFF3B30)),
  ThemeColor('orange', 'برتقالي', 'Orange', Color(0xFFFF9500)),
  ThemeColor('purple', 'بنفسجي', 'Purple', Color(0xFFAF52DE)),
];

/// كل الألوان اللي تحتاجها الشاشات، تتحسب من لون الثيم والوضع الليلي
class Palette {
  final Color accent;
  final bool dark;
  const Palette(this.accent, this.dark);

  bool get _lightAccent => accent.computeLuminance() > 0.3;

  Color get bg => dark ? Colors.black : Colors.white;
  Color get grouped => dark ? Colors.black : const Color(0xFFF2F2F7);
  Color get card => dark ? const Color(0xFF1C1C1E) : Colors.white;
  Color get ink => dark ? Colors.white : const Color(0xFF111111);
  Color get sub => dark ? const Color(0xFF98989F) : const Color(0xFF6C6C70);
  Color get sep => dark ? const Color(0xFF38383A) : const Color(0xFFE5E5EA);
  Color get fill => dark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7);
  Color get segTrack => dark ? const Color(0xFF2C2C2E) : const Color(0xFFEEEEF0);
  Color get segThumb => dark ? const Color(0xFF636366) : Colors.white;
  Color get offInk => dark ? const Color(0xFF636366) : const Color(0xFFAEAEB2);
  Color get switchOff => dark ? const Color(0xFF39393D) : const Color(0xFFE9E9EB);
  Color get faint => const Color(0xFFC7C7CC);

  /// خلفية فاتحة من لون الثيم
  Color get tint => dark ? Color.lerp(accent, Colors.black, 0.78)! : Color.lerp(accent, Colors.white, 0.9)!;
  Color get soft => dark ? Color.lerp(accent, Colors.black, 0.7)! : Color.lerp(accent, Colors.white, 0.82)!;

  /// لون النص الملوّن: يغمق بالأخضر والبرتقالي حتى ينقرى
  Color get accentText {
    if (dark) return Color.lerp(accent, Colors.white, 0.15)!;
    return _lightAccent ? Color.lerp(accent, Colors.black, 0.35)! : accent;
  }

  /// لون الكتابة فوق لون الثيم
  Color get onAccent => _lightAccent ? const Color(0xFF111111) : Colors.white;

  static List<BoxShadow> cardShadow(bool dark) => dark
      ? const []
      : const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 2, offset: Offset(0, 1)),
          BoxShadow(color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
        ];
}

const String kUiFont = 'Plex';
const String kClockFont = 'Baloo';

/// خط الساعة الكارتوني البولد
TextStyle clockStyle(double size, Color color) => TextStyle(
      fontFamily: kClockFont,
      fontSize: size,
      height: 1.05,
      color: color,
      fontWeight: FontWeight.w800,
      fontVariations: const [FontVariation('wght', 800)],
    );

ThemeData buildTheme(Palette p) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: p.dark ? Brightness.dark : Brightness.light,
    fontFamily: kUiFont,
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: p.dark ? Brightness.dark : Brightness.light,
      primary: p.accent,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink, fontFamily: kUiFont),
    cupertinoOverrideTheme: CupertinoThemeData(primaryColor: p.accent, brightness: p.dark ? Brightness.dark : Brightness.light),
  );
}
