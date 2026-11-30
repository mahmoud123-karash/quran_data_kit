import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_data_kit/quran_data_kit.dart';

import 'quran_page/ayah_span_builder.dart';
import 'quran_page/highlight_index.dart';
import 'quran_page/parsed_quran_data.dart';

/// Renders a single line of Quranic text with responsive font scaling,
/// word-by-word tap recognizers, highlight overlays, and ornate Ayah medallions.
class QuranLine extends StatefulWidget {
  final List<ParsedAyahData> parsedAyahs;
  final int pageNumber;
  final WordHighlightIndex wordHighlightIndex;
  final BookmarkIndex bookmarkIndex;
  final BoxFit boxFit;
  final void Function(
    int surahNumber,
    int verseNumber,
    LongPressStartDetails details,
  )?
  onLongPress;
  final void Function(
    int surahNumber,
    int verseNumber,
    int wordIndex,
    String word,
  )?
  onWordTap;
  final TextStyle? ayahStyle;
  final bool isTajweed;
  final bool isDark;

  /// Optional custom builder for Ayah number medallions.
  final Widget Function(BuildContext context, int surahNumber, int ayahNumber)?
  ayahNumberBuilder;

  /// Color applied to the Ayah number medallion symbol.
  final Color? ayahSymbolColor;

  /// Custom color applied to the Ayah number medallion in light mode.
  final Color? ayahSymbolLightColor;

  /// Custom color applied to the Ayah number medallion in dark mode.
  final Color? ayahSymbolDarkColor;

  /// Optional vertical offset to fine-tune Ayah number medallion positioning.
  final double? ayahSymbolVerticalOffset;

  /// Optional padding around the Ayah number medallion (left and right spacing).
  final EdgeInsetsGeometry? ayahSymbolPadding;

  const QuranLine({
    super.key,
    required this.parsedAyahs,
    required this.pageNumber,
    this.wordHighlightIndex = WordHighlightIndex.empty,
    this.bookmarkIndex = BookmarkIndex.empty,
    this.boxFit = BoxFit.fill,
    this.onLongPress,
    this.onWordTap,
    this.ayahStyle,
    this.isTajweed = true,
    this.isDark = false,
    this.ayahNumberBuilder,
    this.ayahSymbolColor,
    this.ayahSymbolLightColor,
    this.ayahSymbolDarkColor,
    this.ayahSymbolVerticalOffset,
    this.ayahSymbolPadding,
  });

  /// Default Ayah number medallion symbol color in light mode (matching banner).
  static const Color defaultLightAyahSymbolColor =
      SurahHeaderWidget.defaultLightBannerColor;

  /// Default Ayah number medallion symbol color in dark mode (matching banner).
  static const Color defaultDarkAyahSymbolColor =
      SurahHeaderWidget.defaultDarkBannerColor;

  /// Default horizontal padding around the Ayah number medallion symbol.
  static const EdgeInsetsGeometry defaultAyahSymbolPadding =
      EdgeInsets.symmetric(horizontal: 2.0);

  @override
  State<QuranLine> createState() => QuranLineState();
}

/// State for [QuranLine], exposing [resolveAyahAtGlobalPosition] so enclosing
/// line-slot containers can map padding/inter-line long presses to an Ayah.
class QuranLineState extends State<QuranLine> {
  List<List<TapGestureRecognizer?>> _recognizers = [];
  List<GlobalKey> _ayahSegmentKeys = [];
  Widget? _cachedBuild;

  late TextStyle _mainTextStyle;
  late TextStyle _numberTextStyle;
  late StrutStyle _strutStyle;

  @override
  void initState() {
    super.initState();
    _syncSegmentKeys();
    _syncRecognizers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _buildStyles();
    _cachedBuild = null;
  }

