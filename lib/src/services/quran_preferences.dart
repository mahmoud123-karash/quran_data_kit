import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Service responsible for persisting and retrieving user preferences for the
/// Quran reader, such as reading display mode (Page vs List), Tajweed colors,
/// verse font size, optional Ayah header/footer toggles, and reading progress.
class QuranPreferences {
  QuranPreferences._();

  /// Shared singleton instance.
  static final QuranPreferences instance = QuranPreferences._();

  static const String _fileName = 'qdk_preferences.json';
  static Map<String, dynamic> _cache = {};
  static bool _initialized = false;
  static File? _file;

  /// Default Quran verse font size in Ayah List Mode.
  static const double defaultListFontSize = 24.0;

  /// Minimum Quran verse font size in Ayah List Mode.
  static const double minListFontSize = 16.0;

  /// Maximum Quran verse font size in Ayah List Mode.
  static const double maxListFontSize = 44.0;

  /// Preference key for Ayah List Mode (defaults to false).
  static const String keyListMode = 'quran_reader_list_mode';

  /// Preference key for Tajweed color-coded rendering (defaults to true).
  static const String keyTajweed = 'quran_reader_tajweed';

  /// Preference key for the last read page number (defaults to 1).
  static const String keyLastPage = 'quran_reader_last_page';

  /// Preference key for the verse font size in Ayah List Mode (defaults to 24.0).
  static const String keyListFontSize = 'quran_reader_list_font_size';

  /// Preference key for showing the optional header on each Ayah item (defaults to false).
  static const String keyShowAyahHeader = 'quran_reader_show_ayah_header';

  /// Preference key for showing the optional footer on each Ayah item (defaults to false).
  static const String keyShowAyahFooter = 'quran_reader_show_ayah_footer';

  /// Preference key for showing inline translations in List Mode (defaults to false).
  static const String keyShowTranslation = 'quran_reader_show_translation';

  /// Preference key for selected translation identifier.
  static const String keyTranslation = 'quran_reader_translation';

  /// Preference key for bookmarked Ayah identifiers ("surah:ayah").
  static const String keyBookmarks = 'quran_reader_bookmarks';

  /// Initializes the preferences cache by loading saved data from disk.
  ///
  /// Falls back safely to an in-memory cache if file access is unavailable
  /// (e.g. in headless unit tests).
  Future<void> init() async {
    if (_initialized) return;

    try {
      final dir = await getApplicationDocumentsDirectory();
      _file = File('${dir.path}/$_fileName');
      if (await _file!.exists()) {
        final content = await _file!.readAsString();
        if (content.isNotEmpty) {
          final decoded = jsonDecode(content);
          if (decoded is Map<String, dynamic>) {
            _cache = Map<String, dynamic>.from(decoded);
          }
        }
      }
    } catch (e) {
      debugPrint('QuranPreferences: in-memory cache active ($e)');
    } finally {
      _initialized = true;
    }
  }

  /// Whether Ayah List Mode is enabled. Defaults to `false`.
  bool get isListMode => getBool(keyListMode, defaultValue: false);

  /// Updates and persists the Ayah List Mode setting.
  Future<void> setListMode(bool value) => setBool(keyListMode, value);

  /// Whether Tajweed color rendering is enabled. Defaults to `true`.
  bool get isTajweed => getBool(keyTajweed, defaultValue: true);

  /// Updates and persists the Tajweed mode setting.
  Future<void> setTajweed(bool value) => setBool(keyTajweed, value);

  /// The last read page number (1–604). Defaults to `1`.
  int get lastPage => getInt(keyLastPage, defaultValue: 1).clamp(1, 604);

  /// Updates and persists the last read page.
  Future<void> setLastPage(int value) =>
      setInt(keyLastPage, value.clamp(1, 604));

  /// The Quran verse font size in Ayah List Mode. Defaults to `24.0`.
  double get listFontSize =>
      getDouble(
        keyListFontSize,
        defaultValue: defaultListFontSize,
      ).clamp(minListFontSize, maxListFontSize);

