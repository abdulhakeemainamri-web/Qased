import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/connectivity_provider.dart';
import '../theme/app_semantic_colors.dart';

/// مؤشر حالة الاتصال بالإنترنت
/// يظهر فقط عند قطع الاتصال
class OfflineIndicator extends StatelessWidget {
  final bool showOnlyWhenOffline;
  final EdgeInsets padding;
  final Duration animationDuration;

  const OfflineIndicator({
    super.key,
    this.showOnlyWhenOffline = true,
    this.padding = const EdgeInsets.all(0),
    this.animationDuration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    return Consumer<ConnectivityProvider>(
      builder: (context, connectivity, _) {
        if (showOnlyWhenOffline && connectivity.isOnline) {
          return const SizedBox.shrink();
        }

        if (connectivity.isOnline) {
          return AnimatedOpacity(
            opacity: 0,
            duration: animationDuration,
            child: const SizedBox.shrink(),
          );
        }

        return AnimatedContainer(
          duration: animationDuration,
          color: semantic.offlineContainer,
          padding: padding.add(
            const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          ),
          child: Semantics(
            liveRegion: true,
            child: Row(
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  color: semantic.onOfflineContainer,
                  size: 18,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'بدون اتصال بالإنترنت',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: semantic.onOfflineContainer,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'سيتم المزامنة تلقائياً عند عودة الاتصال',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: semantic.onOfflineContainer,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// شريط مختصر لحالة الاتصال
class CompactOfflineIndicator extends StatelessWidget {
  final Color? backgroundColor;
  final Color? textColor;

  const CompactOfflineIndicator({
    super.key,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final effectiveText = textColor ?? semantic.onOfflineContainer;

    return Consumer<ConnectivityProvider>(
      builder: (context, connectivity, _) {
        if (connectivity.isOnline) {
          return const SizedBox.shrink();
        }

        return Container(
          width: double.infinity,
          color: backgroundColor ?? semantic.offlineContainer,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          child: Semantics(
            liveRegion: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_off, size: 14, color: effectiveText),
                const SizedBox(width: 6),
                Text(
                  'بدون إنترنت',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: effectiveText,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// مؤشر الحالة العائم - يظهر في الزاوية
class FloatingOfflineIndicator extends StatelessWidget {
  final Alignment alignment;
  final Offset offset;

  const FloatingOfflineIndicator({
    super.key,
    this.alignment = Alignment.topCenter,
    this.offset = const Offset(0, 60),
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectivityProvider>(
      builder: (context, connectivity, _) {
        if (connectivity.isOnline) {
          return const SizedBox.shrink();
        }

        return Positioned(
          top: alignment == Alignment.topCenter ? 0 : null,
          bottom: alignment == Alignment.bottomCenter ? 0 : null,
          left: 0,
          right: 0,
          child: const OfflineIndicator(padding: EdgeInsets.zero),
        );
      },
    );
  }
}
