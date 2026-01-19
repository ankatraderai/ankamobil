import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Widget that provides smooth transitions for data updates without showing loading indicators
///
/// This widget maintains the previous data state while new data is loading,
/// providing a seamless user experience without flickering loading indicators.
class SmoothDataWidget<T> extends StatefulWidget {
  final AsyncValue<T> asyncValue;
  final Widget Function(T data) dataBuilder;
  final Widget Function(Object error, StackTrace stackTrace)? errorBuilder;
  final Widget? initialLoadingWidget;
  final Duration transitionDuration;

  const SmoothDataWidget({
    super.key,
    required this.asyncValue,
    required this.dataBuilder,
    this.errorBuilder,
    this.initialLoadingWidget,
    this.transitionDuration = const Duration(milliseconds: 300),
  });

  @override
  State<SmoothDataWidget<T>> createState() => _SmoothDataWidgetState<T>();
}

class _SmoothDataWidgetState<T> extends State<SmoothDataWidget<T>>
    with SingleTickerProviderStateMixin {
  T? _lastValidData;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.transitionDuration,
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(SmoothDataWidget<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Check if we have new valid data
    widget.asyncValue.whenData((data) {
      if (_lastValidData != data) {
        _lastValidData = data;
        _animationController.forward(from: 0.7);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.asyncValue.when(
      data: (data) {
        _lastValidData = data;
        _animationController.forward();

        return FadeTransition(
          opacity: _fadeAnimation,
          child: widget.dataBuilder(data),
        );
      },
      loading: () {
        // If we have previous data, show it with slight opacity change
        if (_lastValidData != null) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: widget.dataBuilder(_lastValidData as T),
          );
        }

        // Only show loading widget on initial load
        return widget.initialLoadingWidget ??
            const Center(child: CircularProgressIndicator());
      },
      error: (error, stackTrace) {
        // If we have previous data and error builder is not provided,
        // show the last valid data with error indicator
        if (_lastValidData != null && widget.errorBuilder == null) {
          return Stack(
            children: [
              Opacity(
                opacity: 0.6,
                child: widget.dataBuilder(_lastValidData as T),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.warning,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          );
        }

        // Use custom error builder or default error display
        return widget.errorBuilder?.call(error, stackTrace) ??
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error, color: Colors.red),
                  const SizedBox(height: 8),
                  Text(
                    'Error: ${error.toString()}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
      },
    );
  }
}

/// Extension to easily use SmoothDataWidget with AsyncValue
extension AsyncValueSmoothExtension<T> on AsyncValue<T> {
  Widget smoothWhen({
    required Widget Function(T data) data,
    Widget Function(Object error, StackTrace stackTrace)? error,
    Widget? loading,
    Duration transitionDuration = const Duration(milliseconds: 300),
  }) {
    return SmoothDataWidget<T>(
      asyncValue: this,
      dataBuilder: data,
      errorBuilder: error,
      initialLoadingWidget: loading,
      transitionDuration: transitionDuration,
    );
  }
}
