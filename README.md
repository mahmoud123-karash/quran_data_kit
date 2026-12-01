# 📖 Quran Data Kit

A modern, comprehensive, and high-performance Flutter/Dart package for Holy Quran applications.

`quran_data_kit` brings together an authentic **QCF (Quran Complex Font) Mushaf rendering engine**, rich **Quranic metadata** (Surahs, Juzs, Pages, Hizb quarters, Sajdah marks), **bundled offline translations in 16 languages**, **audio stream URLs**, and **Arabic text search and normalization utilities** — all in one clean, modular, and publication-ready package.

[![Pub Version](https://img.shields.io/pub/v/quran_data_kit?color=blue&style=flat-square)](https://pub.dev/packages/quran_data_kit)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Flutter](https://img.shields.io/badge/Platform-Flutter%20%7C%20Dart-02569B.svg)](https://flutter.dev)

---

## 📱 Screenshots

|                                                                     Standard (Light)                                                                     |                                                                    Standard (Dark)                                                                     |                                                                    Tajweed (Light)                                                                     |                                                                    Tajweed (Dark)                                                                    |                                                                   List Mode (Light)                                                                   |                                                                  List Mode (Dark)                                                                   |
| :------------------------------------------------------------------------------------------------------------------------------------------------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------: | :--------------------------------------------------------------------------------------------------------------------------------------------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------: |
| <img src="https://raw.githubusercontent.com/mahmoud123-karash/quran_data_kit/main/screenshots/standard_light.jpeg" width="180" alt="Standard (Light)" /> | <img src="https://raw.githubusercontent.com/mahmoud123-karash/quran_data_kit/main/screenshots/standard_dark.jpeg" width="180" alt="Standard (Dark)" /> | <img src="https://raw.githubusercontent.com/mahmoud123-karash/quran_data_kit/main/screenshots/tajweed_light.jpeg" width="180" alt="Tajweed (Light)" /> | <img src="https://raw.githubusercontent.com/mahmoud123-karash/quran_data_kit/main/screenshots/tajweed_dark.jpeg" width="180" alt="Tajweed (Dark)" /> | <img src="https://raw.githubusercontent.com/mahmoud123-karash/quran_data_kit/main/screenshots/list_light.jpeg" width="180" alt="List Mode (Light)" /> | <img src="https://raw.githubusercontent.com/mahmoud123-karash/quran_data_kit/main/screenshots/list_dark.jpeg" width="180" alt="List Mode (Dark)" /> |

---

## ✨ Features

- 📜 **Complete Quran Dataset**: In-memory metadata and text for all 114 Surahs, 6,236 Ayahs, 604 Hafs pages, 30 Juzs, and 240 Hizb quarters (Rub el-Hizb).
- 🎨 **QCF Tajweed Rendering Engine**:
  - `QuranPageView`: Authentic page-by-page Mushaf reader with smooth horizontal scrolling, responsive two-page layout on tablets, and lazy font caching.
  - `QuranSinglePageWidget`: Render any individual Mushaf page with headers, Basmallah, and QCF line layouts.
  - **Ayah List Mode (`isListMode`)**: Distraction-free, vertically scrollable plain-text verse view (`QuranListPageWidget`, `AyahListItemWidget`) with adjustable font size, optional Ayah header/footer/translation, and smooth Ayah jumping (`jumpToAyah`).
  - Dark mode and light mode Tajweed coloring.
  - Interactive Ayah and word highlighting (for audio sync, bookmarks, or memorization).
- 🔤 **Smart Font Management (`QdkFontLoader`)**:
  - Bundled calligraphy and Basmallah fonts.
  - Automatic on-demand streaming and local disk caching for all 604 page fonts.
  - Bulk background downloader for complete 100% offline usage.
- 🌍 **16 Offline Translations**: English (Saheeh International, Clear Quran), Turkish, Malayalam, Persian/Dari, French, Italian, Dutch, Portuguese, Russian, Urdu, Bengali, Chinese, Indonesian, Spanish, and Swedish.
- 🔊 **Audio Streaming Helpers**: CDN URLs for full Surahs and individual verses with multiple reciter identifiers.
- 🔍 **Arabic Text Utilities**: Diacritic removal, flexible orthographic normalization, and in-memory search across Emlaey and Uthmanic scripts.
- 🎲 **Random Verse Generator**: Simple `RandomVerse` class for verse-of-the-day widgets.
- ⚡ **Zero-Jank Performance**: Static caching and background Isolate offset computation ensures 60/120 FPS scrolling without asset I/O bottlenecks.

---

## 🚀 Getting Started

Add `quran_data_kit` to your `pubspec.yaml`:

```yaml
dependencies:
  quran_data_kit: ^1.1.1
```

Then run:

```bash
flutter pub get
```

---

## 📖 Usage Guide

### 1. Rendering a Full Mushaf Page (`QuranPageView`)

```dart
import 'package:material_ui/material_ui.dart';
import 'package:quran_data_kit/quran_data_kit.dart';

class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  final PageController _controller = PageController(initialPage: 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: QuranPageView(
          pageController: _controller,
          isTajweed: true,
          isDarkMode: Theme.of(context).brightness == Brightness.dark,
          isListMode: false,
          onPageChanged: (pageIndex) {
            debugPrint('Current page: $pageIndex');
          },
          onLongPress: (surah, verse, details, {ayahBottomY, ayahTopY}) {
            debugPrint('Long pressed on Surah $surah, Ayah $verse');
          },
          onWordTap: (surah, verse, wordIdx, word) {
            debugPrint('Tapped word #$wordIdx: $word');
          },
        ),
      ),
    );
  }
}
```

---

### 2. Managing & Downloading Fonts (`QdkFontLoader`)

`quran_data_kit` includes two types of fonts:

1. **Bundled Asset Fonts**: `arsura` (Surah headers), `hafs` (general Hafs script), and `QCF4_BSML` (Basmallah glyphs) are built directly into the package assets and work completely offline from the start.
2. **QCF Page Fonts (Pages 1–604)**: To keep the package upload size compact (~7 MB instead of 150+ MB), page-specific Tajweed fonts are compressed (`.ttf.gz`) and hosted on high-availability CDN mirrors.

#### A. Automatic On-Demand Streaming (Default / Zero Config)

You don't need to write any extra code to load fonts. When `QuranPageView` or `QuranSinglePageWidget` displays a page:

- The font is fetched from the CDN (if not already downloaded).
- It is decompressed in a background isolate.
- It is saved locally to the device's persistent storage (`app_documents/qcf_fonts/`).
- Neighboring pages are preloaded automatically for smooth swiping.
- Once downloaded, it loads instantly from disk offline.

#### B. Bulk Downloading for Full Offline Reading

To allow users to download all 604 page fonts upfront (~74.5 MB total) so the app works 100% offline without needing internet:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:quran_data_kit/quran_data_kit.dart';

Future<void> downloadQuranFonts({
  required void Function(double progress, int count) onProgressUpdate,
}) async {
  // Check if already downloaded
  final bool isComplete = await QdkFontLoader.isAllFontsDownloaded();
  if (isComplete) {
    debugPrint('All fonts are already on disk!');
    return;
  }

  // Start concurrent bulk download with progress tracking
  await QdkFontLoader.downloadAllFonts(
    concurrency: 4, // Number of concurrent worker threads
    onProgress: (downloaded, total, progress, bytesDownloaded) {
      debugPrint('Downloaded $downloaded / $total pages (${(progress * 100).toStringAsFixed(1)}%)');
      onProgressUpdate(progress, downloaded);
    },
    onComplete: () {
      debugPrint('All 604 Quran fonts downloaded successfully!');
    },
    onError: (error) {
      debugPrint('Download error: $error');
    },
    isCancelled: () => false, // Return true if user cancels the download
  );
}
```

#### C. Font Inspection & Utility APIs

```dart
import 'package:quran_data_kit/quran_data_kit.dart';

// Check if all 604 page fonts have been downloaded
bool isAllDownloaded = await QdkFontLoader.isAllFontsDownloaded();

// Get the current number of downloaded page fonts (0 - 604)
int downloadedCount = await QdkFontLoader.getDownloadedPagesCount();

// Check if a specific page font exists locally on disk
bool isPage5Saved = await QdkFontLoader.isPageFontOnDisk(5);

// Listen to individual page font save events
QdkFontLoader.onPageFontSaved = (int pageNumber) {
  debugPrint('Font for page $pageNumber was saved to disk.');
};

// Set a custom CDN base URL or self-hosted mirror
QdkFontLoader.setHostedCdnUrl('https://your-custom-cdn.com/qcf_tajweed');

// Clear cached fonts (both in-memory and on disk)
await QdkFontLoader.clearCache();
```

---

### 3. Metadata & Lookups

```dart
import 'package:quran_data_kit/quran_data_kit.dart';

// Surah metadata
String nameAr = getSurahNameArabic(1);     // "الفاتحة"
String nameEn = getSurahNameEnglish(1);    // "The Opening"
String place = getPlaceOfRevelation(1);    // "Makkah"
int totalVerses = getVerseCount(1);        // 7

// Multi-language names
String nameTr = getSurahNameTurkish(1);    // "Fâtiha"
String nameFr = getSurahNameFrench(1);     // "L'ouverture"
String nameRu = getSurahNameRussian(1);    // "Открывающая Коран"

// Page & Verse lookups
int page = getPageNumber(2, 255);          // 42 (Ayat Al-Kursi)
int juz = getJuzNumber(2, 255);            // 3
int quarter = getQuarterNumber(2, 255);    // 8

// Prostration (Sajdah) detection
bool isSajda = isSajdahVerse(32, 15);       // true
```

---

### 4. Bundled Offline Translations

```dart
import 'package:quran_data_kit/quran_data_kit.dart';

// English (Saheeh International)
String enText = getVerseTranslation(1, 1, translation: Translation.enSaheeh);

// French (Hamidullah)
String frText = getVerseTranslation(1, 1, translation: Translation.frHamidullah);

// Search words across translations
Map searchRes = searchWordsInTranslation(['mercy', 'forgiveness'], translation: Translation.enSaheeh);
debugPrint('Matches found: ${searchRes['occurences']}');
```

---

### 5. Audio URLs & Reciters

```dart
import 'package:quran_data_kit/quran_data_kit.dart';

// Full Surah audio
String surahAudio = getAudioURLBySurah(1);

// Verse audio by global ID and reciter
String verseAudio = getAudioURLByVerse(1, 'ar.alafasy');

// Reciter metadata list
List<Map<String, dynamic>> reciters = getReciters();
```

---

### 6. Verse of the Day (`RandomVerse`)

```dart
import 'package:quran_data_kit/quran_data_kit.dart';

final random = RandomVerse();
debugPrint('Surah: ${random.surahNumber}');
debugPrint('Ayah: ${random.verseNumber}');
debugPrint('Arabic: ${random.verse}');
debugPrint('Translation: ${random.translation}');
```

---

## 🛠️ Package Structure

```
quran_data_kit/
├── assets/
│   ├── fonts/           # Arsura, Hafs, and Basmalah fonts
│   └── surah_banner.png # Vector banner for Surah headers
├── example/             # Complete runnable demo Flutter app
├── lib/
│   ├── quran_data_kit.dart  # Top-level API and facade exports
│   └── src/
│       ├── data/            # In-memory Quran dataset, quarters, suwar, translations
│       ├── models/          # Ayah, Surah, QuranPage, Line, HighlightVerse, RandomVerse
│       ├── services/        # GetPage parser and isolate processor
│       ├── utils/           # QdkFontLoader, QuranTextStyles, text normalizers
│       └── widgets/         # QuranPageView, single page, header & basmallah widgets
```

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](https://github.com/mahmoud123-karash/quran_data_kit/blob/main/LICENSE) file for details.
