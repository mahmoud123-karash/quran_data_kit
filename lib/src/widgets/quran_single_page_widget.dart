import 'package:material_ui/material_ui.dart';
import 'package:quran_data_kit/quran_data_kit.dart';

import 'quran_line.dart';
import 'quran_page/ayah_span_builder.dart';
import 'quran_page/highlight_index.dart';
import 'quran_page/page_font_mixin.dart';
import 'quran_page/parsed_quran_data.dart';

/// Renders a single page of the Quran, including Surah headers, Basmallah,
/// and line-by-line verse text with responsive layout and Tajweed support.
class QuranSinglePageWidget extends StatefulWidget {
  /// The data model representing the lines and verses of this page.
  final QuranPage page;

  /// The 1-based page number being rendered (1–604).
  final int pageIndex;

  /// Pre-computed index for active word highlights.
  final WordHighlightIndex wordHighlightIndex;

  /// Pre-computed index for active bookmark highlights.
  final BookmarkIndex bookmarkIndex;

  /// Callback fired when a verse on this page is long-pressed.
  final void Function(
    int surahNumber,
    int verseNumber,
    LongPressStartDetails details, {
    double? ayahBottomY,
    double? ayahTopY,
  })?
  onLongPress;

  /// Callback fired when an individual word is tapped.
  final void Function(
    int surahNumber,
    int verseNumber,
    int wordIndex,
    String word,
  )?
  onWordTap;

  /// Optional PageController passed from parent context.
  final PageController? pageController;

  /// Custom builder for Surah headers.
  final Widget Function(BuildContext context, int surahNumber)?
  surahHeaderBuilder;

  /// Custom builder for the Basmallah graphic or text.
  final Widget Function(BuildContext context, int surahNumber)?
  basmallahBuilder;

  /// Custom builder for the header of the page (e.g. Juz / Hizb / Page markers).
  final Widget Function(BuildContext context, int pageIndex)? pageHeaderBuilder;

  /// Custom builder for the footer of the page (e.g. Juz / Hizb / Page markers).
  final Widget Function(BuildContext context, int pageIndex)? pageFooterBuilder;

  /// Custom builder for Ayah number medallions.
  final Widget Function(BuildContext context, int surahNumber, int ayahNumber)?
  ayahNumberBuilder;

  /// General color applied to the Surah header banner and text.
  final Color? surahHeaderColor;

  /// Custom color applied to the Surah header banner in light mode.
  final Color? surahHeaderLightColor;

  /// Custom color applied to the Surah header banner in dark mode.
  final Color? surahHeaderDarkColor;

  /// Custom color applied to the Surah title text inside the banner.
  final Color? surahHeaderTextColor;

  /// Bottom padding placed after the Surah header before the Basmallah.
  final double? surahHeaderBottomPadding;

  /// Color applied to the Basmallah text.
  final Color? basmallahColor;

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

  /// Custom text style applied to the verses.
  final TextStyle? ayahStyle;

  /// Enables or disables Tajweed color-coded rendering.
  final bool isTajweed;

  /// Indicates if the application is currently rendered in dark mode.
  final bool isDark;

  /// Spatial mapping of words to their specific line boundaries.
  final Map<int, Map<String, int>> lineOffsets;

  /// Forces standard portrait aspect-ratio constraints in landscape orientations.
  final bool forceFitConstraints;

  /// Custom builder displayed when the page font fails to load.
  final Widget Function(int pageIndex, VoidCallback onRetry)? errorBuilder;

  /// Custom widget displayed while the page font is loading.
  final Widget? loadingBuilder;

  const QuranSinglePageWidget({
    super.key,
    required this.page,
    required this.pageIndex,
    this.wordHighlightIndex = WordHighlightIndex.empty,
    this.bookmarkIndex = BookmarkIndex.empty,
    this.onLongPress,
    this.onWordTap,
    this.pageController,
    this.surahHeaderBuilder,
    this.basmallahBuilder,
    this.pageHeaderBuilder,
    this.pageFooterBuilder,
    this.ayahNumberBuilder,
    this.surahHeaderColor,
    this.surahHeaderLightColor,
    this.surahHeaderDarkColor,
    this.surahHeaderTextColor,
    this.surahHeaderBottomPadding,
    this.basmallahColor,
    this.ayahSymbolColor,
    this.ayahSymbolLightColor,
    this.ayahSymbolDarkColor,
    this.ayahSymbolVerticalOffset,
    this.ayahSymbolPadding,
    this.ayahStyle,
    required this.isDark,
    this.isTajweed = true,
    required this.lineOffsets,
    required this.forceFitConstraints,
    this.errorBuilder,
    this.loadingBuilder,
  });

