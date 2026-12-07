import 'package:material_ui/material_ui.dart';

class QuranTextStyles {
  QuranTextStyles._();

  static Color get defaultLightColor => Colors.white;

  static Color get defaultDarkColor => Colors.black;

  static Color defaultTextColor({required bool isDark, Color? color}) =>
      color ?? (isDark ? defaultLightColor : defaultDarkColor);

  static String getQcfFontFamily({
    required int pageNumber,
    required bool isTajweed,
    required bool isDark,
  }) {
    final pageStr = pageNumber.toString().padLeft(3, '0');
    final base = 'QCF4${pageStr}_COLOR-Regular';

    if (isTajweed) {
      return isDark ? '$base-d' : base;
    }

    return isDark ? '$base-nd' : '$base-n';
  }

  static TextStyle qcfStyle({
    required int pageNumber,
    required bool isTajweed,
    required bool isDark,
    Color? color,
    double fontSize = 23.55,
    double? height,
  }) {
    return TextStyle(
      fontFamily: getQcfFontFamily(
        pageNumber: pageNumber,
        isTajweed: isTajweed,
        isDark: isDark,
      ),
      color: defaultTextColor(isDark: isDark, color: color),
      fontSize: fontSize,
      height: height,
    );
  }

  static TextStyle hafsStyle({
    double fontSize = 23.55,
    Color? color,
    double? height,
    FontWeight? fontWeight,
    required bool isDark,
  }) {
    return TextStyle(
      fontFamily: 'hafs',
      package: 'quran_data_kit',
      color: defaultTextColor(isDark: isDark, color: color),
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
    );
  }

  static TextStyle surahHeaderStyle({
    double fontSize = 30,
    Color? color,
    required bool isDark,
  }) {
    return TextStyle(
      fontFamily: 'arsura',
      package: 'quran_data_kit',
      color: defaultTextColor(isDark: isDark, color: color),
      fontSize: fontSize,
    );
  }

  static TextStyle basmallahStyle({
    double fontSize = 30,
    Color? color,
    required bool isDark,
  }) {
    return TextStyle(
      fontFamily: 'QCF4_BSML',
      package: 'quran_data_kit',
      color: defaultTextColor(isDark: isDark, color: color),
      fontSize: fontSize,
    );
  }
}
