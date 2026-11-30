import 'package:material_ui/material_ui.dart';
import 'package:quran_data_kit/quran_data_kit.dart';

import 'quran_page/ayah_span_builder.dart';
import 'quran_page/highlight_index.dart';
import 'quran_page/page_font_mixin.dart';

/// Renders a single Mushaf [QuranPage] as a vertically scrollable, distraction-free
/// list of plain Ayah texts separated by subtle dividers.
///
/// Mirrors [QuranSinglePageWidget] for page-based navigation while replacing the
/// traditional 15-line Mushaf grid with scrollable vertical verses.
class QuranListPageWidget extends StatefulWidget {
  /// The data model representing the verses on this page.
  final QuranPage page;

  /// The 1-based page number being rendered (1–604).
  final int pageIndex;

  /// Pre-computed index for active word highlights.
  final WordHighlightIndex wordHighlightIndex;

  /// Pre-computed index for active bookmark highlights.
  final BookmarkIndex bookmarkIndex;

  /// Adjustable font size for Arabic verse text. Defaults to `24.0`.
  final double fontSize;

  /// Whether to show the optional minimal header above each Ayah. Defaults to `false`.
  final bool showAyahHeader;

  /// Whether to show the optional minimal footer below each Ayah. Defaults to `false`.
  final bool showAyahFooter;

  /// Whether inline translation is displayed beneath each Ayah. Defaults to `false`.
  final bool showTranslation;

  /// Selected translation edition used when [showTranslation] is `true`.
  final Translation translation;

  /// Optional target Surah number used alongside [targetAyahNumber] to
  /// automatically scroll to a specific Ayah when opening this page.
  final int? targetSurahNumber;

  /// Optional target Ayah number to automatically scroll to when opening this page.
  /// Never overrides subsequent user scrolling.
  final int? targetAyahNumber;

  /// Surah number of the currently reciting Ayah (for subtle active highlight).
  final int? playingSurahNumber;

  /// Ayah number of the currently reciting Ayah (for subtle active highlight).
  final int? playingAyahNumber;

  /// Callback fired when the primary visible Ayah on this page updates.
  final void Function(int surahNumber, int ayahNumber)? onAyahVisible;

  /// Callback fired when an Ayah item is tapped.
  final void Function(Ayah ayah)? onAyahTap;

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

  /// Custom builder for Surah headers.
  final Widget Function(BuildContext context, int surahNumber)?
  surahHeaderBuilder;

  /// Custom builder for the Basmallah graphic or text.
  final Widget Function(BuildContext context, int surahNumber)?
  basmallahBuilder;

  /// Custom builder for the header of the page.
  final Widget Function(BuildContext context, int pageIndex)? pageHeaderBuilder;

  /// Custom builder for the footer of the page.
  final Widget Function(BuildContext context, int pageIndex)? pageFooterBuilder;

  /// Custom builder for Ayah number medallions.
  final Widget Function(BuildContext context, int surahNumber, int ayahNumber)?
  ayahNumberBuilder;

  /// Optional custom builder for each Ayah's header (when [showAyahHeader] is `true`).
  final Widget Function(BuildContext context, Ayah ayah)? ayahHeaderBuilder;

  /// Optional custom builder for each Ayah's footer (when [showAyahFooter] is `true`).
  final Widget Function(BuildContext context, Ayah ayah)? ayahFooterBuilder;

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

  /// Optional padding around the Ayah number medallion.
  final EdgeInsetsGeometry? ayahSymbolPadding;

  /// Custom text style applied to the verses.
  final TextStyle? ayahStyle;

  /// Custom color for the subtle divider separating Ayahs.
  final Color? dividerColor;

  /// Enables or disables Tajweed color-coded rendering.
  final bool isTajweed;

  /// Indicates whether dark mode styling is enabled.
  final bool isDark;

  /// Optional scroll controller for vertical scrolling within the page.
  final ScrollController? scrollController;

  /// Optional physics applied to the vertical scroll view.
  final ScrollPhysics? physics;