  @override
  State<QuranSinglePageWidget> createState() => _QuranSinglePageWidgetState();
}

class _QuranSinglePageWidgetState extends State<QuranSinglePageWidget>
    with PageFontLoaderMixin<QuranSinglePageWidget> {
  static const int _standardLinesPerPage = 15;

  final Map<int, GlobalKey> _lineKeys = {};
  final Map<int, GlobalKey<QuranLineState>> _quranLineKeys = {};

  @override
  int get fontPageIndex => widget.pageIndex;

  @override
  bool get isPageDark => widget.isDark;

  @override
  Widget? get pageLoadingBuilder => widget.loadingBuilder;

  @override
  Widget Function(int pageIndex, VoidCallback onRetry)? get pageErrorBuilder =>
      widget.errorBuilder;

  @override
  void initState() {
    super.initState();
    checkPageFont();
  }

  @override
  void didUpdateWidget(covariant QuranSinglePageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageIndex != widget.pageIndex) {
      _lineKeys.clear();
      _quranLineKeys.clear();
      checkPageFont();
    }
  }

  void _handleVerseLongPress(
    int surahNumber,
    int verseNumber,
    LongPressStartDetails details,
  ) {
    // Locate the first and last line of this verse on the current page
    final firstLineIdx = widget.page.lines.indexWhere(
      (l) => l.ayahs.any(
        (a) => a.surahNumber == surahNumber && a.ayahNumber == verseNumber,
      ),
    );
    final lastLineIdx = widget.page.lines.lastIndexWhere(
      (l) => l.ayahs.any(
        (a) => a.surahNumber == surahNumber && a.ayahNumber == verseNumber,
      ),
    );

    double? ayahBottomY;
    double? ayahTopY;

    if (lastLineIdx != -1) {
      final key = _lineKeys[lastLineIdx];
      final renderBox = key?.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null && renderBox.hasSize) {
        ayahBottomY =
            renderBox.localToGlobal(Offset(0, renderBox.size.height)).dy;
      }
    }

    if (firstLineIdx != -1) {
      final key = _lineKeys[firstLineIdx];
      final renderBox = key?.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null && renderBox.hasSize) {
        ayahTopY = renderBox.localToGlobal(Offset.zero).dy;
      }
    }

    widget.onLongPress?.call(
      surahNumber,
      verseNumber,
      LongPressStartDetails(
        globalPosition: Offset(
          details.globalPosition.dx,
          ayahBottomY ?? details.globalPosition.dy,
        ),
        localPosition: details.localPosition,
      ),
      ayahBottomY: ayahBottomY,
      ayahTopY: ayahTopY,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isPageFontReady) {
      return buildPageFontFallback();
    }

    final orientation = MediaQuery.of(context).orientation;

    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final Size availableSize = Size(
            constraints.maxWidth,
            constraints.maxHeight,
          );

          if (widget.pageIndex == 1 || widget.pageIndex == 2) {
            return _buildFirstTwoPages(context, availableSize, orientation);
          } else {
            return _buildStandardPage(context, availableSize, orientation);
          }
        },
      ),
    );
  }

  Widget _buildSurahHeaderWidget(
    BuildContext context,
    int surahNumber,
    bool shouldFit,
  ) {
    final Widget header = buildSurahBannerWidget(
      context: context,
      surahNumber: surahNumber,
      isDark: widget.isDark,
      surahHeaderBuilder: widget.surahHeaderBuilder,
      surahHeaderColor: widget.surahHeaderColor,
      surahHeaderLightColor: widget.surahHeaderLightColor,
      surahHeaderDarkColor: widget.surahHeaderDarkColor,
      surahHeaderTextColor: widget.surahHeaderTextColor,
    );
    return shouldFit ? Expanded(child: Center(child: header)) : header;
  }

  Widget _buildBasmallahWidget(
    BuildContext context,
    int surahNumber,
    bool shouldFit,
  ) {
    final Widget basmallah = buildBasmallahBannerWidget(
      context: context,
      surahNumber: surahNumber,
      isDark: widget.isDark,
      basmallahBuilder: widget.basmallahBuilder,
      basmallahColor: widget.basmallahColor,
    );
    return shouldFit ? Expanded(child: Center(child: basmallah)) : basmallah;
  }

  /// Constructs the layout specifically tailored for the first two pages of the Quran (Al-Fatihah and start of Al-Baqarah).
  Widget _buildFirstTwoPages(
    BuildContext context,
    Size availableSize,
    Orientation orientation,
  ) {
    final bool shouldFit =
        (orientation == Orientation.portrait) || widget.forceFitConstraints;
    final List<Widget> children = [];

    if (widget.pageHeaderBuilder != null) {
      children.add(widget.pageHeaderBuilder!(context, widget.pageIndex));
    }

    final List<Widget> flexChildren = [];

    if (widget.page.ayahs.isNotEmpty) {
      final int firstSurah = widget.page.ayahs[0].surahNumber;
      flexChildren.add(_buildSurahHeaderWidget(context, firstSurah, shouldFit));

      final double spacing = widget.surahHeaderBottomPadding ?? 16.0;
      if (spacing > 0) {
        flexChildren.add(SizedBox(height: spacing));
      }

      if (widget.pageIndex == 2) {
        flexChildren.add(_buildBasmallahWidget(context, firstSurah, shouldFit));
      }
    }

    for (int i = 0; i < widget.page.lines.length; i++) {
      final line = widget.page.lines[i];

      const bool isCentered = true;
      final BoxFit fit = BoxFit.scaleDown;

      final lineKey = _lineKeys.putIfAbsent(i, () => GlobalKey());
      final lineWidget = _buildQuranLine(
        line,
        availableSize,
        fit,
        i,
        shouldFit,
        isCentered: isCentered,
      );

      final wrappedLine = KeyedSubtree(key: lineKey, child: lineWidget);

      flexChildren.add(
        _buildInteractiveLineSlot(
          lineIndex: i,
          lineWidget: wrappedLine,
          shouldFit: shouldFit,
          unscaledPadding: const EdgeInsets.symmetric(vertical: 8.0),
          fitContent: Center(child: wrappedLine),
        ),
      );
    }

    if (shouldFit) {
      final int flexCount = flexChildren.whereType<Expanded>().length;
      final int emptyFlex = (_standardLinesPerPage - flexCount).clamp(
        0,
        _standardLinesPerPage,
      );
      if (emptyFlex > 0) {
        final int topEmpty = emptyFlex ~/ 2;
        final int bottomEmpty = emptyFlex - topEmpty;
        if (topEmpty > 0) children.add(Spacer(flex: topEmpty));
        children.addAll(flexChildren);
        if (bottomEmpty > 0) children.add(Spacer(flex: bottomEmpty));
      } else {
        children.addAll(flexChildren);
      }
    } else {
      children.addAll(flexChildren);
    }

    if (widget.pageFooterBuilder != null) {
      children.add(widget.pageFooterBuilder!(context, widget.pageIndex));
    }

    return _wrapPageContent(
      children,
      shouldFit: shouldFit,
      horizontalPadding: 8.0,
    );
  }

  /// Constructs the layout for standard Quran pages (Pages 3–604).
  Widget _buildStandardPage(
    BuildContext context,
    Size availableSize,
    Orientation orientation,
  ) {
    final bool shouldFit =
        (orientation == Orientation.portrait) || widget.forceFitConstraints;
    final Set<String> newSurahs = <String>{};
    final List<Widget> children = [];

    if (widget.pageHeaderBuilder != null) {
      children.add(widget.pageHeaderBuilder!(context, widget.pageIndex));
    }

    for (int lineIdx = 0; lineIdx < widget.page.lines.length; lineIdx++) {
      final line = widget.page.lines[lineIdx];

      bool isFirstAyahInSurah = false;
      if (line.ayahs.isNotEmpty) {
        if (line.ayahs[0].ayahNumber == 1 &&
            !newSurahs.contains(line.ayahs[0].surahNameAr)) {
          newSurahs.add(line.ayahs[0].surahNameAr);
          isFirstAyahInSurah = true;
        }
      }

      if (isFirstAyahInSurah && line.ayahs.isNotEmpty) {
        final int surahNumber = line.ayahs[0].surahNumber;
        children.add(_buildSurahHeaderWidget(context, surahNumber, shouldFit));

        final double spacing = widget.surahHeaderBottomPadding ?? 12.0;
        if (spacing > 0) {
          children.add(SizedBox(height: spacing));
        }

        if (surahNumber != 9) {
          children.add(_buildBasmallahWidget(context, surahNumber, shouldFit));
        }
      }

      final bool isCentered = line.ayahs.isNotEmpty && line.ayahs.last.centered;
      final BoxFit fit =
          isCentered
              ? BoxFit.scaleDown
              : (shouldFit ? BoxFit.contain : BoxFit.fitWidth);

      final lineKey = _lineKeys.putIfAbsent(lineIdx, () => GlobalKey());

      Widget lineWidget = _buildQuranLine(
        line,
        availableSize,
        fit,
        lineIdx,
        shouldFit,
        isCentered: isCentered,
      );

      if (isCentered) {
        lineWidget = Center(
          child: FractionallySizedBox(widthFactor: 0.98, child: lineWidget),
        );
      } else {
        lineWidget = Center(
          child: SizedBox(width: double.infinity, child: lineWidget),
        );
      }

      lineWidget = KeyedSubtree(key: lineKey, child: lineWidget);

      children.add(
        _buildInteractiveLineSlot(
          lineIndex: lineIdx,
          lineWidget: lineWidget,
          shouldFit: shouldFit,
          unscaledPadding: const EdgeInsets.only(bottom: 8.0),
        ),
      );
    }

    if (shouldFit) {
      final int flexCount = children.whereType<Expanded>().length;
      if (flexCount > 0 && flexCount < _standardLinesPerPage) {
        children.add(Spacer(flex: _standardLinesPerPage - flexCount));
      }
    }

    if (widget.pageFooterBuilder != null) {
      children.add(widget.pageFooterBuilder!(context, widget.pageIndex));
    }

    return _wrapPageContent(
      children,
      shouldFit: shouldFit,
      horizontalPadding: 4.0,
    );
  }

  Widget _wrapPageContent(
    List<Widget> children, {
    required bool shouldFit,
    required double horizontalPadding,
  }) {
    final pageContent = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 4.0,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    return shouldFit
        ? pageContent
        : Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: pageContent,
          ),
        );
  }

  /// Wraps a line slot (including any flex spacing, centering margins, and
  /// vertical padding between lines) so long-pressing empty padding triggers
  /// [QuranSinglePageWidget.onLongPress] for the resolved Ayah on that line.
  Widget _buildInteractiveLineSlot({
    required int lineIndex,
    required Widget lineWidget,
    required bool shouldFit,
    required EdgeInsetsGeometry unscaledPadding,
    Widget? fitContent,
  }) {
    final Widget slotContent =
        shouldFit
            ? (fitContent ?? lineWidget)
            : Padding(padding: unscaledPadding, child: lineWidget);

    final Widget interactiveSlot =
        widget.onLongPress == null
            ? slotContent
            : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPressStart: (details) {
                final ayahData = _quranLineKeys[lineIndex]?.currentState
                    ?.resolveAyahAtGlobalPosition(details.globalPosition);
                if (ayahData == null) return;
                _handleVerseLongPress(
                  ayahData.surahNumber,
                  ayahData.ayahNumber,
                  details,
                );
              },
              child: slotContent,
            );

    return shouldFit ? Expanded(child: interactiveSlot) : interactiveSlot;
  }

  /// Builds an individual line of Quranic text with responsive font sizing and QCF styling.
  Widget _buildQuranLine(
    Line line,
    Size deviceSize,
    BoxFit boxFit,
    int lineIndex,
    bool shouldFit, {
    bool isCentered = false,
  }) {
    final parsedAyahs = ParsedLineCache.instance.getOrParse(
      widget.pageIndex,
      lineIndex,
      line,
      widget.lineOffsets[lineIndex],
    );

    final baseStyle =
        widget.ayahStyle ??
        QuranTextStyles.qcfStyle(
          height: 1.45,
          pageNumber: widget.pageIndex,
          isTajweed: widget.isTajweed,
          isDark: widget.isDark,
        );

    double fontSize = 45.0;

    if (isCentered && deviceSize.width < 600) {
      fontSize = (deviceSize.width * 0.055).clamp(24.0, 44.0);
    }

    final TextStyle fixedStyle = baseStyle.copyWith(fontSize: fontSize);
    final lineStateKey = _quranLineKeys.putIfAbsent(
      lineIndex,
      () => GlobalKey<QuranLineState>(),
    );

    return QuranLine(
      key: lineStateKey,
      parsedAyahs: parsedAyahs,
      pageNumber: widget.pageIndex,
      wordHighlightIndex: widget.wordHighlightIndex,
      bookmarkIndex: widget.bookmarkIndex,
      onWordTap: widget.onWordTap,
      boxFit: boxFit,
      onLongPress: null,
      ayahStyle: fixedStyle,
      isTajweed: widget.isTajweed,
      isDark: widget.isDark,
      ayahNumberBuilder: widget.ayahNumberBuilder,
      ayahSymbolColor: widget.ayahSymbolColor ?? widget.surahHeaderColor,
      ayahSymbolLightColor:
          widget.ayahSymbolLightColor ?? widget.surahHeaderLightColor,
      ayahSymbolDarkColor:
          widget.ayahSymbolDarkColor ?? widget.surahHeaderDarkColor,
      ayahSymbolVerticalOffset: widget.ayahSymbolVerticalOffset,
      ayahSymbolPadding: widget.ayahSymbolPadding,
    );
  }
}