  @override
  void didUpdateWidget(covariant QuranLine oldWidget) {
    super.didUpdateWidget(oldWidget);

    final bool wordTapToggled =
        (oldWidget.onWordTap == null) != (widget.onWordTap == null);
    final bool longPressToggled =
        (oldWidget.onLongPress == null) != (widget.onLongPress == null);

    if (oldWidget.parsedAyahs != widget.parsedAyahs) {
      _syncSegmentKeys();
    }
    if (oldWidget.parsedAyahs != widget.parsedAyahs || wordTapToggled) {
      _syncRecognizers();
    }

    final bool styleChanged =
        oldWidget.pageNumber != widget.pageNumber ||
        oldWidget.isDark != widget.isDark ||
        oldWidget.isTajweed != widget.isTajweed ||
        oldWidget.ayahStyle != widget.ayahStyle;

    if (styleChanged) {
      _buildStyles();
    }

    if (styleChanged ||
        oldWidget.parsedAyahs != widget.parsedAyahs ||
        oldWidget.wordHighlightIndex != widget.wordHighlightIndex ||
        oldWidget.bookmarkIndex != widget.bookmarkIndex ||
        oldWidget.boxFit != widget.boxFit ||
        oldWidget.ayahNumberBuilder != widget.ayahNumberBuilder ||
        oldWidget.ayahSymbolColor != widget.ayahSymbolColor ||
        oldWidget.ayahSymbolLightColor != widget.ayahSymbolLightColor ||
        oldWidget.ayahSymbolDarkColor != widget.ayahSymbolDarkColor ||
        oldWidget.ayahSymbolVerticalOffset != widget.ayahSymbolVerticalOffset ||
        oldWidget.ayahSymbolPadding != widget.ayahSymbolPadding ||
        wordTapToggled ||
        longPressToggled) {
      _cachedBuild = null;
    }
  }

  void _forwardWordTap(int surah, int verse, int wordIndex, String word) {
    widget.onWordTap?.call(surah, verse, wordIndex, word);
  }

  void _syncRecognizers() {
    _disposeRecognizers();
    if (widget.onWordTap == null) {
      return;
    }

    _recognizers =
        widget.parsedAyahs
            .map(
              (ayahData) => buildAyahWordRecognizers(
                parsedAyah: ayahData,
                onWordTap: _forwardWordTap,
              ),
            )
            .toList();
  }

  void _disposeRecognizers() {
    for (final ayahRecognizers in _recognizers) {
      for (final r in ayahRecognizers) {
        r?.dispose();
      }
    }
    _recognizers.clear();
  }

