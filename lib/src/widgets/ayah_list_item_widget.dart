import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_data_kit/quran_data_kit.dart';

import 'quran_page/ayah_span_builder.dart';
import 'quran_page/highlight_index.dart';
import 'quran_page/parsed_quran_data.dart';

/// Renders a single Quran verse (Ayah) as plain, distraction-free text
/// without cards, borders, or visual clutter.
///
/// Features:
/// - Preserves accurate Quran text, QCF Tajweed formatting (with Hafs Uthmani
///   fallback), ornate verse numbering, and strict RTL alignment.
/// - Adjustable verse [fontSize].
/// - Optional minimal [showHeader] and [showFooter] sections with custom builders
///   ([headerBuilder], [footerBuilder]).
/// - Optional inline translation ([showTranslation], [translation]).
/// - Supports bookmark and active playback highlights, word-level taps,
///   verse taps, and long-press callbacks with verse bounds.
class AyahListItemWidget extends StatefulWidget {
  /// The Ayah data model to display.
  final Ayah ayah;

  /// Whether Tajweed color-coded rendering is enabled.
  final bool isTajweed;

  /// Whether dark mode styling is applied.
  final bool isDark;

  /// Adjustable font size for the Arabic Quran verse text.
  /// Defaults to [QuranPreferences.defaultListFontSize] (`24.0`).
  final double fontSize;

  /// Whether to show the optional minimal header above the verse. Defaults to `false`.
  final bool showHeader;

  /// Whether to show the optional minimal footer below the verse. Defaults to `false`.
  final bool showFooter;

  /// Whether inline translation is shown beneath the Arabic verse. Defaults to `false`.
  final bool showTranslation;

  /// Selected translation edition used when [showTranslation] is `true`.
  final Translation translation;

  /// Whether audio recitation is currently active for this Ayah.
  final bool isPlaying;

  /// Optional external override indicating whether the QCF page font is ready.
  /// When omitted, checks and loads the page font automatically.
  final bool? fontReady;

  /// Active bookmark highlights index.
  final BookmarkIndex bookmarkIndex;

  /// Active recitation word highlights index.
  final WordHighlightIndex wordHighlightIndex;

  /// Padding around the plain Ayah content.
  final EdgeInsetsGeometry padding;

  /// Callback when the Ayah is tapped.
  final void Function(Ayah ayah)? onTap;

  /// Callback when the Ayah is long-pressed, including optional screen Y bounds.
  final void Function(
    int surahNumber,
    int verseNumber,
    LongPressStartDetails details, {
    double? ayahBottomY,
    double? ayahTopY,
  })?
  onLongPress;

  /// Callback when an individual word within the Ayah is tapped.
  final void Function(
    int surahNumber,
    int verseNumber,
    int wordIndex,
    String word,
  )?
  onWordTap;

  /// Custom text style applied to the Quranic text.
  final TextStyle? ayahStyle;

  /// Custom builder for the Ayah number medallion.
  final Widget Function(BuildContext context, int surahNumber, int ayahNumber)?
  ayahNumberBuilder;

  /// Color applied to the Ayah number medallion.
  final Color? ayahSymbolColor;

  /// Color applied to the Ayah number medallion in light mode.
  final Color? ayahSymbolLightColor;

  /// Color applied to the Ayah number medallion in dark mode.
  final Color? ayahSymbolDarkColor;

  /// Optional vertical offset to fine-tune Ayah number medallion positioning.
  final double? ayahSymbolVerticalOffset;

  /// Padding around the Ayah number medallion.
  final EdgeInsetsGeometry? ayahSymbolPadding;

  /// Optional custom builder for the Ayah header (when [showHeader] is `true`).
  final Widget Function(BuildContext context, Ayah ayah)? headerBuilder;

  /// Optional custom builder for the Ayah footer (when [showFooter] is `true`).
  final Widget Function(BuildContext context, Ayah ayah)? footerBuilder;

