import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:quran_data_kit/quran_data_kit.dart';

import 'quran_page/highlight_index.dart';
import 'quran_page/quran_repository.dart';

/// Renders the Holy Quran in either a standard single-page view or an automatic
/// dual-page side-by-side view on wide screens (tablets, foldables, and desktops).
///
/// Features include:
/// - Smooth page swiping with synchronized single/two-page navigation.
/// - Bidirectional font preloading for neighboring pages.
/// - Tajweed color-coded text rendering with scalable QCF glyphs.
/// - Interactive word-tap and verse-longpress callbacks.
/// - Bookmark and recitation word highlighting with fast memoized indexing.
/// - Customizable Surah headers, Basmallah, and page headers.
class QuranPageView extends StatefulWidget {
  /// Default screen width threshold in logical pixels above which dual-page layout is activated.
  static const double defaultTwoPageBreakpoint = 750.0;

  /// Controls the active page index for single-page reading (0-based, where 0 = Page 1).
  final PageController pageController;

  /// Callback fired when the user navigates to a new page (receives 1-based page number).
  final void Function(int pageNumber)? onPageChanged;

  /// Verses to be highlighted (e.g. bookmarks or reading markers). Defaults to empty list.
  final List<HighlightVerse> highlights;

  /// Specific words to be highlighted (e.g. during audio recitation). Defaults to empty list.
  final List<WordHighlight> wordHighlights;

  /// Callback invoked when a specific word is tapped.
  final void Function(
    int surahNumber,
    int verseNumber,
    int wordIndex,
    String word,
  )?
  onWordTap;

  /// Callback invoked when a verse is long-pressed.
  final void Function(
    int surahNumber,
    int verseNumber,
    LongPressStartDetails details, {
    double? ayahBottomY,
    double? ayahTopY,
  })?
  onLongPress;

  /// Optional bar displayed above the Quran page content within the reader area.
  final Widget? topBar;

  /// Optional bar displayed below the Quran page content within the reader area.
  final Widget? bottomBar;

  /// Total number of pages in the Quran edition (defaults to 604).
  final int quranPagesCount;

  /// Custom builder for Surah header graphics or text.
  final Widget Function(BuildContext context, int surahNumber)?
  surahHeaderBuilder;

  /// Custom builder for the Basmallah graphic or text.
  final Widget Function(BuildContext context, int surahNumber)?
  basmallahBuilder;

  /// Custom builder for the page header (e.g. displaying Juz name or page number).
  final Widget Function(BuildContext context, int pageIndex)? pageHeaderBuilder;

  /// Custom builder for the page footer (e.g. displaying page number or Juz name).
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

  /// Indicates whether dark mode styling is enabled.
  final bool isDarkMode;

  /// Custom text style applied to the Quranic text.
  final TextStyle? ayahStyle;

  /// Background color of the reader viewport. Defaults to [Colors.transparent].
  final Color? pageBackgroundColor;

  /// Enables or disables Tajweed color-coded rendering. Defaults to `true`.
  final bool isTajweed;

  /// Toggles automatic side-by-side dual-page layout on screens wider than [twoPageBreakpoint]. Defaults to `true`.
  final bool enableTwoPageLayout;

  /// Screen width threshold (in logical pixels) for dual-page layout. Defaults to [defaultTwoPageBreakpoint].
  final double twoPageBreakpoint;

  /// Optional custom builder displayed when a page font fails to load.
  final Widget Function(int? pageIndex, VoidCallback? onRetry)? errorBuilder;

  /// Optional custom widget displayed while a page font is downloading or loading.
  final Widget? loadingBuilder;

  /// Enables or disables Ayah List Mode. When `true`, verses on each page
  /// are displayed as a vertically scrollable plain-text list rather than
  /// traditional 15-line Mushaf layouts. Defaults to `false`.
  final bool isListMode;

  /// Adjustable Quran verse font size in List Mode. Defaults to `24.0`.
  final double listFontSize;

  /// Whether each Ayah item displays an optional minimal header in List Mode.
  /// Defaults to `false`.
  final bool showAyahHeader;

  /// Whether each Ayah item displays an optional minimal footer in List Mode.
  /// Defaults to `false`.
  final bool showAyahFooter;

  /// Whether inline translation is displayed beneath verses in List Mode.
  /// Defaults to `false`.
  final bool showTranslation;

