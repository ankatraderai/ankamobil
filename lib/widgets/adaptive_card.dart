import 'package:flutter/material.dart';

/// Adaptive card that handles overflow intelligently with multi-line text support
class AdaptiveCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;
  final bool isHovered;

  const AdaptiveCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.onTap,
    this.isHovered = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isHovered
              ? color.withValues(alpha: 0.15)
              : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isHovered
                ? color.withValues(alpha: 0.5)
                : color.withValues(alpha: 0.3),
            width: isHovered ? 2 : 1,
          ),
          boxShadow: isHovered
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            // Determine if we have enough space for comfortable layout
            final isCompact = width < 120 || height < 60;
            final isVeryCompact = width < 100 || height < 50;

            if (isVeryCompact) {
              return _buildVeryCompactLayout(width, height);
            } else if (isCompact) {
              return _buildCompactLayout(width, height);
            } else {
              return _buildNormalLayout(width, height);
            }
          },
        ),
      ),
    );
  }

  Widget _buildVeryCompactLayout(double width, double height) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          color: color,
          size: (width * 0.3).clamp(16.0, 24.0),
        ),
        const SizedBox(height: 4),
        Flexible(
          child: Text(
            title,
            style: TextStyle(
              fontSize: (width * 0.12).clamp(10.0, 14.0),
              fontWeight: FontWeight.w600,
              color: color,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildCompactLayout(double width, double height) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with icon
        Row(
          children: [
            Icon(
              icon,
              color: color,
              size: (width * 0.2).clamp(18.0, 24.0),
            ),
            const Spacer(),
            if (isHovered)
              Icon(
                Icons.arrow_forward_ios,
                color: color,
                size: 12,
              ),
          ],
        ),

        const SizedBox(height: 6),

        // Text content with flexible space
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                flex: 2,
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: (width * 0.11).clamp(12.0, 16.0),
                    fontWeight: FontWeight.w600,
                    color: color,
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 2),
              Flexible(
                flex: 1,
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: (width * 0.08).clamp(10.0, 12.0),
                    color: color.withValues(alpha: 0.7),
                    height: 1.1,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNormalLayout(double width, double height) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with icon and arrow
        Row(
          children: [
            Icon(
              icon,
              color: color,
              size: (width * 0.15).clamp(20.0, 28.0),
            ),
            const Spacer(),
            if (isHovered)
              Icon(
                Icons.arrow_forward_ios,
                color: color,
                size: 14,
              ),
          ],
        ),

        SizedBox(height: (height * 0.08).clamp(4.0, 12.0)),

        // Text content with generous space
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title with multiple lines support
              Flexible(
                flex: 3,
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: (width * 0.10).clamp(14.0, 18.0),
                      fontWeight: FontWeight.w600,
                      color: color,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),

              SizedBox(height: (height * 0.04).clamp(2.0, 6.0)),

              // Subtitle with multiple lines support
              Flexible(
                flex: 2,
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: (width * 0.08).clamp(11.0, 14.0),
                      color: color.withValues(alpha: 0.7),
                      height: 1.1,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Adaptive metric card with intelligent overflow handling
class AdaptiveMetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String? change;
  final Color? changeColor;
  final bool isLoading;

  const AdaptiveMetricCard({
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
      child: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            // Determine layout based on available space
            final isCompact = width < 140 || height < 80;

            if (isCompact) {
              return _buildCompactMetricLayout(
                width,
                height,
                theme,
                colorScheme,
              );
            } else {
              return _buildNormalMetricLayout(
                width,
                height,
                theme,
                colorScheme,
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildCompactMetricLayout(
    double width,
    double height,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Row(
          children: [
            Icon(
              icon,
              size: (width * 0.15).clamp(16.0, 22.0),
              color: colorScheme.primary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: (width * 0.09).clamp(10.0, 14.0),
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),

        const SizedBox(height: 6),

        // Value section
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                const Center(
                  child: SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                  ),
                )
              else ...[
                Flexible(
                  flex: 2,
                  child: SizedBox(
                    width: double.infinity,
                    child: Text(
                      value,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                        fontSize: (width * 0.12).clamp(14.0, 18.0),
                        height: 1.1,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (change != null) ...[
                  const SizedBox(height: 2),
                  Flexible(
                    flex: 1,
                    child: Text(
                      change!,
                      style: TextStyle(
                        color: changeColor ?? colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                        fontSize: (width * 0.08).clamp(9.0, 12.0),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNormalMetricLayout(
    double width,
    double height,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row with icon and title
        Row(
          children: [
            Icon(
              icon,
              size: (width * 0.12).clamp(18.0, 26.0),
              color: colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: (width * 0.08).clamp(12.0, 16.0),
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),

        SizedBox(height: (height * 0.08).clamp(6.0, 12.0)),

        // Value section with generous space
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                const Center(
                  child: CircularProgressIndicator.adaptive(),
                )
              else ...[
                // Main value
                Flexible(
                  flex: 3,
                  child: SizedBox(
                    width: double.infinity,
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
                      child: Text(
                        value,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                          fontSize: (width * 0.11).clamp(16.0, 22.0),
                          height: 1.1,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),

                // Change indicator
                if (change != null) ...[
                  SizedBox(height: (height * 0.04).clamp(2.0, 6.0)),
                  Flexible(
                    flex: 1,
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
                      child: Text(
                        change!,
                        style: TextStyle(
                          color: changeColor ?? colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                          fontSize: (width * 0.07).clamp(10.0, 14.0),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
