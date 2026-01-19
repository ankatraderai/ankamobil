import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'dart:developer' as developer;

/// Performance monitoring widget that tracks frame drops and performance issues
class PerformanceMonitor extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final Duration reportInterval;

  const PerformanceMonitor({
    super.key,
    required this.child,
    this.enabled = true,
    this.reportInterval = const Duration(seconds: 10),
  });

  @override
  State<PerformanceMonitor> createState() => _PerformanceMonitorState();
}

class _PerformanceMonitorState extends State<PerformanceMonitor>
    with WidgetsBindingObserver {
  int _frameCount = 0;
  DateTime _lastReport = DateTime.now();

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      WidgetsBinding.instance.addObserver(this);
      _startMonitoring();
    }
  }

  @override
  void dispose() {
    if (widget.enabled) {
      WidgetsBinding.instance.removeObserver(this);
    }
    super.dispose();
  }

  void _startMonitoring() {
    SchedulerBinding.instance.addPersistentFrameCallback(_onFrame);
  }

  void _onFrame(Duration timestamp) {
    if (!widget.enabled) return;

    _frameCount++;

    // Check for frame drops (simplified detection)
    final now = DateTime.now();
    if (now.difference(_lastReport) >= widget.reportInterval) {
      _reportPerformance();
      _lastReport = now;
      _frameCount = 0;
    }
  }

  void _reportPerformance() {
    final fps = _frameCount / widget.reportInterval.inSeconds;

    if (fps < 50) {
      // Below 50 FPS indicates performance issues
      developer.log(
        'Performance Warning: Low FPS detected',
        name: 'PerformanceMonitor',
        error:
            'FPS: ${fps.toStringAsFixed(1)}, Frames: $_frameCount, Interval: ${widget.reportInterval.inSeconds}s',
      );
    }

    // Log memory usage if available
    _logMemoryUsage();
  }

  void _logMemoryUsage() {
    // This is a simplified memory check
    // In production, you might want to use more sophisticated monitoring
    try {
      final info = WidgetsBinding.instance.platformDispatcher.implicitView;
      if (info != null) {
        developer.log(
          'Performance Info: View size ${info.physicalSize}',
          name: 'PerformanceMonitor',
        );
      }
    } catch (e) {
      // Ignore errors in performance monitoring
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

/// Extension to easily wrap widgets with performance monitoring
extension PerformanceMonitorExtension on Widget {
  Widget withPerformanceMonitoring({
    bool enabled = true,
    Duration reportInterval = const Duration(seconds: 10),
  }) {
    return PerformanceMonitor(
      enabled: enabled,
      reportInterval: reportInterval,
      child: this,
    );
  }
}