  /// Custom builder displayed when the page font fails to load.
  final Widget Function(int pageIndex, VoidCallback onRetry)? errorBuilder;

  /// Custom widget displayed while the page font is loading.
  final Widget? loadingBuilder;

  const QuranListPageWidget({
    super.key,
    required this.page,
    required this.pageIndex,
    this.wordHighlightIndex = WordHighlightIndex.empty,
    this.bookmarkIndex = BookmarkIndex.empty,
    this.fontSize = QuranPreferences.defaultListFontSize,
    this.showAyahHeader = false,
    this.showAyahFooter = false,
    this.showTranslation = false,
    this.translation = Translation.enSaheeh,
    this.targetSurahNumber,
    this.targetAyahNumber,
    this.playingSurahNumber,
    this.playingAyahNumber,
    this.onAyahVisible,
    this.onAyahTap,
    this.onLongPress,
    this.onWordTap,
    this.surahHeaderBuilder,
    this.basmallahBuilder,
    this.pageHeaderBuilder,
    this.pageFooterBuilder,
    this.ayahNumberBuilder,
    this.ayahHeaderBuilder,
    this.ayahFooterBuilder,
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
    this.dividerColor,
    this.isTajweed = true,
    required this.isDark,
    this.scrollController,
    this.physics,
    this.errorBuilder,
    this.loadingBuilder,
  });

  @override
  State<QuranListPageWidget> createState() => QuranListPageWidgetState();
}

