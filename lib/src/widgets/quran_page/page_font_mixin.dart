import 'package:material_ui/material_ui.dart';

import '../../utils/font_loader_service.dart';
import 'ayah_span_builder.dart';

/// Shared page-font loading and error/retry state management for Quran page widgets.
///
/// Subclasses provide [fontPageIndex], [isPageDark], [pageLoadingBuilder], and
/// [pageErrorBuilder], call [checkPageFont] from `initState` and `didUpdateWidget`,
/// and render [buildPageFontFallback] whenever [isPageFontReady] is `false`.
mixin PageFontLoaderMixin<T extends StatefulWidget> on State<T> {
  bool _fontReady = false;
  bool _fontError = false;

  /// Zero-based Quran page index whose QCF font is required.
  int get fontPageIndex;

  /// Whether the active reader theme is dark mode.
  bool get isPageDark;

  /// Optional custom widget to show while the page font loads.
  Widget? get pageLoadingBuilder;

  /// Optional custom error widget builder with retry callback.
  Widget Function(int pageIndex, VoidCallback onRetry)? get pageErrorBuilder;

  /// Whether the QCF font for [fontPageIndex] is loaded and ready to render.
  bool get isPageFontReady => _fontReady;

  /// Whether loading the QCF font for [fontPageIndex] failed.
  bool get hasPageFontError => _fontError;

  /// Optional hook invoked after an asynchronous font load completes successfully.
  void onPageFontReady() {}

  /// Ensures the QCF font for [fontPageIndex] is loaded, updating state as needed.
  void checkPageFont() {
    final int expectedPage = fontPageIndex;
    if (QdkFontLoader.isFontLoaded(expectedPage)) {
      _fontReady = true;
      _fontError = false;
      return;
    }

    _fontReady = false;
    _fontError = false;

    QdkFontLoader.ensureFontLoaded(expectedPage)
        .then((_) {
          if (!mounted || fontPageIndex != expectedPage) return;
          setState(() {
            _fontReady = true;
            _fontError = false;
          });
          onPageFontReady();
        })
        .catchError((_) {
          if (!mounted || fontPageIndex != expectedPage) return;
          setState(() {
            _fontError = true;
          });
        });
  }

  /// Clears any prior error state and retries loading [fontPageIndex].
  void retryPageFontLoad() {
    checkPageFont();
    if (mounted) {
      setState(() {});
    }
  }

  /// Builds the loading or error fallback UI using standard Mushaf widgets or builders.
  Widget buildPageFontFallback() {
    if (_fontError) {
      return buildPageErrorWidget(
        pageIndex: fontPageIndex,
        isDark: isPageDark,
        errorBuilder: pageErrorBuilder,
        onRetry: retryPageFontLoad,
      );
    }
    return buildPageLoadingWidget(
      pageIndex: fontPageIndex,
      isDark: isPageDark,
      loadingBuilder: pageLoadingBuilder,
    );
  }
}