  const AyahListItemWidget({
    super.key,
    required this.ayah,
    this.isTajweed = true,
    required this.isDark,
    this.fontSize = QuranPreferences.defaultListFontSize,
    this.showHeader = false,
    this.showFooter = false,
    this.showTranslation = false,
    this.translation = Translation.enSaheeh,
    this.isPlaying = false,
    this.fontReady,
    this.bookmarkIndex = BookmarkIndex.empty,
    this.wordHighlightIndex = WordHighlightIndex.empty,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.onTap,
    this.onLongPress,
    this.onWordTap,
    this.ayahStyle,
    this.ayahNumberBuilder,
    this.ayahSymbolColor,
    this.ayahSymbolLightColor,
    this.ayahSymbolDarkColor,
    this.ayahSymbolVerticalOffset,
    this.ayahSymbolPadding,
    this.headerBuilder,
    this.footerBuilder,
  });

  @override
  State<AyahListItemWidget> createState() => _AyahListItemWidgetState();
}

class _AyahListItemWidgetState extends State<AyahListItemWidget> {
  bool _internalFontReady = false;
  late ParsedAyahData _parsedAyah;
  List<TapGestureRecognizer?> _wordRecognizers = [];

  bool get _effectiveFontReady => widget.fontReady ?? _internalFontReady;

  @override
  void initState() {
    super.initState();
    _parseAyah();
    if (widget.fontReady == null) {
      _checkFont();
    }
  }

  @override
  void didUpdateWidget(covariant AyahListItemWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ayah.id != widget.ayah.id) {
      _parseAyah();
      if (widget.fontReady == null) {
        _checkFont();
      }
    } else if ((oldWidget.onWordTap == null) != (widget.onWordTap == null)) {
      _rebuildRecognizers();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _parseAyah() {
    _parsedAyah = ParsedAyahCache.instance.getOrParse(widget.ayah);
    _rebuildRecognizers();
  }

  void _forwardWordTap(int surah, int verse, int wordIndex, String word) {
    widget.onWordTap?.call(surah, verse, wordIndex, word);
  }

  void _rebuildRecognizers() {
    _disposeRecognizers();
    _wordRecognizers = buildAyahWordRecognizers(
      parsedAyah: _parsedAyah,
      onWordTap: widget.onWordTap != null ? _forwardWordTap : null,
    );
  }

  void _disposeRecognizers() {
    for (final r in _wordRecognizers) {
      r?.dispose();
    }
    _wordRecognizers = [];
  }

  void _checkFont() {
    if (QdkFontLoader.isFontLoaded(widget.ayah.page)) {
      _internalFontReady = true;
      return;
    }

    _internalFontReady = false;
    QdkFontLoader.ensureFontLoaded(widget.ayah.page)
        .then((_) {
          if (mounted) {
            setState(() => _internalFontReady = true);
          }
        })
        .catchError((_) {});
  }

  void _handleLongPress(BuildContext itemCtx, LongPressStartDetails details) {
    if (widget.onLongPress == null) return;

    final box = itemCtx.findRenderObject() as RenderBox?;
    final double? topY =
        (box != null && box.hasSize) ? box.localToGlobal(Offset.zero).dy : null;
    final double? bottomY =
        (box != null && box.hasSize)
            ? box.localToGlobal(Offset(0, box.size.height)).dy
            : null;

    widget.onLongPress!(
      widget.ayah.surahNumber,
      widget.ayah.ayahNumber,
      LongPressStartDetails(
        globalPosition: Offset(
          details.globalPosition.dx,
          bottomY ?? details.globalPosition.dy,
        ),
        localPosition: details.localPosition,
      ),
      ayahBottomY: bottomY,
      ayahTopY: topY,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bookmarkHighlight = widget.bookmarkIndex.lookup(
      widget.ayah.surahNumber,
      widget.ayah.ayahNumber,
    );
    final bool isBookmarked = bookmarkHighlight != null;

    final Color? backgroundTint =
        resolveAyahHighlightColor(bookmarkHighlight) ??
        (widget.isPlaying
            ? theme.colorScheme.primary.withValues(
              alpha: widget.isDark ? 0.14 : 0.06,
            )
            : null);

    return RepaintBoundary(
      child: Builder(
        builder: (itemCtx) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap:
                widget.onTap != null ? () => widget.onTap!(widget.ayah) : null,
            onLongPressStart:
                widget.onLongPress != null
                    ? (details) => _handleLongPress(itemCtx, details)
                    : null,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4.0),
                color: backgroundTint,
              ),
              padding: widget.padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.showHeader) ...[
                    widget.headerBuilder?.call(context, widget.ayah) ??
                        _buildDefaultHeader(
                          theme,
                          isBookmarked,
                          bookmarkHighlight?.color,
                        ),
                    const SizedBox(height: 6),
                  ],
                  _buildArabicVerseText(context),
                  if (widget.showTranslation) ...[
                    const SizedBox(height: 8),
                    _buildTranslationText(theme),
                  ],
                  if (widget.showFooter) ...[
                    const SizedBox(height: 6),
                    widget.footerBuilder?.call(context, widget.ayah) ??
                        _buildDefaultFooter(theme),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDefaultHeader(
    ThemeData theme,
    bool isBookmarked,
    Color? bookmarkColor,
  ) {
    final Color mutedColor =
        widget.isDark
            ? Colors.white.withValues(alpha: 0.55)
            : theme.colorScheme.onSurface.withValues(alpha: 0.55);

    return Row(
      children: [
        Text(
          '${widget.ayah.surahNameAr} • ${widget.ayah.surahNumber}:${widget.ayah.ayahNumber}',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: mutedColor,
          ),
        ),
        if (widget.ayah.sajda) ...[
          const SizedBox(width: 8),
          Text(
            sajdahLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color:
                  widget.isDark
                      ? const Color(0xFFE57373)
                      : const Color(0xFFB3261E),
            ),
          ),
        ],
        const Spacer(),
        if (widget.isPlaying)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Icon(
              Icons.graphic_eq_rounded,
              size: 15,
              color: theme.colorScheme.primary,
            ),
          ),
        if (isBookmarked)
          Icon(
            Icons.bookmark_rounded,
            size: 15,
            color: bookmarkColor ?? const Color(0xFFC59A3F),
          ),
      ],
    );
  }