class QuranListPageWidgetState extends State<QuranListPageWidget>
    with PageFontLoaderMixin<QuranListPageWidget> {
  late ScrollController _scrollController;
  bool _ownsController = false;

  final GlobalKey _scrollViewKey = GlobalKey();
  final Map<int, GlobalKey> _itemKeys = {};

  bool _autoScrollCancelled = false;
  int _scrollGeneration = 0;
  int _lastReportedAyahId = -1;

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
  void onPageFontReady() {
    if (!_autoScrollCancelled) {
      _maybeScheduleTargetScroll();
    }
  }

  @override
  void initState() {
    super.initState();
    _initController();
    checkPageFont();
    if (isPageFontReady) {
      _maybeScheduleTargetScroll();
    }
  }

  void _initController() {
    if (widget.scrollController != null) {
      _scrollController = widget.scrollController!;
      _ownsController = false;
    } else {
      _scrollController = ScrollController();
      _ownsController = true;
    }
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant QuranListPageWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.scrollController != widget.scrollController) {
      _scrollController.removeListener(_onScroll);
      if (_ownsController) {
        _scrollController.dispose();
      }
      _initController();
    }

    if (oldWidget.pageIndex != widget.pageIndex) {
      _itemKeys.clear();
      _lastReportedAyahId = -1;
      _autoScrollCancelled = false;
      _scrollGeneration++;
      checkPageFont();
      if (isPageFontReady) {
        _maybeScheduleTargetScroll();
      }
    } else if ((oldWidget.targetAyahNumber != widget.targetAyahNumber ||
            oldWidget.targetSurahNumber != widget.targetSurahNumber) &&
        widget.targetAyahNumber != null) {
      if (isPageFontReady) {
        _maybeScheduleTargetScroll();
      } else {
        _autoScrollCancelled = false;
      }
    }
  }

  @override
  void dispose() {
    _scrollGeneration++;
    _scrollController.removeListener(_onScroll);
    if (_ownsController) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  void _cancelAutoScroll() {
    if (!_autoScrollCancelled) {
      _autoScrollCancelled = true;
      _scrollGeneration++;
    }
  }

  void _maybeScheduleTargetScroll() {
    if (widget.targetAyahNumber == null) return;
    scrollToAyah(
      widget.targetSurahNumber,
      widget.targetAyahNumber!,
      animate: false,
    );
  }

  /// Scrolls smoothly to the matching Ayah on this page if present.
  ///
  /// Any user pointer or scroll gesture immediately cancels the auto-scroll so
  /// free navigation is never interrupted.
  void scrollToAyah(int? surahNumber, int ayahNumber, {bool animate = true}) {
    final int targetIdx = widget.page.ayahs.indexWhere(
      (a) =>
          a.ayahNumber == ayahNumber &&
          (surahNumber == null || a.surahNumber == surahNumber),
    );
    if (targetIdx == -1) return;

    _autoScrollCancelled = false;
    final int generation = ++_scrollGeneration;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToIndex(
        targetIdx,
        generation: generation,
        attempt: 0,
        animate: animate,
      );
    });
  }

  void _scrollToIndex(
    int targetIdx, {
    required int generation,
    required int attempt,
    required bool animate,
  }) {
    if (!mounted ||
        _autoScrollCancelled ||
        generation != _scrollGeneration ||
        !_scrollController.hasClients) {
      return;
    }

    final GlobalKey? targetKey = _itemKeys[targetIdx];
    final BuildContext? targetCtx = targetKey?.currentContext;

    if (targetCtx != null && targetCtx.mounted) {
      Scrollable.ensureVisible(
        targetCtx,
        alignment: 0.0,
        duration: animate ? const Duration(milliseconds: 250) : Duration.zero,
        curve: Curves.easeOutCubic,
      );
      _reportVisibleAyah(widget.page.ayahs[targetIdx]);
      return;
    }

    if (attempt >= 4) return;

    final double maxScroll = _scrollController.position.maxScrollExtent;
    final double ratio =
        widget.page.ayahs.length > 1
            ? targetIdx / (widget.page.ayahs.length - 1)
            : 0.0;
    _scrollController.jumpTo((maxScroll * ratio).clamp(0.0, maxScroll));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToIndex(
        targetIdx,
        generation: generation,
        attempt: attempt + 1,
        animate: animate,
      );
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients || widget.page.ayahs.isEmpty) return;

    final scrollBox =
        _scrollViewKey.currentContext?.findRenderObject() as RenderBox?;
    if (scrollBox == null || !scrollBox.hasSize) return;

    final sortedIndices = _itemKeys.keys.toList()..sort();
    for (final idx in sortedIndices) {
      if (idx < 0 || idx >= widget.page.ayahs.length) continue;
      final box =
          _itemKeys[idx]?.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;

      final top = box.localToGlobal(Offset.zero, ancestor: scrollBox).dy;
      final bottom = top + box.size.height;
      if (bottom > 24.0) {
        _reportVisibleAyah(widget.page.ayahs[idx]);
        break;
      }
    }
  }

  void _reportVisibleAyah(Ayah ayah) {
    if (ayah.id != _lastReportedAyahId) {
      _lastReportedAyahId = ayah.id;
      widget.onAyahVisible?.call(ayah.surahNumber, ayah.ayahNumber);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isPageFontReady) {
      return buildPageFontFallback();
    }

    final List<Ayah> ayahs = widget.page.ayahs;
    final effectiveDividerColor =
        widget.dividerColor ??
        (widget.isDark
            ? Colors.white.withValues(alpha: 0.10)
            : Colors.black.withValues(alpha: 0.08));

    final ScrollPhysics physics =
        widget.physics ??
        (Theme.of(context).platform == TargetPlatform.iOS
            ? const BouncingScrollPhysics()
            : const ClampingScrollPhysics());

    final int targetIdx =
        widget.targetAyahNumber == null
            ? -1
            : ayahs.indexWhere(
              (a) =>
                  a.ayahNumber == widget.targetAyahNumber &&
                  (widget.targetSurahNumber == null ||
                      a.surahNumber == widget.targetSurahNumber),
            );
    final bool addTrailingScrollSpace = targetIdx > 0;

    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.pageHeaderBuilder != null)
            widget.pageHeaderBuilder!(context, widget.pageIndex),
          Expanded(
            child: Listener(
              onPointerDown: (_) => _cancelAutoScroll(),
              child: NotificationListener<UserScrollNotification>(
                onNotification: (notification) {
                  if (notification.direction.name != 'idle') {
                    _cancelAutoScroll();
                  }
                  return false;
                },
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return ListView.builder(
                      key: _scrollViewKey,
                      controller: _scrollController,
                      physics: physics,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount:
                          ayahs.length + (addTrailingScrollSpace ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == ayahs.length) {
                          return SizedBox(height: constraints.maxHeight);
                        }
                        return _buildListItem(
                          context,
                          ayahs,
                          index,
                          effectiveDividerColor,
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          if (widget.pageFooterBuilder != null)
            widget.pageFooterBuilder!(context, widget.pageIndex),
        ],
      ),
    );
  }

  Widget _buildListItem(
    BuildContext context,
    List<Ayah> ayahs,
    int index,
    Color dividerColor,
  ) {
    final ayah = ayahs[index];
    final itemKey = _itemKeys.putIfAbsent(index, () => GlobalKey());
    final bool startsNewSurah = ayah.ayahNumber == 1;
    final bool showDividerBeforeNext =
        index < ayahs.length - 1 && ayahs[index + 1].ayahNumber != 1;
    final bool isPlaying =
        widget.playingSurahNumber == ayah.surahNumber &&
        widget.playingAyahNumber == ayah.ayahNumber;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (startsNewSurah) _buildSurahHeaderBlock(context, ayah.surahNumber),
        KeyedSubtree(
          key: itemKey,
          child: AyahListItemWidget(
            key: ValueKey('list_ayah_${ayah.surahNumber}_${ayah.ayahNumber}'),
            ayah: ayah,
            fontSize: widget.fontSize,
            showHeader: widget.showAyahHeader,
            showFooter: widget.showAyahFooter,
            showTranslation: widget.showTranslation,
            translation: widget.translation,
            isPlaying: isPlaying,
            fontReady: isPageFontReady,
            isTajweed: widget.isTajweed,
            isDark: widget.isDark,
            bookmarkIndex: widget.bookmarkIndex,
            wordHighlightIndex: widget.wordHighlightIndex,
            onTap: widget.onAyahTap,
            onLongPress: widget.onLongPress,
            onWordTap: widget.onWordTap,
            ayahStyle: widget.ayahStyle,
            ayahNumberBuilder: widget.ayahNumberBuilder,
            ayahSymbolColor: widget.ayahSymbolColor,
            ayahSymbolLightColor: widget.ayahSymbolLightColor,
            ayahSymbolDarkColor: widget.ayahSymbolDarkColor,
            ayahSymbolVerticalOffset: widget.ayahSymbolVerticalOffset,
            ayahSymbolPadding: widget.ayahSymbolPadding,
            headerBuilder: widget.ayahHeaderBuilder,
            footerBuilder: widget.ayahFooterBuilder,
          ),
        ),
        if (showDividerBeforeNext) _buildAyahDivider(dividerColor),
      ],
    );
  }

  Widget _buildAyahDivider(Color dividerColor) {
    return Divider(
      height: 1,
      thickness: 0.65,
      indent: 20,
      endIndent: 20,
      color: dividerColor,
    );
  }

  Widget _buildSurahHeaderBlock(BuildContext context, int surahNumber) {
    final double spacing = widget.surahHeaderBottomPadding ?? 10.0;
    final bool showBasmala = shouldShowBasmallahForSurah(surahNumber);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          buildSurahBannerWidget(
            context: context,
            surahNumber: surahNumber,
            isDark: widget.isDark,
            surahHeaderBuilder: widget.surahHeaderBuilder,
            surahHeaderColor: widget.surahHeaderColor,
            surahHeaderLightColor: widget.surahHeaderLightColor,
            surahHeaderDarkColor: widget.surahHeaderDarkColor,
            surahHeaderTextColor: widget.surahHeaderTextColor,
          ),
          if (spacing > 0) SizedBox(height: spacing),
          if (showBasmala)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: buildBasmallahBannerWidget(
                context: context,
                surahNumber: surahNumber,
                isDark: widget.isDark,
                basmallahBuilder: widget.basmallahBuilder,
                basmallahColor: widget.basmallahColor,
              ),
            ),
        ],
      ),
    );
  }
}