  /// Updates and persists the verse font size for Ayah List Mode.
  Future<void> setListFontSize(double value) =>
      setDouble(keyListFontSize, value.clamp(minListFontSize, maxListFontSize));

  /// Whether the optional header above each Ayah item is visible. Defaults to `false`.
  bool get showAyahHeader => getBool(keyShowAyahHeader, defaultValue: false);

  /// Updates and persists the Ayah header visibility setting.
  Future<void> setShowAyahHeader(bool value) =>
      setBool(keyShowAyahHeader, value);

  /// Whether the optional footer below each Ayah item is visible. Defaults to `false`.
  bool get showAyahFooter => getBool(keyShowAyahFooter, defaultValue: false);

  /// Updates and persists the Ayah footer visibility setting.
  Future<void> setShowAyahFooter(bool value) =>
      setBool(keyShowAyahFooter, value);

  /// Whether inline translation is displayed beneath Ayahs in List Mode. Defaults to `false`.
  bool get showTranslation => getBool(keyShowTranslation, defaultValue: false);

  /// Updates and persists the inline translation toggle.
  Future<void> setShowTranslation(bool value) =>
      setBool(keyShowTranslation, value);

  /// Returns the saved list of bookmarked Ayah identifiers ("$surah:$ayah").
  List<String> getBookmarks() {
    final val = _cache[keyBookmarks];
    if (val is List) {
      return val.map((e) => e.toString()).toList();
    }
    return [];
  }

  /// Updates and persists the list of bookmarked Ayahs.
  Future<void> setBookmarks(List<String> bookmarks) =>
      _setValue(keyBookmarks, bookmarks);

  /// Returns a boolean preference value for [key], or [defaultValue] if not found.
  bool getBool(String key, {bool defaultValue = false}) =>
      _getValue<bool>(key, defaultValue);

  /// Sets and persists a boolean preference for [key].
  Future<void> setBool(String key, bool value) => _setValue(key, value);

  /// Returns an integer preference value for [key], or [defaultValue] if not found.
  int getInt(String key, {int defaultValue = 0}) =>
      _getValue<int>(key, defaultValue);

  /// Sets and persists an integer preference for [key].
  Future<void> setInt(String key, int value) => _setValue(key, value);

  /// Returns a floating-point preference value for [key], or [defaultValue] if not found.
  double getDouble(String key, {double defaultValue = 0.0}) {
    final val = _cache[key];
    return val is num ? val.toDouble() : defaultValue;
  }

  /// Sets and persists a floating-point preference for [key].
  Future<void> setDouble(String key, double value) => _setValue(key, value);

  /// Returns a string preference value for [key], or [defaultValue] if not found.
  String getString(String key, {String defaultValue = ''}) =>
      _getValue<String>(key, defaultValue);

  /// Sets and persists a string preference for [key].
  Future<void> setString(String key, String value) => _setValue(key, value);

  T _getValue<T>(String key, T defaultValue) {
    final val = _cache[key];
    return val is T ? val : defaultValue;
  }

  Future<void> _setValue(String key, Object? value) async {
    _cache[key] = value;
    await _save();
  }

  /// Flushes current cached preferences to disk.
  Future<void> _save() async {
    try {
      if (_file == null) {
        final dir = await getApplicationDocumentsDirectory();
        _file = File('${dir.path}/$_fileName');
      }
      await _file!.writeAsString(jsonEncode(_cache));
    } catch (_) {
      // In-memory cache is retained even if disk writing is not supported
    }
  }

  /// Sets mock values for unit testing.
  @visibleForTesting
  static void setMockInitialValues(Map<String, dynamic> values) {
    _cache = Map<String, dynamic>.from(values);
    _initialized = true;
  }

  /// Resets preferences state for unit testing.
  @visibleForTesting
  static void debugReset() {
    _cache.clear();
    _initialized = false;
    _file = null;
  }
}
