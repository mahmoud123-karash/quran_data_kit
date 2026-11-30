import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_data_kit/quran_data_kit.dart';

class MushafReaderTab extends StatefulWidget {
  final PageController pageController;
  final bool isDark;

  const MushafReaderTab({
    super.key,
    required this.pageController,
    required this.isDark,
  });

  @override
  State<MushafReaderTab> createState() => MushafReaderTabState();
}

class MushafReaderTabState extends State<MushafReaderTab> {
  final GlobalKey<QuranPageViewState> _pageViewKey =
      GlobalKey<QuranPageViewState>();

  int _currentPage = 1;
  bool _isTajweed = true;
  bool _isListMode = false;
  double _listFontSize = QuranPreferences.defaultListFontSize;
  bool _showAyahHeader = false;
  bool _showAyahFooter = false;
  bool _showTranslation = false;
  Translation _selectedTranslation = Translation.enSaheeh;

  final Set<String> _bookmarkedAyahs = {};
  int? _playingSurah;
  int? _playingAyah;

  @override
  void initState() {
    super.initState();
    _loadSavedPreferences();
  }

  Future<void> _loadSavedPreferences() async {
    await QuranPreferences.instance.init();
    if (!mounted) return;

    final savedTranslationName = QuranPreferences.instance.getString(
      QuranPreferences.keyTranslation,
    );
    final Translation savedTranslation = Translation.values.firstWhere(
      (t) => t.name == savedTranslationName,
      orElse: () => Translation.enSaheeh,
    );

    setState(() {
      _isListMode = QuranPreferences.instance.isListMode;
      _isTajweed = QuranPreferences.instance.isTajweed;
      _listFontSize = QuranPreferences.instance.listFontSize;
      _showAyahHeader = QuranPreferences.instance.showAyahHeader;
      _showAyahFooter = QuranPreferences.instance.showAyahFooter;
      _showTranslation = QuranPreferences.instance.showTranslation;
      _selectedTranslation = savedTranslation;

      _bookmarkedAyahs.addAll(QuranPreferences.instance.getBookmarks());

      final savedPage = QuranPreferences.instance.lastPage;
      if (savedPage >= 1 && savedPage <= totalPagesCount) {
        _currentPage = savedPage;
        if (widget.pageController.hasClients) {
          widget.pageController.jumpToPage(_currentPage - 1);
        }
      }
    });
  }

  /// Navigates to the Mushaf page containing [surah]:[ayah] and, when in List
  /// Mode, scrolls automatically to that Ayah.
  void navigateToAyah(int surah, int ayah, {int? pageNumber}) {
    final int targetPage = (pageNumber ?? getPageNumber(surah, ayah)).clamp(
      1,
      totalPagesCount,
    );

    setState(() => _currentPage = targetPage);
    QuranPreferences.instance.setLastPage(targetPage);

    if (_pageViewKey.currentState != null) {
      _pageViewKey.currentState!.jumpToAyah(surah, ayah);
    } else if (widget.pageController.hasClients) {
      widget.pageController.jumpToPage(targetPage - 1);
    }
  }

