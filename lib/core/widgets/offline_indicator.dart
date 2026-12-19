import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/connectivity_provider.dart';
import 'theme_extensions.dart';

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
          color: context.warningColor.withValues(alpha: 0.95),
          padding: padding.add(
            const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          ),
          child: Row(
            children: [
              Icon(
                Icons.cloud_off_rounded,
                color: Colors.white,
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
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'سيتم المزامنة تلقائياً عند عودة الاتصال',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
    return Consumer<ConnectivityProvider>(
      builder: (context, connectivity, _) {
        if (connectivity.isOnline) {
          return const SizedBox.shrink();
        }

        return Container(
          width: double.infinity,
          color: backgroundColor ?? context.warningColor,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.cloud_off,
                size: 14,
                color: textColor ?? Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                'بدون إنترنت',
                style: TextStyle(
                  color: textColor ?? Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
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
          child: OfflineIndicator(
            padding: EdgeInsets.zero,
          ),
        );
      },
    );
  }
}