  /// Selected translation edition used when [showTranslation] is `true`.
  /// Defaults to [Translation.enSaheeh].
  final Translation translation;

  /// Optional target [Ayah] to navigate to and display as the first verse on
  /// its page when [isListMode] is enabled.
  final Ayah? targetAyah;

  /// Optional target Surah number used alongside [targetAyahNumber] to
  /// automatically scroll to a specific Ayah in List Mode.
  final int? targetSurahNumber;

  /// Optional target Ayah number to automatically scroll to in List Mode.
  final int? targetAyahNumber;

  /// Surah number of the currently playing Ayah for subtle active highlight.
  final int? playingSurahNumber;

  /// Ayah number of the currently playing Ayah for subtle active highlight.
  final int? playingAyahNumber;

  /// Custom color for the subtle divider separating Ayahs in List Mode.
  final Color? listDividerColor;

  /// Callback fired when the primary visible Ayah updates while scrolling in List Mode.
  final void Function(int surahNumber, int ayahNumber)? onAyahVisible;

  /// Callback fired when an Ayah item is tapped in List Mode.
  final void Function(Ayah ayah)? onAyahTap;

  /// Optional custom builder for each Ayah's header in List Mode.
  final Widget Function(BuildContext context, Ayah ayah)? ayahHeaderBuilder;

  /// Optional custom builder for each Ayah's footer in List Mode.
  final Widget Function(BuildContext context, Ayah ayah)? ayahFooterBuilder;

  const QuranPageView({
    super.key,
    required this.pageController,
    this.onPageChanged,
    this.highlights = const [],
    this.wordHighlights = const [],
    this.onWordTap,
    this.onLongPress,
    this.quranPagesCount = 604,
    this.topBar,
    this.bottomBar,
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
    this.pageBackgroundColor,
    this.isTajweed = true,
    required this.isDarkMode,
    this.enableTwoPageLayout = false,
    this.twoPageBreakpoint = defaultTwoPageBreakpoint,
    this.errorBuilder,
    this.loadingBuilder,
    this.isListMode = false,
    this.listFontSize = QuranPreferences.defaultListFontSize,
    this.showAyahHeader = false,
    this.showAyahFooter = false,
    this.showTranslation = false,
    this.translation = Translation.enSaheeh,
    this.targetAyah,
    this.targetSurahNumber,
    this.targetAyahNumber,
    this.playingSurahNumber,
    this.playingAyahNumber,
    this.listDividerColor,
    this.onAyahVisible,
    this.onAyahTap,
    this.ayahHeaderBuilder,
    this.ayahFooterBuilder,
  });

  @override
  State<QuranPageView> createState() => QuranPageViewState();
}

class QuranPageViewState extends State<QuranPageView> {
  bool _dataReady = false;

  final MemoizedWordHighlightIndex _wordHighlightIndexer =
      MemoizedWordHighlightIndex();
  final MemoizedBookmarkIndex _bookmarkIndexer = MemoizedBookmarkIndex();

  late WordHighlightIndex _wordHighlightIndex;
  late BookmarkIndex _bookmarkIndex;

  late PageController _twoPageController;
  final Map<String, GlobalKey<QuranListPageWidgetState>> _listPageKeys = {};
  bool _isSyncing = false;
  bool? _isTwoPageActive;
  bool _isScrolling = false;
  bool _didPrecacheBanner = false;
  Timer? _preloadTimer;
  int _lastPreloadPageIndex = 0;
  int _lastPreloadRadius = 3;
  int? _imperativeTargetSurah;
  int? _imperativeTargetAyah;

  ({int surah, int ayah})? _resolveTargetAyah({
    Ayah? targetAyah,
    int? targetSurahNumber,
    int? targetAyahNumber,
  }) {
    if (targetAyah != null) {
      return (surah: targetAyah.surahNumber, ayah: targetAyah.ayahNumber);
    }
    if (targetAyahNumber != null && targetSurahNumber != null) {
      return (surah: targetSurahNumber, ayah: targetAyahNumber);
    }
    return null;
  }

