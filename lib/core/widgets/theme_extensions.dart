/// Compatibility export for the centralized semantic theme system.
///
/// The implementation now lives in `core/theme/app_semantic_colors.dart` so
/// screens can obtain mode-aware colors through `BuildContext` getters such
/// as `context.cardSurfaceColor` and `context.poetryTextColor`.
library;

export '../theme/app_semantic_colors.dart';
