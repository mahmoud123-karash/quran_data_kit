import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_data_kit/quran_data_kit.dart';

import '../quran_line.dart';
import 'highlight_index.dart';
import 'parsed_quran_data.dart';

/// Shared helpers for rendering Quranic verses, ornate Ayah medallions,
/// word-level tap recognizers, and Surah/Basmallah banners across both
/// traditional Mushaf pages and Ayah List Mode.

/// Resolves the background highlight color for a bookmarked/highlighted verse,
/// matching the traditional Mushaf view opacity (`0.4`).
Color? resolveAyahHighlightColor(HighlightVerse? bookmark) =>
    bookmark?.color.withValues(alpha: 0.4);

/// Resolves the effective color for an Ayah number medallion symbol.
Color resolveAyahSymbolColor({
  required bool isDark,
  Color? ayahSymbolColor,
  Color? ayahSymbolLightColor,
  Color? ayahSymbolDarkColor,
}) {
  return ayahSymbolColor ??
      (isDark
          ? (ayahSymbolDarkColor ?? QuranLine.defaultDarkAyahSymbolColor)
          : (ayahSymbolLightColor ?? QuranLine.defaultLightAyahSymbolColor));
}

/// Builds per-token [TapGestureRecognizer]s aligned with [parsedAyah.words].
///
/// Non-word tokens (spaces and Quranic symbols) map to `null`.
List<TapGestureRecognizer?> buildAyahWordRecognizers({
  required ParsedAyahData parsedAyah,
  required void Function(
    int surahNumber,
    int verseNumber,
    int wordIndex,
    String word,
  )?
  onWordTap,
}) {
  if (onWordTap == null) return const [];

  return parsedAyah.words.map<TapGestureRecognizer?>((wordData) {
    if (wordData.isSpace ||
        wordData.isSymbol ||
        wordData.wordIndex == null ||
        wordData.logicalWord == null) {
      return null;
    }
    final surah = parsedAyah.surahNumber;
    final ayah = parsedAyah.ayahNumber;
    final wordIndex = wordData.wordIndex!;
    final logicalWord = wordData.logicalWord!;

    return TapGestureRecognizer()
      ..onTap = () => onWordTap(surah, ayah, wordIndex, logicalWord);
  }).toList();
}

/// Builds [InlineSpan] tokens for [parsedAyah], applying active [wordHighlightIndex]
/// overrides and optional [recognizers].
List<InlineSpan> buildParsedAyahWordSpans({
  required ParsedAyahData parsedAyah,
  required TextStyle baseStyle,
  required WordHighlightIndex wordHighlightIndex,
  List<TapGestureRecognizer?>? recognizers,
}) {
  final wordSpans = <InlineSpan>[];

  for (int wIdx = 0; wIdx < parsedAyah.words.length; wIdx++) {
    final wordData = parsedAyah.words[wIdx];
    var charStyle = baseStyle;

    if (!wordData.isSpace && wordData.wordIndex != null) {
      final wordHighlight = wordHighlightIndex.lookup(
        parsedAyah.surahNumber,
        parsedAyah.ayahNumber,
        wordData.wordIndex!,
      );

      if (wordHighlight != null) {
        if (wordHighlight.textColor != null) {
          charStyle = charStyle.copyWith(color: wordHighlight.textColor!);
        }
        if (!wordData.isSymbol && wordHighlight.backgroundColor != null) {
          charStyle = charStyle.copyWith(
            backgroundColor: wordHighlight.backgroundColor,
          );
        }
      }
    }

    final recognizer =
        (recognizers != null && wIdx < recognizers.length)
            ? recognizers[wIdx]
            : null;

    wordSpans.add(
      TextSpan(text: wordData.text, style: charStyle, recognizer: recognizer),
    );
  }

  return wordSpans;
}