  @override
  void initState() {
    super.initState();

    _dataReady = QuranRepository.instance.isReady;

    final target =
        widget.isListMode
            ? _resolveTargetAyah(
              targetAyah: widget.targetAyah,
              targetSurahNumber: widget.targetSurahNumber,
              targetAyahNumber: widget.targetAyahNumber,
            )
            : null;
    final int initialPage =
        target != null
            ? (getPageNumber(target.surah, target.ayah) - 1).clamp(
              0,
              widget.quranPagesCount - 1,
            )
            : widget.pageController.initialPage;
    _lastPreloadPageIndex = initialPage;
    _twoPageController = PageController(initialPage: initialPage ~/ 2);

    widget.pageController.addListener(_syncExternalToInternal);
    _twoPageController.addListener(_syncInternalToExternal);

    _wordHighlightIndex = _wordHighlightIndexer.refresh(widget.wordHighlights);
    _bookmarkIndex = _bookmarkIndexer.refresh(widget.highlights);

    if (_dataReady) {
      _preloadFonts(initialPage);
      if (target != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _navigateToTarget(target.surah, target.ayah);
        });
      }
    } else {
      QuranRepository.instance.ensureLoaded(widget.quranPagesCount).then((_) {
        if (!mounted) return;
        setState(() => _dataReady = true);
        _preloadFonts(initialPage);
        if (target != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _navigateToTarget(target.surah, target.ayah);
          });
        }
      });
    }
  }

  void _navigateToTarget(int surahNumber, int ayahNumber) {
    final int targetPage = getPageNumber(
      surahNumber,
      ayahNumber,
    ).clamp(1, widget.quranPagesCount);
    _jumpControllersToPage(targetPage - 1);
    _scrollMountedListPagesToAyah(targetPage, surahNumber, ayahNumber);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didPrecacheBanner) {
      _didPrecacheBanner = true;
      SurahHeaderWidget.precache(context).catchError((_) {});
    }
  }

  /// Navigates to the Mushaf page containing [surahNumber]:[ayahNumber] and,
  /// when [isListMode] is enabled, smoothly scrolls directly to that Ayah.
  void jumpToAyah(int surahNumber, int ayahNumber) {
    final int targetPage = getPageNumber(
      surahNumber,
      ayahNumber,
    ).clamp(1, widget.quranPagesCount);

    setState(() {
      _imperativeTargetSurah = surahNumber;
      _imperativeTargetAyah = ayahNumber;
    });

    _jumpControllersToPage(targetPage - 1);
    _scrollMountedListPagesToAyah(targetPage, surahNumber, ayahNumber);
  }

  void _jumpControllersToPage(int targetIndex) {
    _isSyncing = true;
    if (widget.pageController.hasClients &&
        (widget.pageController.page?.round() ?? -1) != targetIndex) {
      widget.pageController.jumpToPage(targetIndex);
    }
    if (_twoPageController.hasClients &&
        (_twoPageController.page?.round() ?? -1) != targetIndex ~/ 2) {
      _twoPageController.jumpToPage(targetIndex ~/ 2);
    }
    _isSyncing = false;
  }

  void _scrollMountedListPagesToAyah(
    int targetPage,
    int surahNumber,
    int ayahNumber,
  ) {
    if (!widget.isListMode) return;

    final List<GlobalKey<QuranListPageWidgetState>?> pageKeys = [
      _listPageKeys['single_mode_$targetPage'],
      _listPageKeys['two_mode_$targetPage'],
    ];
    if (!pageKeys.any((k) => k?.currentState != null)) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final key in pageKeys) {
        key?.currentState?.scrollToAyah(surahNumber, ayahNumber);
      }
    });
  }

  @override
  void didUpdateWidget(covariant QuranPageView oldWidget) {
    super.didUpdateWidget(oldWidget);

    _wordHighlightIndex = _wordHighlightIndexer.refresh(widget.wordHighlights);
    _bookmarkIndex = _bookmarkIndexer.refresh(widget.highlights);

    if (oldWidget.pageController != widget.pageController) {
      oldWidget.pageController.removeListener(_syncExternalToInternal);
      widget.pageController.addListener(_syncExternalToInternal);
    }

    final oldTarget = _resolveTargetAyah(
      targetAyah: oldWidget.targetAyah,
      targetSurahNumber: oldWidget.targetSurahNumber,
      targetAyahNumber: oldWidget.targetAyahNumber,
    );
    final newTarget = _resolveTargetAyah(
      targetAyah: widget.targetAyah,
      targetSurahNumber: widget.targetSurahNumber,
      targetAyahNumber: widget.targetAyahNumber,
    );
    final bool targetChanged = oldTarget != newTarget;
    final bool listModeActivatedWithTarget =
        !oldWidget.isListMode && widget.isListMode && newTarget != null;

    if (targetChanged) {
      _imperativeTargetSurah = null;
      _imperativeTargetAyah = null;
    }

    if (widget.isListMode &&
        newTarget != null &&
        (targetChanged || listModeActivatedWithTarget)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _navigateToTarget(newTarget.surah, newTarget.ayah);
      });
    }

    if (oldWidget.enableTwoPageLayout != widget.enableTwoPageLayout) {
      final int currentPage =
          widget.pageController.hasClients
              ? widget.pageController.page?.round() ??
                  widget.pageController.initialPage
              : widget.pageController.initialPage;

      if (widget.enableTwoPageLayout && _twoPageController.hasClients) {
        final int targetPair = currentPage ~/ 2;
        if (_twoPageController.page?.round() != targetPair) {
          _twoPageController.jumpToPage(targetPair);
        }
      }
      setState(() {});
    }
  }

  @override
  void dispose() {
    _preloadTimer?.cancel();
    widget.pageController.removeListener(_syncExternalToInternal);
    _twoPageController.removeListener(_syncInternalToExternal);
    _twoPageController.dispose();
    _listPageKeys.clear();
    super.dispose();
  }

  void _syncLayoutMode(bool useTwoPageMode) {
    if (_isTwoPageActive == useTwoPageMode) return;
    final bool? previousMode = _isTwoPageActive;
    _isTwoPageActive = useTwoPageMode;
    if (previousMode == null) return;

    final int activeSinglePage =
        widget.pageController.hasClients
            ? (widget.pageController.page?.round() ??
                widget.pageController.initialPage)
            : widget.pageController.initialPage;
    final int targetPair = activeSinglePage ~/ 2;

    if (useTwoPageMode &&
        !_twoPageController.hasClients &&
        _twoPageController.initialPage != targetPair) {
      _twoPageController.removeListener(_syncInternalToExternal);
      _twoPageController.dispose();
      _twoPageController = PageController(initialPage: targetPair);
      _twoPageController.addListener(_syncInternalToExternal);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _isSyncing = true;
      if (widget.pageController.hasClients &&
          (widget.pageController.page?.round() ?? -1) != activeSinglePage) {
        widget.pageController.jumpToPage(activeSinglePage);
      }
      if (useTwoPageMode &&
          _twoPageController.hasClients &&
          (_twoPageController.page?.round() ?? -1) != targetPair) {
        _twoPageController.jumpToPage(targetPair);
      }
      _isSyncing = false;
    });
  }

  /// Synchronizes the single-page controller's position into the dual-page controller.
  void _syncExternalToInternal() {
    if (_isSyncing ||
        _isTwoPageActive != true ||
        !widget.pageController.hasClients ||
        !_twoPageController.hasClients) {
      return;
    }
    _isSyncing = true;
    final int singlePage =
        widget.pageController.page?.round() ??
        widget.pageController.initialPage;
    final int targetPair = singlePage ~/ 2;
    if (_twoPageController.page?.round() != targetPair) {
      _twoPageController.jumpToPage(targetPair);
    }
    _isSyncing = false;
  }

  /// Synchronizes the dual-page controller's position back into the single-page controller.
  void _syncInternalToExternal() {
    if (_isSyncing ||
        _isTwoPageActive != true ||
        !widget.pageController.hasClients ||
        !_twoPageController.hasClients) {
      return;
    }
    _isSyncing = true;
    final int pairPage =
        _twoPageController.page?.round() ?? _twoPageController.initialPage;
    final int currentSingle =
        widget.pageController.page?.round() ??
        widget.pageController.initialPage;
    if (currentSingle ~/ 2 != pairPage) {
      final int targetSingle = pairPage * 2;
      widget.pageController.jumpToPage(targetSingle);
    }
    _isSyncing = false;
  }

  void _handlePageChanged(int pageNum, {bool isTwoPage = false}) {
    if (!_isSyncing &&
        _imperativeTargetSurah != null &&
        _imperativeTargetAyah != null) {
      final int targetPage = getPageNumber(
        _imperativeTargetSurah!,
        _imperativeTargetAyah!,
      );
      final bool isTargetVisible =
          targetPage == pageNum || (isTwoPage && targetPage == pageNum + 1);
      if (!isTargetVisible) {
        _imperativeTargetSurah = null;
        _imperativeTargetAyah = null;
      }
    }
    widget.onPageChanged?.call(pageNum);
  }

  /// Defers neighbor font prefetching until scroll settles so active swipe
  /// animations are never interrupted by background font loading.
  void _schedulePreload(int pageIndex, {int radius = 3, int delayMs = 140}) {
    _lastPreloadPageIndex = pageIndex;
    _lastPreloadRadius = radius;
    _preloadTimer?.cancel();
    _preloadTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!mounted || _isScrolling) return;
      _preloadFonts(pageIndex, radius: radius);
    });
  }

  /// Initiates font prefetching for neighboring pages.
  void _preloadFonts(int pageIndex, {int radius = 3}) {
    QdkFontLoader.preloadPages(
      pageIndex + 1,
      radius: radius,
    ).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_dataReady) {
      return Center(child: CircularProgressIndicator());
    }

    final ScrollPhysics physics =
        Theme.of(context).platform == TargetPlatform.iOS
            ? const BouncingScrollPhysics()
            : const ClampingScrollPhysics();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWideScreen =
              constraints.maxWidth >= widget.twoPageBreakpoint;
          final bool useTwoPageMode =
              widget.enableTwoPageLayout && isWideScreen;
          _syncLayoutMode(useTwoPageMode);

          final Widget activeReader = NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.metrics.axis == Axis.horizontal) {
                if (notification is ScrollStartNotification) {
                  _isScrolling = true;
                  _preloadTimer?.cancel();
                } else if (notification is ScrollEndNotification) {
                  _isScrolling = false;
                  _schedulePreload(
                    _lastPreloadPageIndex,
                    radius: _lastPreloadRadius,
                    delayMs: 32,
                  );
                }
              }
              return false;
            },
            child:
                useTwoPageMode
                    ? _buildTwoPageLayout(
                      key: const ValueKey('two_page_view'),
                      physics: physics,
                    )
                    : _buildSinglePageLayout(
                      key: const ValueKey('single_page_view'),
                      physics: physics,
                    ),
          );

          return Container(
            color: widget.pageBackgroundColor ?? Colors.transparent,
            child:
                useTwoPageMode
                    ? Stack(
                      children: [
                        // Keep widget.pageController attached to a zero-cost
                        // 1x1 offstage viewport in two-page mode so external
                        // controller.page queries and jumpToPage calls still work
                        // without mounting offscreen Mushaf pages.
                        Offstage(
                          offstage: true,
                          child: SizedBox(
                            width: 1,
                            height: 1,
                            child: PageView.builder(
                              key: const ValueKey('page_controller_anchor'),
                              controller: widget.pageController,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: QuranRepository.instance.pages.length,
                              itemBuilder: (_, _) => const SizedBox.shrink(),
                            ),
                          ),
                        ),
                        activeReader,
                      ],
                    )
                    : activeReader,
          );
        },
      ),
    );
  }

  /// Builds the standard single-page [PageView].
  Widget _wrapWithBars(Widget body) {
    return Column(
      children: [
        if (widget.topBar != null) widget.topBar!,
        Expanded(child: body),
        if (widget.bottomBar != null) widget.bottomBar!,
      ],
    );
  }

  Widget _buildSinglePageLayout({
    required Key key,
    required ScrollPhysics physics,
  }) {
    final List<QuranPage> pages = QuranRepository.instance.pages;
    final wordOffsets = QuranRepository.instance.wordOffsets;

    return PageView.builder(
      key: key,
      controller: widget.pageController,
      physics: physics,
      itemCount: pages.length,
      allowImplicitScrolling: true,
      onPageChanged: (index) {
        final int pageNum = index + 1;
        _handlePageChanged(pageNum);
        _schedulePreload(index, radius: 3);
      },
      itemBuilder:
          (context, index) => _wrapWithBars(
            _buildPageItem(
              index: index,
              pages: pages,
              wordOffsets: wordOffsets,
              isTwoPageMode: false,
            ),
          ),
    );
  }

  /// Builds the dual-page side-by-side [PageView] for tablets and desktops.
  Widget _buildTwoPageLayout({
    required Key key,
    required ScrollPhysics physics,
  }) {
    final List<QuranPage> pages = QuranRepository.instance.pages;
    final wordOffsets = QuranRepository.instance.wordOffsets;
    final int pairCount = (pages.length / 2).ceil();

    return PageView.builder(
      key: key,
      controller: _twoPageController,
      physics: physics,
      itemCount: pairCount,
      onPageChanged: (index) {
        final int rightPageNum = (index * 2) + 1;
        _handlePageChanged(rightPageNum, isTwoPage: true);
        _schedulePreload(index * 2, radius: 4);
      },
      itemBuilder: (context, index) {
        final int rightPageIndex = index * 2;
        final int leftPageIndex = index * 2 + 1;

        return _wrapWithBars(
          Row(
            textDirection: TextDirection.rtl,
            children: [
              _buildSpreadPagePane(rightPageIndex, pages, wordOffsets),
              const _TwoPageSpineDivider(),
              _buildSpreadPagePane(leftPageIndex, pages, wordOffsets),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSpreadPagePane(
    int pageIndex,
    List<QuranPage> pages,
    Map<int, Map<int, Map<String, int>>> wordOffsets,
  ) {
    return Expanded(
      child:
          pageIndex < pages.length
              ? _buildPageItem(
                index: pageIndex,
                pages: pages,
                wordOffsets: wordOffsets,
                isTwoPageMode: true,
              )
              : const SizedBox.shrink(),
    );
  }

  /// Instantiates either a [QuranListPageWidget] (when [QuranPageView.isListMode]
  /// is enabled) or a traditional [QuranSinglePageWidget] configured with
  /// pre-computed highlight indexes and responsive constraint options.
  Widget _buildPageItem({
    required int index,
    required List<QuranPage> pages,
    required Map<int, Map<int, Map<String, int>>> wordOffsets,
    required bool isTwoPageMode,
  }) {
    final int pageNum = index + 1;
    final String keyPrefix = isTwoPageMode ? 'two_mode' : 'single_mode';
    final Color? symbolColor =
        widget.ayahSymbolColor ?? widget.surahHeaderColor;
    final Color? symbolLightColor =
        widget.ayahSymbolLightColor ?? widget.surahHeaderLightColor;
    final Color? symbolDarkColor =
        widget.ayahSymbolDarkColor ?? widget.surahHeaderDarkColor;

    if (widget.isListMode) {
      return _buildListPageItem(
        page: pages[index],
        pageNum: pageNum,
        keyPrefix: keyPrefix,
        symbolColor: symbolColor,
        symbolLightColor: symbolLightColor,
        symbolDarkColor: symbolDarkColor,
      );
    }

    return _buildMushafPageItem(
      index: index,
      page: pages[index],
      pageNum: pageNum,
      keyPrefix: keyPrefix,
      wordOffsets: wordOffsets,
      isTwoPageMode: isTwoPageMode,
      symbolColor: symbolColor,
      symbolLightColor: symbolLightColor,
      symbolDarkColor: symbolDarkColor,
    );
  }

  Widget _buildListPageItem({
    required QuranPage page,
    required int pageNum,
    required String keyPrefix,
    required Color? symbolColor,
    required Color? symbolLightColor,
    required Color? symbolDarkColor,
  }) {
    final listKey = _listPageKeys.putIfAbsent(
      '${keyPrefix}_$pageNum',
      () => GlobalKey<QuranListPageWidgetState>(),
    );
    final effectiveTarget = _resolveTargetAyah(
      targetAyah: widget.targetAyah,
      targetSurahNumber: widget.targetSurahNumber,
      targetAyahNumber: widget.targetAyahNumber,
    );

    return QuranListPageWidget(
      key: listKey,
      page: page,
      pageIndex: pageNum,
      wordHighlightIndex: _wordHighlightIndex,
      bookmarkIndex: _bookmarkIndex,
      fontSize: widget.listFontSize,
      showAyahHeader: widget.showAyahHeader,
      showAyahFooter: widget.showAyahFooter,
      showTranslation: widget.showTranslation,
      translation: widget.translation,
      targetSurahNumber:
          _imperativeTargetSurah ??
          effectiveTarget?.surah ??
          widget.targetSurahNumber,
      targetAyahNumber:
          _imperativeTargetAyah ??
          effectiveTarget?.ayah ??
          widget.targetAyahNumber,
      playingSurahNumber: widget.playingSurahNumber,
      playingAyahNumber: widget.playingAyahNumber,
      onAyahVisible: widget.onAyahVisible,
      onAyahTap: widget.onAyahTap,
      onWordTap: widget.onWordTap,
      onLongPress: widget.onLongPress,
      surahHeaderBuilder: widget.surahHeaderBuilder,
      basmallahBuilder: widget.basmallahBuilder,
      pageHeaderBuilder: widget.pageHeaderBuilder,
      pageFooterBuilder: widget.pageFooterBuilder,
      ayahNumberBuilder: widget.ayahNumberBuilder,
      ayahHeaderBuilder: widget.ayahHeaderBuilder,
      ayahFooterBuilder: widget.ayahFooterBuilder,
      surahHeaderColor: widget.surahHeaderColor,
      surahHeaderLightColor: widget.surahHeaderLightColor,
      surahHeaderDarkColor: widget.surahHeaderDarkColor,
      surahHeaderTextColor: widget.surahHeaderTextColor,
      surahHeaderBottomPadding: widget.surahHeaderBottomPadding,
      basmallahColor: widget.basmallahColor,
      ayahSymbolColor: symbolColor,
      ayahSymbolLightColor: symbolLightColor,
      ayahSymbolDarkColor: symbolDarkColor,
      ayahSymbolVerticalOffset: widget.ayahSymbolVerticalOffset,
      ayahSymbolPadding: widget.ayahSymbolPadding,
      ayahStyle: widget.ayahStyle,
      dividerColor: widget.listDividerColor,
      isTajweed: widget.isTajweed,
      isDark: widget.isDarkMode,
      errorBuilder: widget.errorBuilder,
      loadingBuilder: widget.loadingBuilder,
    );
  }

  Widget _buildMushafPageItem({
    required int index,
    required QuranPage page,
    required int pageNum,
    required String keyPrefix,
    required Map<int, Map<int, Map<String, int>>> wordOffsets,
    required bool isTwoPageMode,
    required Color? symbolColor,
    required Color? symbolLightColor,
    required Color? symbolDarkColor,
  }) {
    return QuranSinglePageWidget(
      key: ValueKey('page_${keyPrefix}_$pageNum'),
      page: page,
      pageIndex: pageNum,
      wordHighlightIndex: _wordHighlightIndex,
      bookmarkIndex: _bookmarkIndex,
      onWordTap: widget.onWordTap,
      onLongPress: widget.onLongPress,
      pageController: widget.pageController,
      surahHeaderBuilder: widget.surahHeaderBuilder,
      surahHeaderColor: widget.surahHeaderColor,
      surahHeaderLightColor: widget.surahHeaderLightColor,
      surahHeaderDarkColor: widget.surahHeaderDarkColor,
      surahHeaderTextColor: widget.surahHeaderTextColor,
      surahHeaderBottomPadding: widget.surahHeaderBottomPadding,
      basmallahBuilder: widget.basmallahBuilder,
      basmallahColor: widget.basmallahColor,
      pageHeaderBuilder: widget.pageHeaderBuilder,
      pageFooterBuilder: widget.pageFooterBuilder,
      ayahNumberBuilder: widget.ayahNumberBuilder,
      ayahSymbolColor: symbolColor,
      ayahSymbolLightColor: symbolLightColor,
      ayahSymbolDarkColor: symbolDarkColor,
      ayahSymbolVerticalOffset: widget.ayahSymbolVerticalOffset,
      ayahSymbolPadding: widget.ayahSymbolPadding,
      ayahStyle: widget.ayahStyle,
      isTajweed: widget.isTajweed,
      isDark: widget.isDarkMode,
      lineOffsets: wordOffsets[index] ?? const {},
      forceFitConstraints: isTwoPageMode,
      errorBuilder: widget.errorBuilder,
      loadingBuilder: widget.loadingBuilder,
    );
  }
}

/// A subtle vertical gradient divider simulating a physical book spine between
/// the right and left pages in dual-page layout.
class _TwoPageSpineDivider extends StatelessWidget {
  const _TwoPageSpineDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.black.withValues(alpha: 0.05),
            Colors.black.withValues(alpha: 0.15),
            Colors.black.withValues(alpha: 0.05),
          ],
        ),
      ),
    );
  }
}
