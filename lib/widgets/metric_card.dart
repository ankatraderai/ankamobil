import 'package:flutter/material.dart';

/// Reusable widget for displaying a metric with icon, title, value, and change
class MetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? change;
  final Color? changeColor;
  final bool isLoading;

  const MetricCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.change,
    this.changeColor,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 2,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Responsive sizing based on available space
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;

          // Calculate responsive sizes with better readability
          final iconSize = (width * 0.15).clamp(18.0, 26.0);
          final titleFontSize = (width * 0.10).clamp(12.0, 16.0);
          final valueFontSize = (width * 0.15).clamp(16.0, 22.0);
          final changeFontSize = (width * 0.09).clamp(10.0, 14.0);
          final padding = (width * 0.08).clamp(10.0, 16.0);
          final spacing = (height * 0.06).clamp(4.0, 10.0);

          return Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with icon and title
                Row(
                  children: [
                    Icon(
                      icon,
                      size: iconSize,
                      color: colorScheme.primary,
                    ),
                    SizedBox(width: spacing),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          title,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: titleFontSize,
                            height: 1.0,
                          ),
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: spacing),

                // Value section - takes most of the available space
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isLoading)
                        Center(
                          child: SizedBox(
                            height: iconSize,
                            width: iconSize,
                            child: const CircularProgressIndicator.adaptive(
                              strokeWidth: 2,
                            ),
                          ),
                        )
                      else ...[
                        // Main value with responsive sizing
                        Expanded(
                          flex: 2,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOut,
                              builder: (context, animValue, child) {
                                return Opacity(
                                  opacity: animValue,
                                  child: Transform.translate(
                                    offset: Offset(0, 5 * (1 - animValue)),
                                    child: child,
                                  ),
                                );
                              },
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  value,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSurface,
                                    fontSize: valueFontSize,
                                    height: 1.1,
                                  ),
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Change indicator if available
                        if (change != null)
                          Expanded(
                            flex: 1,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.0, end: 1.0),
                                duration: const Duration(milliseconds: 600),
                                curve: Curves.easeOut,
                                builder: (context, animValue, child) {
                                  return Opacity(
                                    opacity: animValue,
                                    child: child,
                                  );
                                },
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    change!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: changeColor ??
                                          colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                      fontSize: changeFontSize,
                                      height: 1.0,
                                    ),
                                    maxLines: 1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