/// Builds the [WidgetSpan] for a QCF Ayah medallion or custom [ayahNumberBuilder].
InlineSpan buildQcfAyahSymbolSpan({
  required BuildContext context,
  required int surahNumber,
  required int ayahNumber,
  required String? glyph,
  required TextStyle numberTextStyle,
  StrutStyle? strutStyle,
  required Color symbolColor,
  bool? isDark,
  Widget Function(BuildContext context, int surahNumber, int ayahNumber)?
  ayahNumberBuilder,
  double? verticalOffset,
  EdgeInsetsGeometry? padding,
  PlaceholderAlignment alignment = PlaceholderAlignment.baseline,
  TextBaseline? baseline = TextBaseline.alphabetic,
}) {
  final EdgeInsetsGeometry effectivePadding =
      padding ?? QuranLine.defaultAyahSymbolPadding;

  Widget child;
  if (ayahNumberBuilder != null) {
    child = ayahNumberBuilder(context, surahNumber, ayahNumber);
  } else {
    final Color? bakedCpalColor =
        isDark == null
            ? null
            : (isDark
                ? QdkFontLoader.ayahNumberDarkColor
                : QdkFontLoader.ayahNumberLightColor);
    final Widget glyphText = Text(
      glyph ?? '',
      style: numberTextStyle,
      strutStyle: strutStyle,
      textDirection: TextDirection.rtl,
    );

    // Skip ColorFiltered saveLayer GPU pass when the QCF font's baked CPAL
    // palette already matches the requested symbolColor.
    child =
        (bakedCpalColor != null && symbolColor == bakedCpalColor)
            ? glyphText
            : ColorFiltered(
              colorFilter: ColorFilter.mode(symbolColor, BlendMode.srcIn),
              child: glyphText,
            );
  }

  if (verticalOffset != null && verticalOffset != 0) {
    child = Transform.translate(
      offset: Offset(0, verticalOffset),
      child: child,
    );
  }

  child = Padding(padding: effectivePadding, child: child);

  return WidgetSpan(alignment: alignment, baseline: baseline, child: child);
}

/// Returns whether a separate Basmala banner applies before Ayah 1 of [surahNumber].
///
/// Surah Al-Fatihah (#1) includes the Basmala as Ayah 1 itself, and Surah
/// At-Tawbah (#9) does not open with a Basmala.
bool shouldShowBasmallahForSurah(int surahNumber) =>
    surahNumber != 1 && surahNumber != 9;

/// Builds a [SurahHeaderWidget] or delegates to [surahHeaderBuilder].
Widget buildSurahBannerWidget({
  required BuildContext context,
  required int surahNumber,
  required bool isDark,
  Widget Function(BuildContext context, int surahNumber)? surahHeaderBuilder,
  Color? surahHeaderColor,
  Color? surahHeaderLightColor,
  Color? surahHeaderDarkColor,
  Color? surahHeaderTextColor,
}) {
  return surahHeaderBuilder?.call(context, surahNumber) ??
      SurahHeaderWidget(
        surahNumber: surahNumber,
        isDark: isDark,
        color: surahHeaderColor,
        lightBannerColor: surahHeaderLightColor,
        darkBannerColor: surahHeaderDarkColor,
        textColor: surahHeaderTextColor,
      );
}

/// Builds a [BasmallahWidget] or delegates to [basmallahBuilder].
Widget buildBasmallahBannerWidget({
  required BuildContext context,
  required int surahNumber,
  required bool isDark,
  Widget Function(BuildContext context, int surahNumber)? basmallahBuilder,
  Color? basmallahColor,
}) {
  return basmallahBuilder?.call(context, surahNumber) ??
      BasmallahWidget(surahNumber, isDark: isDark, color: basmallahColor);
}

/// Builds the page-font loading state widget, using [loadingBuilder] when provided.
Widget buildPageLoadingWidget({
  required int pageIndex,
  required bool isDark,
  Widget? loadingBuilder,
}) {
  return loadingBuilder ??
      LoadingPageWidget(pageIndex: pageIndex, isDark: isDark);
}

/// Builds the page-font error state widget, using [errorBuilder] when provided.
Widget buildPageErrorWidget({
  required int pageIndex,
  required bool isDark,
  required VoidCallback onRetry,
  Widget Function(int pageIndex, VoidCallback onRetry)? errorBuilder,
}) {
  if (errorBuilder != null) {
    return errorBuilder(pageIndex, onRetry);
  }
  return ErrorLoadPageWidget(
    pageIndex: pageIndex,
    isDark: isDark,
    onError: onRetry,
  );
}
