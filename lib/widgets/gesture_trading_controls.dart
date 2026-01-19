import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Gesture-based trading controls with swipe actions and robust overflow handling
class GestureTradingControls extends ConsumerStatefulWidget {
  final VoidCallback? onBuy;
  final VoidCallback? onSell;
  final VoidCallback? onClose;
  final VoidCallback? onAnalyze;
  final String? currentSymbol;
  final bool enabled;

  const GestureTradingControls({
    super.key,
    this.onBuy,
    this.onSell,
    this.onClose,
    this.onAnalyze,
    this.currentSymbol,
    this.enabled = true,
  });

  @override
  ConsumerState<GestureTradingControls> createState() =>
      _GestureTradingControlsState();
}

class _GestureTradingControlsState
    extends ConsumerState<GestureTradingControls> {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isSmall = width < 350;

        return Container(
          width: double.infinity,
          height: isSmall ? 80 : 100,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: EdgeInsets.all(isSmall ? 12 : 16),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .primaryContainer
                .withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.currentSymbol != null &&
                    widget.currentSymbol!.isNotEmpty) ...[
                  Text(
                    widget.currentSymbol!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  SizedBox(height: isSmall ? 4 : 8),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.swipe,
                      color: Theme.of(context).colorScheme.primary,
                      size: isSmall ? 18 : 20,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Desliza para operar',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
