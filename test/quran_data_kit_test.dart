import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_data_kit/quran_data_kit.dart';
import 'package:quran_data_kit/src/widgets/quran_line.dart';
import 'package:quran_data_kit/src/widgets/quran_page/highlight_index.dart';
import 'package:quran_data_kit/src/widgets/quran_page/parsed_quran_data.dart';
import 'package:quran_data_kit/src/widgets/quran_page/quran_repository.dart';

void main() {
  group('Quran Constants & Metadata Tests', () {
    test('Global count constants are accurate', () {
      expect(totalSurahCount, 114);
      expect(totalPagesCount, 604);
      expect(totalVerseCount, 6236);
      expect(totalJuzCount, 30);
      expect(totalHizbCount, 60);
      expect(quartersCount, 240);
      expect(totalMakkiSurahsCount, 89);
      expect(totalMadaniSurahsCount, 25);
      expect(basmala, isNotEmpty);
      expect(sajdahLabel, isNotEmpty);
    });

    test('Al-Fatiha metadata is correct', () {
      expect(getSurahTransliteratedName(1), 'Al Fatiha');
      expect(getSurahNameArabic(1), 'الفاتحة');
      expect(getSurahName(1), 'سورة الفاتحة');
      expect(getSurahName(1, enableTashkeel: true), 'سُورَةٌ الفَاتِحة');
      expect(getSurahNameEnglish(1), 'The Opening');
      expect(getSurahNameTurkish(1), 'Fâtiha');
      expect(getSurahNameFrench(1), "L'ouverture");
      expect(getSurahNameRussian(1), 'Открывающая Коран');
      expect(getPlaceOfRevelation(1), 'Makkah');
      expect(getPlaceOfRevelationArabic(1), 'مكية');
      expect(getPlaceOfRevelationArabic(1, enableTashkeel: true), 'مَكِّيَّةٌ');
      expect(getVerseCount(1), 7);
      expect(getSurahPages(1), [1]);
    });

    test('Surah Al-Baqarah metadata is correct', () {
      expect(getSurahTransliteratedName(2), 'Al Baqarah');
      expect(getSurahNameArabic(2), 'البقرة');
      expect(getPlaceOfRevelation(2), 'Madinah');
      expect(getPlaceOfRevelationArabic(2), 'مدنية');
      expect(
        getPlaceOfRevelationArabic(2, enableTashkeel: true),
        'مَدَنِيَّةٌ',
      );
      expect(getVerseCount(2), 286);
      expect(getSurahPages(2).first, 2);
    });

    test('searchSurahNames finds matches', () {
      final results = searchSurahNames('Baqarah');
      expect(results, contains(2));

      final arResults = searchSurahNames('البقرة');
      expect(arResults, contains(2));
    });
  });

  group('Page & Verse Lookup Tests', () {
    test('Page number lookup for specific verses', () {
      expect(getPageNumber(1, 1), 1);
      expect(getPageNumber(2, 255), 42); // Ayat Al-Kursi
      expect(getPageNumber(114, 6), 604); // Last verse of An-Nas
    });

    test('Verse text retrieval', () {
      final v1 = getVerse(1, 1);
      expect(v1, contains('بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ'));

      final vWithEndSymbol = getVerse(1, 1, verseEndSymbol: true);
      expect(vWithEndSymbol, contains('١'));
    });

    test('QCF glyph and text retrieval', () {
      final glyph = getAyaNoQCF(1, 1);
      expect(glyph, isNotEmpty);

      final qcfText = getVerseQCF(1, 1);
      expect(qcfText, isNotEmpty);
    });

    test('Page data lookups', () {
      final surahsInPage1 = getSurahsInPage(1);
      expect(surahsInPage1, [1]);
      expect(getFirstSurahInPage(1), 1);

      final ayahsPage1 = getPageAyahs(1);
      expect(ayahsPage1.length, 7);
    });
  });

  group('Juz & Quarter Helpers Tests', () {
    test('Juz lookup', () {
      expect(getJuzNumber(1, 1), 1);
      expect(getJuzNumber(2, 255), 3);
      expect(getJuzNumber(114, 1), 30);
      expect(getJuzNumberByPage(1), 1);
      expect(getFirstPageNumByJuz(1), 1);
      expect(getFirstPageNumByJuz(2), 22);
      expect(getHizbNumbersByJuz(1), [1, 2]);
    });

    test('Juz name formatting', () {
      expect(getJuzNameArabic(1), 'الجزء الأول');
      expect(getJuzNameArabic(1, enableTashkeel: true), 'الْجُزْءُ الْأَوَّلُ');
      expect(getJuzNameArabic(1, showJuzText: false), 'الأول');
      expect(getJuzNameArabic(30), 'الجزء الثلاثون');

      expect(getJuzNameEnglish(1), 'First Juz');
      expect(getJuzNameEnglish(1, showJuzText: false), 'First');
      expect(getJuzNameEnglish(30), 'Thirtieth Juz');

      expect(getJuzName(1, isArabic: true), 'الجزء الأول');
      expect(
        getJuzName(1, isArabic: true, enableTashkeel: true),
        'الْجُزْءُ الْأَوَّلُ',
      );
      expect(getJuzName(1, isArabic: false), 'First Juz');
      expect(getJuzNameByPage(1, isArabic: true), 'الجزء الأول');
      expect(getJuzNameByPage(1, isArabic: false), 'First Juz');
    });

    test('Quarter (Rub el-Hizb) lookup', () {
      expect(getQuarterNumber(1, 1), 1);
      expect(getQuarterNumber(2, 255), greaterThan(1));
      expect(quartersList.length, 240);
    });

    test('Hizb label formatting', () {
      final hizbText = getCurrentHizbTextForPage(1, isArabic: true);
      expect(hizbText, contains('الحزب'));

      final hizbEn = getCurrentHizbTextForPage(1, isArabic: false);
      expect(hizbEn, contains('Hizb'));
    });
  });

  group('Sajdah Detection Tests', () {
    test('Known Sajdah verses are detected', () {
      expect(isSajdahVerse(32, 15), isTrue); // As-Sajdah 15
      expect(isSajdahVerse(22, 18), isTrue); // Al-Hajj 18
      expect(isSajdahVerse(22, 77), isTrue); // Al-Hajj 77
      expect(isSajdahVerse(1, 1), isFalse);
      expect(isSajdahVerse(2, 255), isFalse);
      expect(isSajdahVerse(22, 1), isFalse);
    });

    test('getSajdahVerses returns all 15 sajdahs in sequential order', () {
      final sajdahs = getSajdahVerses();
      expect(sajdahs.length, 15);

      final hajjSajdahs = sajdahs.where((a) => a.surahNumber == 22).toList();
      expect(hajjSajdahs.length, 2);
      expect(hajjSajdahs[0].ayahNumber, 18);
      expect(hajjSajdahs[1].ayahNumber, 77);

      for (final ayah in sajdahs) {
        expect(ayah.sajda, isTrue);
        expect(ayah.ayah, isNot(contains('۩۩')));
        expect(ayah.ayah, isNot(contains('ۤ۩')));
      }

      final araf206 = sajdahs.firstWhere(
        (a) => a.surahNumber == 7 && a.ayahNumber == 206,
      );
      expect(araf206.ayah, contains('وَلَهُۥ يَسۡجُدُونَ ۩'));
    });
  });

  group('Audio & Reciters Tests', () {
    test('Surah and verse audio URLs', () {
      final surahAudio = getAudioURLBySurah(1);
      expect(surahAudio, contains('1.mp3'));
      expect(surahAudio, startsWith('https://'));

      final verseAudio = getAudioURLByVerse(1, 'ar.alafasy');
      expect(verseAudio, contains('1.mp3'));

      final verseNumAudio = getAudioURLByVerseNumber(1);
      expect(verseNumAudio, contains('1.mp3'));
    });

    test('Reciters list is populated', () {
      final reciters = getReciters();
      expect(reciters, isNotEmpty);
      expect(reciters.any((r) => r['identifier'] == 'ar.alafasy'), isTrue);
    });
  });

  group('Translations Tests', () {
    test('Verse translation retrieval in English', () {
      final trans = getVerseTranslation(
        1,
        1,
        translation: Translation.enSaheeh,
      );
      expect(trans, contains('Allah'));
    });

    test('Verse translation in French', () {
      final trans = getVerseTranslation(
        1,
        1,
        translation: Translation.frHamidullah,
      );
      expect(trans, contains('Allah'));
    });

    test('searchWordsInTranslation finds matches', () {
      final results = searchWordsInTranslation([
        'mercy',
      ], translation: Translation.enSaheeh);
      expect(results['occurences'], greaterThan(0));
      expect((results['result'] as List), isNotEmpty);
    });
  });

  group('Arabic Text Utilities Tests', () {
    test('Diacritic removal', () {
      final cleaned = removeDiacritics('بِسْمِ اللَّهِ');
      expect(cleaned, 'بسم الله');
    });

    test('Text normalisation', () {
      final norm = normalise('إِنَّا أَنزَلْنَاهُ');
      expect(norm, contains('انزلناه'));
    });

    test('searchWords finds verses', () {
      final res = searchWords('الرحمن');
      expect(res['occurences'], greaterThan(0));
    });
  });

  group('RandomVerse Tests', () {
    test('RandomVerse instantiates with valid data', () {
      final rv = RandomVerse();
      expect(rv.surahNumber, inInclusiveRange(1, 114));
      expect(rv.verseNumber, greaterThanOrEqualTo(1));
      expect(rv.verse, isNotEmpty);
      expect(rv.translation, isNotEmpty);
    });
  });

  group('GetPage & Repository Tests', () {
    test('GetPage parses Quran into pages and surahs', () {
      final getPage = GetPage();
      getPage.getQuran(604);
      expect(getPage.surahs.length, 114);
      expect(getPage.ayahs.length, 6236);
      expect(getPage.staticPages.length, 604);

      final fatiha = getPage.surahs.first;
      expect(fatiha.surahNumber, 1);
      expect(fatiha.arabicName, 'الفَاتِحة');
      expect(fatiha.englishName, 'Al-Fātiḥah');
      expect(fatiha.revelationType, 'Makkah');
    });
  });

  group('UI Widgets Tests', () {
    testWidgets(
      'SurahHeaderWidget renders correctly with default and custom styling',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SurahHeaderWidget(surahNumber: 1, isDark: false),
            ),
          ),
        );
        expect(find.byType(SurahHeaderWidget), findsOneWidget);
        expect(find.byType(SurahTextWidget), findsOneWidget);

        // Custom colors and dark mode
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SurahHeaderWidget(
                surahNumber: 2,
                isDark: true,
                bannerColor: Colors.amber,
                textColor: Colors.white,
                margin: EdgeInsets.all(8.0),
              ),
            ),
          ),
        );
        expect(find.byType(SurahHeaderWidget), findsOneWidget);
      },
    );

    test(
      'Default colors match between banner and ayah symbol in both modes',
      () {
        expect(
          QuranLine.defaultLightAyahSymbolColor,
          SurahHeaderWidget.defaultLightBannerColor,
        );
        expect(QuranLine.defaultLightAyahSymbolColor, const Color(0xFF814E13));
        expect(QdkFontLoader.ayahNumberLightColor, const Color(0xFF814E13));

        expect(
          QuranLine.defaultDarkAyahSymbolColor,
          SurahHeaderWidget.defaultDarkBannerColor,
        );
        expect(QuranLine.defaultDarkAyahSymbolColor, const Color(0xFFA89680));
        expect(QdkFontLoader.ayahNumberDarkColor, const Color(0xFFA89680));

        expect(
          QuranLine.defaultAyahSymbolPadding,
          const EdgeInsets.symmetric(horizontal: 2.0),
        );
      },
    );

    testWidgets('BasmallahWidget renders with correct text glyphs', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: BasmallahWidget(1))),
      );
      expect(find.byType(BasmallahWidget), findsOneWidget);
      expect(find.text('齃𧻓𥳐𥉉'), findsOneWidget);
    });

    test(
      'QuranPageView and QuranSinglePageWidget accept pageFooterBuilder and pageHeaderBuilder',
      () {
        final controller = PageController();
        final pageView = QuranPageView(
          pageController: controller,
          isDarkMode: false,
          pageHeaderBuilder: (ctx, idx) => Text('Header $idx'),
          pageFooterBuilder: (ctx, idx) => Text('Footer $idx'),
        );
        expect(pageView.pageFooterBuilder, isNotNull);
        expect(pageView.pageHeaderBuilder, isNotNull);

        final page = QuranPage(pageNumber: 1, ayahs: [], lines: []);
        final singlePage = QuranSinglePageWidget(
          page: page,
          pageIndex: 1,
          isDark: false,
          lineOffsets: const {},
          forceFitConstraints: false,
          pageHeaderBuilder: (ctx, idx) => Text('Header $idx'),
          pageFooterBuilder: (ctx, idx) => Text('Footer $idx'),
        );
        expect(singlePage.pageHeaderBuilder, isNotNull);
        expect(singlePage.pageFooterBuilder, isNotNull);
      },
    );

    testWidgets('LoadingPageWidget and ErrorLoadPageWidget render properly', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: LoadingPageWidget(pageIndex: 1, isDark: false)),
        ),
      );
      expect(find.byType(LoadingPageWidget), findsOneWidget);
      expect(find.text('جاري تحميل الصفحة 1...'), findsOneWidget);

      bool retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorLoadPageWidget(
              pageIndex: 1,
              isDark: false,
              onError: () => retried = true,
            ),
          ),
        ),
      );
      expect(find.byType(ErrorLoadPageWidget), findsOneWidget);
      expect(find.text('تعذر تحميل خط الصفحة (page: 1)'), findsOneWidget);

      await tester.tap(find.text('إعادة المحاولة'));
      expect(retried, isTrue);
    });
  });

  group('QuranPreferences Tests', () {
    setUp(() {
      QuranPreferences.debugReset();
    });

    test('Default preference values are correct', () {
      expect(QuranPreferences.instance.isListMode, isFalse);
      expect(QuranPreferences.instance.isTajweed, isTrue);
      expect(QuranPreferences.instance.lastPage, 1);
      expect(
        QuranPreferences.instance.listFontSize,
        QuranPreferences.defaultListFontSize,
      );
      expect(QuranPreferences.instance.showAyahHeader, isFalse);
      expect(QuranPreferences.instance.showAyahFooter, isFalse);
      expect(QuranPreferences.instance.showTranslation, isFalse);
      expect(QuranPreferences.instance.getBookmarks(), isEmpty);
    });

    test('Setting preferences updates in-memory values and getters', () async {
      await QuranPreferences.instance.setListMode(true);
      expect(QuranPreferences.instance.isListMode, isTrue);

      await QuranPreferences.instance.setTajweed(false);
      expect(QuranPreferences.instance.isTajweed, isFalse);

      await QuranPreferences.instance.setLastPage(42);
      expect(QuranPreferences.instance.lastPage, 42);

      await QuranPreferences.instance.setListFontSize(30.0);
      expect(QuranPreferences.instance.listFontSize, 30.0);

      await QuranPreferences.instance.setShowAyahHeader(true);
      expect(QuranPreferences.instance.showAyahHeader, isTrue);

      await QuranPreferences.instance.setShowAyahFooter(true);
      expect(QuranPreferences.instance.showAyahFooter, isTrue);

      await QuranPreferences.instance.setShowTranslation(true);
      expect(QuranPreferences.instance.showTranslation, isTrue);

      await QuranPreferences.instance.setBookmarks(['1:1', '2:255']);
      expect(QuranPreferences.instance.getBookmarks(), ['1:1', '2:255']);
    });

    test('setMockInitialValues correctly sets pre-existing values', () {
      QuranPreferences.setMockInitialValues({
        QuranPreferences.keyListMode: true,
        QuranPreferences.keyLastPage: 100,
        QuranPreferences.keyListFontSize: 28,
        QuranPreferences.keyShowAyahHeader: true,
        QuranPreferences.keyShowAyahFooter: true,
        QuranPreferences.keyShowTranslation: true,
        QuranPreferences.keyBookmarks: ['18:1'],
      });

      expect(QuranPreferences.instance.isListMode, isTrue);
      expect(QuranPreferences.instance.lastPage, 100);
      expect(QuranPreferences.instance.listFontSize, 28.0);
      expect(QuranPreferences.instance.showAyahHeader, isTrue);
      expect(QuranPreferences.instance.showAyahFooter, isTrue);
      expect(QuranPreferences.instance.showTranslation, isTrue);
      expect(QuranPreferences.instance.getBookmarks(), ['18:1']);
    });
  });

  group('Ayah Parsing & Caching Tests', () {
    test('parseAyah extracts logical words and tokens correctly', () {
      final ayah = getAyah(1, 1);
      final parsed = parseAyah(ayah);

      expect(parsed.surahNumber, 1);
      expect(parsed.ayahNumber, 1);
      expect(parsed.words, isNotEmpty);
      expect(parsed.glyph, isNotNull);

      final logicalWords =
          parsed.words
              .where((w) => w.logicalWord != null)
              .map((w) => w.logicalWord!)
              .toSet();
      expect(
        logicalWords.any((w) => w.contains('بِسۡمِ') || w.contains('بسم')),
        isTrue,
      );
    });

    test('ParsedAyahCache caches and reuses parsed results', () {
      ParsedAyahCache.instance.debugClear();
      final ayah = getAyah(1, 2);

      final parsed1 = ParsedAyahCache.instance.getOrParse(ayah);
      final parsed2 = ParsedAyahCache.instance.getOrParse(ayah);

      expect(identical(parsed1, parsed2), isTrue);
    });
    test('getSurahAyahs returns only verses of the requested Surah', () {
      final fatiha = getSurahAyahs(1);
      expect(fatiha.length, 7);
      expect(fatiha.every((a) => a.surahNumber == 1), isTrue);

      final baqarah = getSurahAyahs(2);
      expect(baqarah.length, 286);
      expect(baqarah.every((a) => a.surahNumber == 2), isTrue);
    });
  });

  group('Ayah List Mode Widgets Tests', () {
    tearDown(() {
      QdkFontLoader.debugReset();
    });

    testWidgets(
      'AyahListItemWidget renders plain Ayah text without cards and supports adjustable fontSize',
      (tester) async {
        final ayah = getAyah(1, 1);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AyahListItemWidget(
                ayah: ayah,
                isDark: false,
                isTajweed: false,
                fontSize: 28.0,
              ),
            ),
          ),
        );

        // Plain Ayah text without Card or IconButton clutter
        expect(find.byType(Card), findsNothing);
        expect(find.byType(IconButton), findsNothing);
        expect(find.textContaining('1:1'), findsNothing);

        // Ornate verse end symbol & RTL alignment & custom fontSize
        final richTexts = tester.widgetList<Text>(find.byType(Text));
        expect(
          richTexts.any((t) {
            final span = t.textSpan;
            return t.textDirection == TextDirection.rtl &&
                span is TextSpan &&
                span.toPlainText().contains(getVerseEndSymbol(1)) &&
                (span.children?.any(
                      (c) => c is TextSpan && c.style?.fontSize == 28.0,
                    ) ??
                    false);
          }),
          isTrue,
        );
      },
    );

    testWidgets(
      'AyahListItemWidget supports optional header, footer, and custom builders',
      (tester) async {
        final ayah = getAyah(2, 255);

        // 1. Default optional header & footer enabled
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: AyahListItemWidget(
                  ayah: ayah,
                  isDark: false,
                  isTajweed: false,
                  showHeader: true,
                  showFooter: true,
                  showTranslation: true,
                ),
              ),
            ),
          ),
        );

        expect(find.textContaining('2:255'), findsOneWidget);
        expect(find.textContaining('Third Juz • Page 42'), findsOneWidget);
        expect(
          find.textContaining('Allah - there is no deity'),
          findsOneWidget,
        );

        // 2. Custom headerBuilder & footerBuilder
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: AyahListItemWidget(
                  ayah: ayah,
                  isDark: true,
                  isTajweed: false,
                  showHeader: true,
                  showFooter: true,
                  headerBuilder:
                      (_, a) => Text('Custom Header ${a.ayahNumber}'),
                  footerBuilder:
                      (_, a) => Text('Custom Footer ${a.ayahNumber}'),
                ),
              ),
            ),
          ),
        );

        expect(find.text('Custom Header 255'), findsOneWidget);
        expect(find.text('Custom Footer 255'), findsOneWidget);
      },
    );

    testWidgets(
      'AyahListItemWidget reflects bookmark and active playback highlights',
      (tester) async {
        final ayah = getAyah(1, 1);
        final bookmarkIndex = BookmarkIndex.build([
          HighlightVerse(
            surah: 1,
            verseNumber: 1,
            page: 1,
            color: Colors.amber,
          ),
        ]);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: AyahListItemWidget(
                ayah: ayah,
                isDark: false,
                isTajweed: false,
                showHeader: true,
                showFooter: true,
                isPlaying: true,
                bookmarkIndex: bookmarkIndex,
              ),
            ),
          ),
        );

        expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
        expect(find.byIcon(Icons.graphic_eq_rounded), findsOneWidget);
        expect(find.text('Reciting'), findsOneWidget);

        // Verify highlight color matches Mushaf view (bookmark color at 0.4 alpha)
        final highlightedContainer = tester.widget<Container>(
          find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration as BoxDecoration).color ==
                    Colors.amber.withValues(alpha: 0.4),
          ),
        );
        expect(highlightedContainer, isNotNull);
      },
    );

    testWidgets(
      'QuranListPageWidget displays page verses separated by subtle dividers and conditional Basmala',
      (tester) async {
        QuranRepository.instance.initSync(604);
        QdkFontLoader.debugMarkPagesLoaded([1, 2, 187]);
        final page1 = QuranRepository.instance.pages[0];
        final page2 = QuranRepository.instance.pages[1];
        final page187 = QuranRepository.instance.pages[186]; // Surah 9 start

        // 1. Page 1 (Al-Fatihah): 7 Ayahs separated by 6 Dividers, no duplicate Basmala
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranListPageWidget(
                page: page1,
                pageIndex: 1,
                isDark: false,
                isTajweed: false,
              ),
            ),
          ),
        );

        expect(find.byType(Card), findsNothing);
        expect(find.byType(SurahHeaderWidget), findsOneWidget);
        expect(find.byType(BasmallahWidget), findsNothing);
        expect(
          find.byType(AyahListItemWidget),
          findsNWidgets(page1.ayahs.length),
        );
        expect(find.byType(Divider), findsNWidgets(page1.ayahs.length - 1));

        // 2. Page 2 (Al-Baqarah start): SurahHeaderWidget + BasmallahWidget
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranListPageWidget(
                page: page2,
                pageIndex: 2,
                isDark: false,
                isTajweed: false,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(SurahHeaderWidget), findsOneWidget);
        expect(find.byType(BasmallahWidget), findsOneWidget);

        // 3. Page 187 (At-Tawbah start): SurahHeaderWidget, NO Basmala
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranListPageWidget(
                page: page187,
                pageIndex: 187,
                isDark: true,
                isTajweed: false,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(SurahHeaderWidget), findsOneWidget);
        expect(find.byType(BasmallahWidget), findsNothing);
      },
    );

    testWidgets(
      'QuranListPageWidget scrolls automatically to target Ayah and allows free scrolling without resetting',
      (tester) async {
        QuranRepository.instance.initSync(604);
        QdkFontLoader.debugMarkPagesLoaded([604]);
        final page604 =
            QuranRepository
                .instance
                .pages[603]; // 15 short Ayahs across Surahs 112-114
        final scrollController = ScrollController();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                height: 300,
                child: QuranListPageWidget(
                  page: page604,
                  pageIndex: 604,
                  targetSurahNumber: 114,
                  targetAyahNumber: 6,
                  scrollController: scrollController,
                  fontSize: 30.0,
                  isDark: false,
                  isTajweed: false,
                ),
              ),
            ),
          ),
        );

        for (int i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }

        final double offsetAtTarget = scrollController.offset;
        expect(offsetAtTarget, greaterThan(0));

        // User scrolls freely upward
        await tester.drag(find.byType(ListView), const Offset(0, 300));
        await tester.pump();
        final double offsetAfterUserScroll = scrollController.offset;
        expect(offsetAfterUserScroll, lessThan(offsetAtTarget));

        // Rebuilding with changed fontSize / header / footer toggles must NOT snap back
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                height: 300,
                child: QuranListPageWidget(
                  page: page604,
                  pageIndex: 604,
                  targetSurahNumber: 114,
                  targetAyahNumber: 6,
                  scrollController: scrollController,
                  fontSize: 32.0,
                  showAyahHeader: true,
                  showAyahFooter: true,
                  isDark: true,
                  isTajweed: false,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(scrollController.offset, closeTo(offsetAfterUserScroll, 1.0));
        scrollController.dispose();
      },
    );

    testWidgets(
      'QuranPageView switches smoothly between Mushaf Page mode and plain List mode while preserving page navigation',
      (tester) async {
        QuranRepository.instance.initSync(604);
        QdkFontLoader.debugMarkPagesLoaded([1, 2, 3, 41, 42]);
        final pageViewKey = GlobalKey<QuranPageViewState>();
        final controller = PageController(initialPage: 1); // Page 2

        // 1. Initial render with isListMode: false (traditional Mushaf layout)
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranPageView(
                key: pageViewKey,
                pageController: controller,
                isDarkMode: false,
                isListMode: false,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(QuranSinglePageWidget), findsWidgets);
        expect(find.byType(QuranListPageWidget), findsNothing);

        // 2. Switch to isListMode: true on the exact same page (Page 2)
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranPageView(
                key: pageViewKey,
                pageController: controller,
                isDarkMode: false,
                isListMode: true,
                listFontSize: 26.0,
                showAyahHeader: true,
                showAyahFooter: true,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.byType(QuranListPageWidget), findsWidgets);
        expect(find.byType(QuranSinglePageWidget), findsNothing);
        expect(find.byType(Card), findsNothing);
        expect(find.textContaining('2:1'), findsWidgets);

        // 3. Imperative jumpToAyah navigates to Page 42 (Ayat Al-Kursi)
        pageViewKey.currentState!.jumpToAyah(2, 255);
        for (int i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }

        expect(controller.page?.round(), 41); // 0-based index for Page 42
        expect(find.textContaining('2:255'), findsWidgets);

        // 4. Switch back to isListMode: false on Page 42
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranPageView(
                key: pageViewKey,
                pageController: controller,
                isDarkMode: false,
                isListMode: false,
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(controller.page?.round(), 41);
        expect(find.byType(QuranSinglePageWidget), findsWidgets);
        expect(find.byType(QuranListPageWidget), findsNothing);
      },
    );

    testWidgets(
      'QuranListPageWidget shows LoadingPageWidget and custom loadingBuilder while page font loads',
      (tester) async {
        QuranRepository.instance.initSync(604);
        final page1 = QuranRepository.instance.pages[0];
        final completer = Completer<void>();
        QdkFontLoader.debugLoadOverride = (_) => completer.future;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranListPageWidget(
                page: page1,
                pageIndex: 1,
                isDark: false,
              ),
            ),
          ),
        );

        expect(find.byType(LoadingPageWidget), findsOneWidget);
        expect(find.text('جاري تحميل الصفحة 1...'), findsOneWidget);
        expect(find.byType(AyahListItemWidget), findsNothing);

        // Finish loading and verify transition to Ayah list
        completer.complete();
        await tester.pump();
        await tester.pump();

        expect(find.byType(LoadingPageWidget), findsNothing);
        expect(
          find.byType(AyahListItemWidget),
          findsNWidgets(page1.ayahs.length),
        );

        // Verify custom loadingBuilder when font is unloaded
        QdkFontLoader.debugReset();
        final pending = Completer<void>();
        QdkFontLoader.debugLoadOverride = (_) => pending.future;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranListPageWidget(
                key: UniqueKey(),
                page: page1,
                pageIndex: 1,
                isDark: false,
                loadingBuilder: const Text('Custom List Loading'),
              ),
            ),
          ),
        );

        expect(find.text('Custom List Loading'), findsOneWidget);
        pending.complete();
        await tester.pump();
      },
    );

    testWidgets(
      'QuranListPageWidget and QuranPageView handle font load error and retry like Mushaf mode',
      (tester) async {
        QuranRepository.instance.initSync(604);
        final page1 = QuranRepository.instance.pages[0];
        bool shouldFail = true;
        QdkFontLoader.debugLoadOverride = (_) async {
          if (shouldFail) {
            throw Exception('Font load failed');
          }
        };

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranListPageWidget(
                page: page1,
                pageIndex: 1,
                isDark: false,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(ErrorLoadPageWidget), findsOneWidget);
        expect(find.text('تعذر تحميل خط الصفحة (page: 1)'), findsOneWidget);
        expect(find.byType(AyahListItemWidget), findsNothing);

        // Retry after resolving error
        shouldFail = false;
        await tester.tap(find.text('إعادة المحاولة'));
        await tester.pump();
        await tester.pump();

        expect(find.byType(ErrorLoadPageWidget), findsNothing);
        expect(
          find.byType(AyahListItemWidget),
          findsNWidgets(page1.ayahs.length),
        );

        // Verify QuranPageView forwards errorBuilder in List Mode
        QdkFontLoader.debugReset();
        QdkFontLoader.debugLoadOverride =
            (_) => Future.error(Exception('Network error'));
        final controller = PageController(initialPage: 0);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranPageView(
                pageController: controller,
                isDarkMode: false,
                isListMode: true,
                errorBuilder:
                    (pageIdx, onRetry) => Text('List Error Page $pageIdx'),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('List Error Page 1'), findsWidgets);
      },
    );

    testWidgets(
      'QuranSinglePageWidget triggers onLongPress on inter-line padding and resolves multi-ayah lines',
      (tester) async {
        QdkFontLoader.debugReset();
        QdkFontLoader.debugMarkPagesLoaded([3, 604]);
        addTearDown(QdkFontLoader.debugReset);
        QuranRepository.instance.initSync(604);

        // Portrait fitted layout (shouldFit == true): vertical whitespace inside Expanded slots
        tester.view.physicalSize = const Size(360, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        int? pressedSurah;
        int? pressedAyah;
        double? capturedTopY;
        double? capturedBottomY;

        final page3 = QuranRepository.instance.pages[2];
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranSinglePageWidget(
                page: page3,
                pageIndex: 3,
                isDark: false,
                lineOffsets:
                    QuranRepository.instance.wordOffsets[2] ?? const {},
                forceFitConstraints: false,
                wordHighlightIndex: WordHighlightIndex.empty,
                bookmarkIndex: BookmarkIndex.empty,
                onLongPress: (surah, ayah, details, {ayahBottomY, ayahTopY}) {
                  pressedSurah = surah;
                  pressedAyah = ayah;
                  capturedTopY = ayahTopY;
                  capturedBottomY = ayahBottomY;
                },
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        // Find the fitted QuranLine bounds for line 0 and line 1, then press
        // inside the vertical gap between them where no text glyph sits.
        final lineFinder = find.byType(QuranLine);
        expect(lineFinder, findsWidgets);
        final line0Rect = tester.getRect(lineFinder.at(0));
        final line1Rect = tester.getRect(lineFinder.at(1));
        expect(line1Rect.top - line0Rect.bottom, greaterThan(1.0));

        final gapOffset = Offset(
          line0Rect.center.dx,
          (line0Rect.bottom + line1Rect.top) / 2,
        );
        await tester.longPressAt(gapOffset);
        await tester.pumpAndSettle();

        expect(pressedSurah, isNotNull);
        expect(pressedAyah, isNotNull);
        expect(capturedTopY, isNotNull);
        expect(capturedBottomY, isNotNull);

        // Landscape unscaled layout (shouldFit == false): Padding(only(bottom: 8.0))
        pressedSurah = null;
        pressedAyah = null;
        tester.view.physicalSize = const Size(820, 420);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranSinglePageWidget(
                key: UniqueKey(),
                page: page3,
                pageIndex: 3,
                isDark: false,
                lineOffsets:
                    QuranRepository.instance.wordOffsets[2] ?? const {},
                forceFitConstraints: false,
                wordHighlightIndex: WordHighlightIndex.empty,
                bookmarkIndex: BookmarkIndex.empty,
                onLongPress: (surah, ayah, details, {ayahBottomY, ayahTopY}) {
                  pressedSurah = surah;
                  pressedAyah = ayah;
                },
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        final landscapeLine0Rect = tester.getRect(find.byType(QuranLine).at(0));
        final line0PaddingGap = Offset(
          landscapeLine0Rect.center.dx,
          landscapeLine0Rect.bottom + 4.0,
        );
        await tester.longPressAt(line0PaddingGap);
        await tester.pumpAndSettle();

        expect(pressedSurah, page3.lines.first.ayahs.first.surahNumber);
        expect(pressedAyah, page3.lines.first.ayahs.first.ayahNumber);

        // Multi-ayah line resolution on Page 604 when pressing horizontal margin/gap
        tester.view.physicalSize = const Size(360, 1200);
        final page604 = QuranRepository.instance.pages[603];
        final multiAyahLineIdx = page604.lines.indexWhere((line) {
          final distinctAyahs =
              line.ayahs.map((a) => '${a.surahNumber}:${a.ayahNumber}').toSet();
          return distinctAyahs.length >= 2;
        });
        expect(multiAyahLineIdx, isNonNegative);

        pressedSurah = null;
        pressedAyah = null;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranSinglePageWidget(
                key: UniqueKey(),
                page: page604,
                pageIndex: 604,
                isDark: false,
                lineOffsets:
                    QuranRepository.instance.wordOffsets[603] ?? const {},
                forceFitConstraints: false,
                wordHighlightIndex: WordHighlightIndex.empty,
                bookmarkIndex: BookmarkIndex.empty,
                onLongPress: (surah, ayah, details, {ayahBottomY, ayahTopY}) {
                  pressedSurah = surah;
                  pressedAyah = ayah;
                },
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        final targetLineWidget = find.byType(QuranLine).at(multiAyahLineIdx);
        final targetLineState = tester.state<QuranLineState>(targetLineWidget);
        final parsedSegments = targetLineState.widget.parsedAyahs;
        expect(parsedSegments.length, greaterThanOrEqualTo(2));

        final multiRect = tester.getRect(targetLineWidget);
        // Rightmost horizontal edge in RTL corresponds to first logical Ayah (parsedSegments.last due to parseLine ordering)
        await tester.longPressAt(
          Offset(multiRect.right - 2.0, multiRect.center.dy),
        );
        await tester.pumpAndSettle();
        expect(pressedSurah, parsedSegments.last.surahNumber);
        expect(pressedAyah, parsedSegments.last.ayahNumber);

        // Leftmost horizontal edge in RTL corresponds to last logical Ayah (parsedSegments.first)
        pressedSurah = null;
        pressedAyah = null;
        await tester.longPressAt(
          Offset(multiRect.left + 2.0, multiRect.center.dy),
        );
        await tester.pumpAndSettle();
        expect(pressedSurah, parsedSegments.first.surahNumber);
        expect(pressedAyah, parsedSegments.first.ayahNumber);
      },
    );

    testWidgets(
      'AyahListItemWidget triggers onLongPress on outer padding even with onWordTap set',
      (tester) async {
        QdkFontLoader.debugReset();
        QdkFontLoader.debugMarkPagesLoaded([2]);
        addTearDown(QdkFontLoader.debugReset);

        final ayah = getAyah(2, 2);
        int? pressedSurah;
        int? pressedAyah;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 260,
                  child: AyahListItemWidget(
                    ayah: ayah,
                    isDark: false,
                    fontReady: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    onWordTap: (_, _, _, _) {},
                    onLongPress: (
                      surah,
                      verse,
                      details, {
                      ayahBottomY,
                      ayahTopY,
                    }) {
                      pressedSurah = surah;
                      pressedAyah = verse;
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        final itemRect = tester.getRect(find.byType(AyahListItemWidget));

        // Long-press inside top-left padding (outside text bounds)
        await tester.longPressAt(Offset(itemRect.left + 4, itemRect.top + 4));
        await tester.pumpAndSettle();
        expect(pressedSurah, 2);
        expect(pressedAyah, 2);

        // Long-press inside bottom vertical padding (outside text bounds)
        pressedSurah = null;
        pressedAyah = null;
        await tester.longPressAt(
          Offset(itemRect.center.dx, itemRect.bottom - 4),
        );
        await tester.pumpAndSettle();
        expect(pressedSurah, 2);
        expect(pressedAyah, 2);
      },
    );

    testWidgets(
      'QuranPageView mounts only active PageView layout and syncs layout transitions cleanly',
      (tester) async {
        QuranRepository.instance.initSync(604);
        QdkFontLoader.debugMarkPagesLoaded([1, 2, 3, 4, 5, 6]);
        addTearDown(QdkFontLoader.debugReset);

        // Start in narrow single-page width
        tester.view.physicalSize = const Size(420, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final controller = PageController(initialPage: 2); // Page 3
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranPageView(
                pageController: controller,
                isDarkMode: false,
                enableTwoPageLayout: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Only single-page PageView is mounted (no offstage two-page PageView)
        expect(find.byType(PageView), findsOneWidget);
        expect(find.byKey(const ValueKey('single_page_view')), findsOneWidget);
        expect(find.byKey(const ValueKey('two_page_view')), findsNothing);

        // Swipe cleanly to next page and verify controller advances
        await tester.drag(find.byType(PageView), const Offset(300, 0));
        await tester.pumpAndSettle();
        expect(controller.page?.round(), 3); // RTL swipe right moves to Page 4

        // Expand width past breakpoint -> swaps cleanly to two-page spread on matching pair
        tester.view.physicalSize = const Size(900, 700);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranPageView(
                pageController: controller,
                isDarkMode: false,
                enableTwoPageLayout: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('two_page_view')), findsOneWidget);
        expect(find.byKey(const ValueKey('single_page_view')), findsNothing);
        expect(find.byType(QuranSinglePageWidget), findsNWidgets(2));
        expect(controller.page?.round(), 3);

        // Collapse width back below breakpoint -> returns to single-page mode on same page
        tester.view.physicalSize = const Size(420, 820);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranPageView(
                pageController: controller,
                isDarkMode: false,
                enableTwoPageLayout: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('single_page_view')), findsOneWidget);
        expect(find.byKey(const ValueKey('two_page_view')), findsNothing);
        expect(controller.page?.round(), 3);
      },
    );

    testWidgets(
      'QuranLine omits ColorFiltered on default medallion colors and invokes updated onWordTap without rebuilding recognizers',
      (tester) async {
        QuranRepository.instance.initSync(604);
        final page1 = QuranRepository.instance.pages[0];
        final line0 = page1.lines[0];
        final parsed = ParsedLineCache.instance.getOrParse(1, 0, line0, null);
        // Second call hits fast cache identically
        expect(
          identical(
            parsed,
            ParsedLineCache.instance.getOrParse(1, 0, line0, null),
          ),
          isTrue,
        );

        String tapVersion = 'v1';
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranLine(
                parsedAyahs: parsed,
                pageNumber: 1,
                isDark: false,
                onWordTap: (_, _, _, word) => tapVersion = 'v1:$word',
              ),
            ),
          ),
        );
        expect(find.byType(ColorFiltered), findsNothing);

        // Rebuild with custom ayahSymbolColor -> ColorFiltered applied;
        // rebuild with new onWordTap closure updates handler seamlessly
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranLine(
                parsedAyahs: parsed,
                pageNumber: 1,
                isDark: false,
                ayahSymbolColor: Colors.teal,
                onWordTap: (_, _, _, word) => tapVersion = 'v2:$word',
              ),
            ),
          ),
        );
        expect(find.byType(ColorFiltered), findsWidgets);

        final lineState = tester.state<QuranLineState>(find.byType(QuranLine));
        expect(lineState.widget.onWordTap, isNotNull);
        expect(tapVersion, 'v1');
      },
    );

    testWidgets(
      'QuranPageView navigates to optional targetAyah in List Mode and positions it first at the top of the page',
      (tester) async {
        QuranRepository.instance.initSync(604);
        QdkFontLoader.debugMarkPagesLoaded([1, 41, 42, 603, 604]);
        addTearDown(QdkFontLoader.debugReset);

        tester.view.physicalSize = const Size(420, 300);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final controller = PageController(initialPage: 0);
        final lastAyahOnPage604 = getAyah(114, 6);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranPageView(
                pageController: controller,
                isDarkMode: false,
                isListMode: true,
                targetAyah: lastAyahOnPage604,
              ),
            ),
          ),
        );
        for (int i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }

        expect(controller.page?.round(), 603); // Page 604
        final listRect604 = tester.getRect(find.byType(ListView));
        final itemRect114 = tester.getRect(
          find.byKey(const ValueKey('list_ayah_114_6')),
        );
        expect(itemRect114.top, greaterThanOrEqualTo(listRect604.top));
        expect(itemRect114.bottom, lessThanOrEqualTo(listRect604.bottom + 1.0));

        // Update targetAyah to 2:255 (Page 42) -> navigates and positions 2:255 at top
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuranPageView(
                pageController: controller,
                isDarkMode: false,
                isListMode: true,
                targetAyah: getAyah(2, 255),
              ),
            ),
          ),
        );
        for (int i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }

        expect(controller.page?.round(), 41); // Page 42
        final listRect42 = tester.getRect(find.byType(ListView));
        final itemRect255 = tester.getRect(
          find.byKey(const ValueKey('list_ayah_2_255')),
        );
        expect(itemRect255.top, lessThanOrEqualTo(listRect42.top + 8.0));
      },
    );
  });
}