  void _showMessage(
    String text, {
    Duration duration = const Duration(seconds: 2),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(text),
        duration: duration,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _toggleBookmark(int surah, int ayah) {
    final key = '$surah:$ayah';
    setState(() {
      if (_bookmarkedAyahs.contains(key)) {
        _bookmarkedAyahs.remove(key);
        _showMessage('Removed bookmark for Ayah $surah:$ayah');
      } else {
        _bookmarkedAyahs.add(key);
        _showMessage('Bookmarked Ayah $surah:$ayah');
      }
    });
    QuranPreferences.instance.setBookmarks(_bookmarkedAyahs.toList());
  }

  void _playAyahAudio(int surah, int ayah) {
    setState(() {
      if (_playingSurah == surah && _playingAyah == ayah) {
        _playingSurah = null;
        _playingAyah = null;
        _showMessage('Paused recitation for Ayah $surah:$ayah');
      } else {
        _playingSurah = surah;
        _playingAyah = ayah;
        final audioUrl = getAudioURLByVerseNumber(getAyah(surah, ayah).id);
        _showMessage(
          'Playing recitation: ${getSurahTransliteratedName(surah)} $surah:$ayah\n$audioUrl',
          duration: const Duration(seconds: 3),
        );
      }
    });
  }

  void _onListModeChanged(bool enabled) {
    if (enabled == _isListMode) return;
    setState(() => _isListMode = enabled);
    QuranPreferences.instance.setListMode(enabled);
    _showMessage(
      enabled ? 'Ayah List Mode enabled' : 'Mushaf Page Mode enabled',
    );
  }

  void _onTajweedChanged(bool enabled) {
    setState(() => _isTajweed = enabled);
    QuranPreferences.instance.setTajweed(enabled);
  }

  Future<void> _showJumpToPageDialog() async {
    final controller = TextEditingController(text: '$_currentPage');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Jump to Page'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Page Number (1–604)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final page = int.tryParse(controller.text.trim());
                if (page != null && page >= 1 && page <= 604) {
                  Navigator.pop(ctx, page);
                }
              },
              child: const Text('Go'),
            ),
          ],
        );
      },
    );

    if (result != null && mounted) {
      setState(() => _currentPage = result);
      QuranPreferences.instance.setLastPage(result);
      if (widget.pageController.hasClients) {
        widget.pageController.jumpToPage(result - 1);
      }
    }
  }

  void _showReaderBottomSheet(WidgetBuilder builder) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: widget.isDark ? const Color(0xFF1E1D1A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: builder,
    );
  }

  void _resetListSettings() {
    setState(() {
      _listFontSize = QuranPreferences.defaultListFontSize;
      _showAyahHeader = false;
      _showAyahFooter = false;
      _showTranslation = false;
    });
    QuranPreferences.instance.setListFontSize(
      QuranPreferences.defaultListFontSize,
    );
    QuranPreferences.instance.setShowAyahHeader(false);
    QuranPreferences.instance.setShowAyahFooter(false);
    QuranPreferences.instance.setShowTranslation(false);
  }

  void _showListSettingsModal() {
    _showReaderBottomSheet(
      (_) => _ListSettingsSheet(
        isDark: widget.isDark,
        initialFontSize: _listFontSize,
        initialShowHeader: _showAyahHeader,
        initialShowFooter: _showAyahFooter,
        initialShowTranslation: _showTranslation,
        initialIsTajweed: _isTajweed,
        initialTranslation: _selectedTranslation,
        onReset: _resetListSettings,
        onFontSizeChanged: (val) => setState(() => _listFontSize = val),
        onFontSizeChangeEnd: QuranPreferences.instance.setListFontSize,
        onShowHeaderChanged: (val) {
          setState(() => _showAyahHeader = val);
          QuranPreferences.instance.setShowAyahHeader(val);
        },
        onShowFooterChanged: (val) {
          setState(() => _showAyahFooter = val);
          QuranPreferences.instance.setShowAyahFooter(val);
        },
        onShowTranslationChanged: (val) {
          setState(() => _showTranslation = val);
          QuranPreferences.instance.setShowTranslation(val);
        },
        onTajweedChanged: _onTajweedChanged,
        onTranslationChanged: (val) {
          setState(() => _selectedTranslation = val);
          QuranPreferences.instance.setString(
            QuranPreferences.keyTranslation,
            val.name,
          );
        },
      ),
    );
  }

  void _showAyahDetailsModal(int surah, int verse) {
    final ayah = getAyah(surah, verse);
    final key = '$surah:$verse';
    String translationText;
    try {
      translationText = getVerseTranslation(
        surah,
        verse,
        translation: _selectedTranslation,
      );
    } catch (_) {
      translationText = 'Translation unavailable.';
    }

    _showReaderBottomSheet(
      (ctx) => _AyahDetailsSheet(
        ayah: ayah,
        translationText: translationText,
        isDark: widget.isDark,
        initialBookmarked: _bookmarkedAyahs.contains(key),
        initialPlaying: _playingSurah == surah && _playingAyah == verse,
        onToggleBookmark: () => _toggleBookmark(surah, verse),
        onTogglePlay: () => _playAyahAudio(surah, verse),
        onCopy: () {
          Clipboard.setData(
            ClipboardData(
              text:
                  '${ayah.ayah.replaceAll('\n', ' ').trim()}\n[${ayah.surahNameAr}: $verse]',
            ),
          );
          Navigator.pop(ctx);
          _showMessage('Copied Ayah $surah:$verse');
        },
      ),
    );
  }

  List<HighlightVerse> _buildBookmarkHighlights() {
    return _bookmarkedAyahs.map((key) {
      final parts = key.split(':');
      final sNum = int.parse(parts[0]);
      final aNum = int.parse(parts[1]);
      return HighlightVerse(
        surah: sNum,
        verseNumber: aNum,
        page: getPageNumber(sNum, aNum),
        color: const Color(0xFFC59A3F),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final hizbLabel = getCurrentHizbTextForPage(_currentPage, isArabic: false);

    return Column(
      children: [
        _ReaderHeaderBar(
          currentPage: _currentPage,
          hizbLabel: hizbLabel,
          isTajweed: _isTajweed,
          isListMode: _isListMode,
          onTajweedChanged: _onTajweedChanged,
          onListModeChanged: _onListModeChanged,
          onJumpToPagePressed: _showJumpToPageDialog,
          onOpenListSettings: _showListSettingsModal,
        ),
        Expanded(
          child: QuranPageView(
            key: _pageViewKey,
            pageController: widget.pageController,
            isTajweed: _isTajweed,
            isDarkMode: widget.isDark,
            isListMode: _isListMode,
            listFontSize: _listFontSize,
            showAyahHeader: _showAyahHeader,
            showAyahFooter: _showAyahFooter,
            showTranslation: _showTranslation,
            translation: _selectedTranslation,
            playingSurahNumber: _playingSurah,
            playingAyahNumber: _playingAyah,
            highlights: _buildBookmarkHighlights(),
            onPageChanged: (newPage) {
              if (!mounted) return;
              setState(() => _currentPage = newPage);
              QuranPreferences.instance.setLastPage(newPage);
            },
            onLongPress: (surah, verse, details, {ayahBottomY, ayahTopY}) {
              _showAyahDetailsModal(surah, verse);
            },
            onWordTap: (surah, verse, wordIdx, word) {
              _showMessage(
                'Word #$wordIdx: $word (Ayah $surah:$verse)',
                duration: const Duration(milliseconds: 1200),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Status and controls bar positioned atop the Quran reader.
class _ReaderHeaderBar extends StatelessWidget {
  final int currentPage;
  final String hizbLabel;
  final bool isTajweed;
  final bool isListMode;
  final ValueChanged<bool> onTajweedChanged;
  final ValueChanged<bool> onListModeChanged;
  final VoidCallback onJumpToPagePressed;
  final VoidCallback onOpenListSettings;

  const _ReaderHeaderBar({
    required this.currentPage,
    required this.hizbLabel,
    required this.isTajweed,
    required this.isListMode,
    required this.onTajweedChanged,
    required this.onListModeChanged,
    required this.onJumpToPagePressed,
    required this.onOpenListSettings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: theme.colorScheme.surfaceContainerHighest,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: InkWell(
                onTap: onJumpToPagePressed,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Page $currentPage / 604 ($hizbLabel)',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_drop_down_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isListMode)
                IconButton(
                  icon: const Icon(Icons.tune_rounded, size: 20),
                  tooltip: 'List Mode Settings',
                  visualDensity: VisualDensity.compact,
                  onPressed: onOpenListSettings,
                ),
              Tooltip(
                message:
                    isListMode
                        ? 'Switch to Mushaf Page View'
                        : 'Switch to Ayah List View',
                child: InkWell(
                  onTap: () => onListModeChanged(!isListMode),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isListMode
                              ? Icons.view_agenda_rounded
                              : Icons.menu_book_rounded,
                          size: 18,
                          color:
                              isListMode
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'List',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                isListMode
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                            color:
                                isListMode
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Switch(
                          value: isListMode,
                          onChanged: onListModeChanged,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!isListMode) ...[
                const SizedBox(width: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Tajweed:', style: TextStyle(fontSize: 12.5)),
                    const SizedBox(width: 2),
                    Switch(
                      value: isTajweed,
                      onChanged: onTajweedChanged,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Shared bottom-sheet drag handle bar.
class _SheetDragHandle extends StatelessWidget {
  const _SheetDragHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// Interactive bottom sheet for customizing Ayah List Mode display settings.
class _ListSettingsSheet extends StatefulWidget {
  final bool isDark;
  final double initialFontSize;
  final bool initialShowHeader;
  final bool initialShowFooter;
  final bool initialShowTranslation;
  final bool initialIsTajweed;
  final Translation initialTranslation;
  final VoidCallback onReset;
  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<double> onFontSizeChangeEnd;
  final ValueChanged<bool> onShowHeaderChanged;
  final ValueChanged<bool> onShowFooterChanged;
  final ValueChanged<bool> onShowTranslationChanged;
  final ValueChanged<bool> onTajweedChanged;
  final ValueChanged<Translation> onTranslationChanged;

  const _ListSettingsSheet({
    required this.isDark,
    required this.initialFontSize,
    required this.initialShowHeader,
    required this.initialShowFooter,
    required this.initialShowTranslation,
    required this.initialIsTajweed,
    required this.initialTranslation,
    required this.onReset,
    required this.onFontSizeChanged,
    required this.onFontSizeChangeEnd,
    required this.onShowHeaderChanged,
    required this.onShowFooterChanged,
    required this.onShowTranslationChanged,
    required this.onTajweedChanged,
    required this.onTranslationChanged,
  });

  @override
  State<_ListSettingsSheet> createState() => _ListSettingsSheetState();
}

class _ListSettingsSheetState extends State<_ListSettingsSheet> {
  late double _fontSize;
  late bool _showHeader;
  late bool _showFooter;
  late bool _showTranslation;
  late bool _isTajweed;
  late Translation _translation;

  @override
  void initState() {
    super.initState();
    _fontSize = widget.initialFontSize;
    _showHeader = widget.initialShowHeader;
    _showFooter = widget.initialShowFooter;
    _showTranslation = widget.initialShowTranslation;
    _isTajweed = widget.initialIsTajweed;
    _translation = widget.initialTranslation;
  }

  Widget _buildToggleTile({
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      value: value,
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SheetDragHandle(),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'List Mode Settings',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _fontSize = QuranPreferences.defaultListFontSize;
                      _showHeader = false;
                      _showFooter = false;
                      _showTranslation = false;
                    });
                    widget.onReset();
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Verse Font Size',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text('${_fontSize.round()} px'),
              ],
            ),
            Slider(
              value: _fontSize,
              min: QuranPreferences.minListFontSize,
              max: QuranPreferences.maxListFontSize,
              divisions: 14,
              label: '${_fontSize.round()}',
              onChanged: (val) {
                setState(() => _fontSize = val);
                widget.onFontSizeChanged(val);
              },
              onChangeEnd: widget.onFontSizeChangeEnd,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color:
                    widget.isDark
                        ? const Color(0xFF2B2824)
                        : const Color(0xFFF9F6EE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                basmala,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: QuranTextStyles.hafsStyle(
                  fontSize: _fontSize,
                  color: widget.isDark ? Colors.white : Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _buildToggleTile(
              title: 'Show Ayah Header',
              subtitle: 'Verse reference & bookmark badge',
              value: _showHeader,
              onChanged: (val) {
                setState(() => _showHeader = val);
                widget.onShowHeaderChanged(val);
              },
            ),
            _buildToggleTile(
              title: 'Show Ayah Footer',
              subtitle: 'Juz & page metadata line',
              value: _showFooter,
              onChanged: (val) {
                setState(() => _showFooter = val);
                widget.onShowFooterChanged(val);
              },
            ),
            _buildToggleTile(
              title: 'Show Inline Translation',
              subtitle: 'Display translation under verses',
              value: _showTranslation,
              onChanged: (val) {
                setState(() => _showTranslation = val);
                widget.onShowTranslationChanged(val);
              },
            ),
            _buildToggleTile(
              title: 'Tajweed Colors',
              value: _isTajweed,
              onChanged: (val) {
                setState(() => _isTajweed = val);
                widget.onTajweedChanged(val);
              },
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Translation Edition',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                DropdownButton<Translation>(
                  value: _translation,
                  onChanged: (val) {
                    if (val == null) return;
                    setState(() => _translation = val);
                    widget.onTranslationChanged(val);
                  },
                  items:
                      Translation.values
                          .map(
                            (t) =>
                                DropdownMenuItem(value: t, child: Text(t.name)),
                          )
                          .toList(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Interactive bottom sheet showing Ayah details, translation, and actions.
class _AyahDetailsSheet extends StatefulWidget {
  final Ayah ayah;
  final String translationText;
  final bool isDark;
  final bool initialBookmarked;
  final bool initialPlaying;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTogglePlay;
  final VoidCallback onCopy;

  const _AyahDetailsSheet({
    required this.ayah,
    required this.translationText,
    required this.isDark,
    required this.initialBookmarked,
    required this.initialPlaying,
    required this.onToggleBookmark,
    required this.onTogglePlay,
    required this.onCopy,
  });

  @override
  State<_AyahDetailsSheet> createState() => _AyahDetailsSheetState();
}

class _AyahDetailsSheetState extends State<_AyahDetailsSheet> {
  late bool _isBookmarked;
  late bool _isPlaying;

  @override
  void initState() {
    super.initState();
    _isBookmarked = widget.initialBookmarked;
    _isPlaying = widget.initialPlaying;
  }

  @override
  Widget build(BuildContext context) {
    final int surah = widget.ayah.surahNumber;
    final int verse = widget.ayah.ayahNumber;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SheetDragHandle(),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${getSurahTransliteratedName(surah)} ($surah:$verse)',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${getSurahNameArabic(surah)} • ص ${widget.ayah.page}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'hafs',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color:
                    widget.isDark
                        ? const Color(0xFF2B2824)
                        : const Color(0xFFF9F6EE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                widget.ayah.ayah.replaceAll('\n', ' ').trim(),
                style: QuranTextStyles.hafsStyle(
                  fontSize: 22,
                  height: 1.8,
                  color: widget.isDark ? Colors.white : Colors.black,
                ),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.translationText,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.45,
                color:
                    widget.isDark
                        ? Colors.white.withValues(alpha: 0.85)
                        : Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.spaceEvenly,
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  icon: Icon(
                    _isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: _isBookmarked ? Colors.amber : null,
                  ),
                  label: Text(_isBookmarked ? 'Bookmarked' : 'Bookmark'),
                  onPressed: () {
                    setState(() => _isBookmarked = !_isBookmarked);
                    widget.onToggleBookmark();
                  },
                ),
                FilledButton.icon(
                  icon: Icon(
                    _isPlaying
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  label: Text(_isPlaying ? 'Pause' : 'Recite'),
                  onPressed: () {
                    setState(() => _isPlaying = !_isPlaying);
                    widget.onTogglePlay();
                  },
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy'),
                  onPressed: widget.onCopy,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
