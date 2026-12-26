import 'package:flutter/material.dart';
import '../theme/app_semantic_colors.dart';

class LoadingWidget extends StatelessWidget {
  final String? message;
  final double size;
  final LoadingType type;

  const LoadingWidget({
    super.key,
    this.message,
    this.size = 50,
    this.type = LoadingType.circular,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: switch (type) {
              LoadingType.circular => CircularProgressIndicator(strokeWidth: 3),
              LoadingType.linear => const LinearProgressIndicator(),
            },
          ),
          if (message != null && message!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: semantic.brandText,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

enum LoadingType { circular, linear }