  void _buildStyles() {
    final defaultStyle =
        widget.ayahStyle ??
        QuranTextStyles.qcfStyle(
          height: 1.45,
          pageNumber: widget.pageNumber,
          isTajweed: widget.isTajweed,
          isDark: widget.isDark,
        );

    _mainTextStyle = defaultStyle.copyWith(height: null, color: null);
    _numberTextStyle = _mainTextStyle.copyWith(
      fontSize: _mainTextStyle.fontSize,
      fontFamily: QuranTextStyles.getQcfFontFamily(
        pageNumber: widget.pageNumber,
        isTajweed: widget.isTajweed,
        isDark: widget.isDark,
      ),
    );
    _strutStyle = StrutStyle.fromTextStyle(
      _mainTextStyle,
      forceStrutHeight: true,
    );
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _syncSegmentKeys() {
    _ayahSegmentKeys = List.generate(
      widget.parsedAyahs.length,
      (_) => GlobalKey(),
    );
  }

  /// Resolves which [ParsedAyahData] on this line corresponds to [globalPosition].
  ///
  /// Matches any Ayah segment containing `globalPosition.dx`, or otherwise picks
  /// the horizontally nearest segment so presses in inter-line padding, margins,
  /// or spaces between words resolve to the expected verse.
  ParsedAyahData? resolveAyahAtGlobalPosition(Offset globalPosition) {
    if (widget.parsedAyahs.isEmpty) return null;
    if (widget.parsedAyahs.length == 1) return widget.parsedAyahs.first;

    ParsedAyahData? closestAyah;
    double minHorizontalDist = double.infinity;

    for (int i = 0; i < widget.parsedAyahs.length; i++) {
      if (i >= _ayahSegmentKeys.length) break;
      final box =
          _ayahSegmentKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;

      final double x1 = box.localToGlobal(Offset.zero).dx;
      final double x2 = box.localToGlobal(Offset(box.size.width, 0)).dx;
      final double left = x1 < x2 ? x1 : x2;
      final double right = x1 > x2 ? x1 : x2;

      if (globalPosition.dx >= left && globalPosition.dx <= right) {
        return widget.parsedAyahs[i];
      }

      final double dxDist =
          globalPosition.dx < left
              ? left - globalPosition.dx
              : globalPosition.dx - right;

      if (dxDist < minHorizontalDist) {
        minHorizontalDist = dxDist;
        closestAyah = widget.parsedAyahs[i];
      }
    }

    return closestAyah ?? widget.parsedAyahs.first;
  }

  void _handleLineLongPress(LongPressStartDetails details) {
    final ayahData = resolveAyahAtGlobalPosition(details.globalPosition);
    if (ayahData == null) return;

    final int segmentIdx = widget.parsedAyahs.indexOf(ayahData);
    final box =
        (segmentIdx >= 0 && segmentIdx < _ayahSegmentKeys.length)
            ? _ayahSegmentKeys[segmentIdx].currentContext?.findRenderObject()
                as RenderBox?
            : null;
    final double bottomY =
        (box != null && box.hasSize)
            ? box.localToGlobal(Offset(0, box.size.height)).dy
            : details.globalPosition.dy;

    widget.onLongPress?.call(
      ayahData.surahNumber,
      ayahData.ayahNumber,
      LongPressStartDetails(
        globalPosition: Offset(details.globalPosition.dx, bottomY),
        localPosition: details.localPosition,
      ),
    );
  }

  InlineSpan _buildAyahSymbol(BuildContext context, ParsedAyahData ayahData) {
    final Color effectiveSymbolColor = resolveAyahSymbolColor(
      isDark: widget.isDark,
      ayahSymbolColor: widget.ayahSymbolColor,
      ayahSymbolLightColor: widget.ayahSymbolLightColor,
      ayahSymbolDarkColor: widget.ayahSymbolDarkColor,
    );

    return buildQcfAyahSymbolSpan(
      context: context,
      surahNumber: ayahData.surahNumber,
      ayahNumber: ayahData.ayahNumber,
      glyph: ayahData.glyph,
      numberTextStyle: _numberTextStyle,
      strutStyle: _strutStyle,
      symbolColor: effectiveSymbolColor,
      isDark: widget.isDark,
      ayahNumberBuilder: widget.ayahNumberBuilder,
      verticalOffset: widget.ayahSymbolVerticalOffset,
      padding: widget.ayahSymbolPadding,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.parsedAyahs.isEmpty) return const SizedBox.shrink();
    if (_cachedBuild != null) return _cachedBuild!;

    final textWidget = RichText(
      textDirection: TextDirection.rtl,
      strutStyle: _strutStyle,
      text: TextSpan(
        style: _mainTextStyle,
        children: List.generate(widget.parsedAyahs.length, (ayahIdx) {
          final ayahData = widget.parsedAyahs[ayahIdx];

          final bookmark = widget.bookmarkIndex.lookup(
            ayahData.surahNumber,
            ayahData.ayahNumber,
          );
          final highlightColor = resolveAyahHighlightColor(bookmark);
          final wordSpans = buildParsedAyahWordSpans(
            parsedAyah: ayahData,
            baseStyle: _mainTextStyle,
            wordHighlightIndex: widget.wordHighlightIndex,
            recognizers:
                ayahIdx < _recognizers.length ? _recognizers[ayahIdx] : null,
          );

          if (ayahData.glyph != null) {
            wordSpans.add(_buildAyahSymbol(context, ayahData));
          }

          return WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Container(
              key: _ayahSegmentKeys[ayahIdx],
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4.0),
                color: highlightColor,
              ),
              child: Text.rich(
                TextSpan(style: _mainTextStyle, children: wordSpans),
                textDirection: TextDirection.rtl,
                strutStyle: _strutStyle,
              ),
            ),
          );
        }),
      ),
    );

    final fittedLine = FittedBox(fit: widget.boxFit, child: textWidget);
    final Widget result =
        widget.onLongPress == null
            ? fittedLine
            : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPressStart: _handleLineLongPress,
              child: fittedLine,
            );
    _cachedBuild = result;
    return result;
  }
}