  Widget _buildDefaultFooter(ThemeData theme) {
    final Color mutedColor =
        widget.isDark
            ? Colors.white.withValues(alpha: 0.50)
            : theme.colorScheme.onSurface.withValues(alpha: 0.50);

    return Row(
      children: [
        Text(
          '${getJuzName(widget.ayah.jozz, isArabic: false)} • Page ${widget.ayah.page}',
          style: TextStyle(fontSize: 11.5, color: mutedColor),
        ),
        if (widget.isPlaying) ...[
          const Spacer(),
          Text(
            'Reciting',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildArabicVerseText(BuildContext context) {
    final bool useQcf = _effectiveFontReady;
    final int pageNum = widget.ayah.page;
    final TextStyle baseStyle = _resolveVerseBaseStyle(useQcf, pageNum);
    final Color effectiveSymbolColor = resolveAyahSymbolColor(
      isDark: widget.isDark,
      ayahSymbolColor: widget.ayahSymbolColor,
      ayahSymbolLightColor: widget.ayahSymbolLightColor,
      ayahSymbolDarkColor: widget.ayahSymbolDarkColor,
    );

    if (useQcf && _parsedAyah.words.isNotEmpty) {
      return _buildQcfVerseText(
        context: context,
        baseStyle: baseStyle,
        symbolColor: effectiveSymbolColor,
        pageNum: pageNum,
      );
    }

    return _buildHafsFallbackVerseText(
      context: context,
      baseStyle: baseStyle,
      symbolColor: effectiveSymbolColor,
    );
  }

  TextStyle _resolveVerseBaseStyle(bool useQcf, int pageNum) {
    if (widget.ayahStyle != null) {
      return widget.ayahStyle!.fontSize != null
          ? widget.ayahStyle!
          : widget.ayahStyle!.copyWith(fontSize: widget.fontSize);
    }
    if (useQcf) {
      return QuranTextStyles.qcfStyle(
        pageNumber: pageNum,
        isTajweed: widget.isTajweed,
        isDark: widget.isDark,
        fontSize: widget.fontSize,
        height: 1.9,
      );
    }
    return QuranTextStyles.hafsStyle(
      fontSize: widget.fontSize,
      height: 1.9,
      color: widget.isDark ? Colors.white : Colors.black,
    );
  }

  Widget _buildQcfVerseText({
    required BuildContext context,
    required TextStyle baseStyle,
    required Color symbolColor,
    required int pageNum,
  }) {
    final wordSpans = buildParsedAyahWordSpans(
      parsedAyah: _parsedAyah,
      baseStyle: baseStyle,
      wordHighlightIndex: widget.wordHighlightIndex,
      recognizers: _wordRecognizers,
    );

    if (widget.ayahNumberBuilder != null || _parsedAyah.glyph != null) {
      wordSpans.add(
        buildQcfAyahSymbolSpan(
          context: context,
          surahNumber: widget.ayah.surahNumber,
          ayahNumber: widget.ayah.ayahNumber,
          glyph: _parsedAyah.glyph,
          numberTextStyle: baseStyle.copyWith(
            fontFamily: QuranTextStyles.getQcfFontFamily(
              pageNumber: pageNum,
              isTajweed: widget.isTajweed,
              isDark: widget.isDark,
            ),
          ),
          symbolColor: symbolColor,
          isDark: widget.isDark,
          ayahNumberBuilder: widget.ayahNumberBuilder,
          verticalOffset: widget.ayahSymbolVerticalOffset,
          padding: widget.ayahSymbolPadding,
          alignment: PlaceholderAlignment.middle,
          baseline: null,
        ),
      );
    }

    return _wrapRtlRichText(wordSpans);
  }

  Widget _buildHafsFallbackVerseText({
    required BuildContext context,
    required TextStyle baseStyle,
    required Color symbolColor,
  }) {
    final verseText = widget.ayah.ayah.replaceAll('\n', ' ').trim();
    final endSymbol = getVerseEndSymbol(widget.ayah.ayahNumber);
    final cleanedVerseText =
        verseText.replaceFirst(RegExp(r'[\s\u00A0]*[\d٠-٩]+$'), '').trimRight();

    return _wrapRtlRichText([
      TextSpan(text: '$cleanedVerseText ', style: baseStyle),
      widget.ayahNumberBuilder != null
          ? WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: widget.ayahNumberBuilder!(
              context,
              widget.ayah.surahNumber,
              widget.ayah.ayahNumber,
            ),
          )
          : TextSpan(
            text: endSymbol,
            style: baseStyle.copyWith(color: symbolColor),
          ),
    ]);
  }

  Widget _wrapRtlRichText(List<InlineSpan> spans) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Text.rich(
        TextSpan(children: spans),
        textAlign: TextAlign.right,
        textDirection: TextDirection.rtl,
      ),
    );
  }

  Widget _buildTranslationText(ThemeData theme) {
    String translationText;
    try {
      translationText = getVerseTranslation(
        widget.ayah.surahNumber,
        widget.ayah.ayahNumber,
        translation: widget.translation,
      );
    } catch (_) {
      translationText = '';
    }

    if (translationText.isEmpty) {
      return const SizedBox.shrink();
    }

    final isRtlLanguage =
        widget.translation == Translation.urdu ||
        widget.translation == Translation.faHusseinDari;

    return Directionality(
      textDirection: isRtlLanguage ? TextDirection.rtl : TextDirection.ltr,
      child: Text(
        translationText,
        style: TextStyle(
          fontSize: 14.5,
          height: 1.5,
          color:
              widget.isDark
                  ? Colors.white.withValues(alpha: 0.80)
                  : theme.colorScheme.onSurface.withValues(alpha: 0.78),
        ),
        textAlign: isRtlLanguage ? TextAlign.right : TextAlign.left,
      ),
    );
  }
}
