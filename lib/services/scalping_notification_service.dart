/// Scalping Notification Service
///
/// Handles notifications for scalping bot events
library;

import 'package:flutter/material.dart';
import '../models/scalping_opportunity.dart';

/// Service for managing scalping notifications
class ScalpingNotificationService {
  static final ScalpingNotificationService _instance =
      ScalpingNotificationService._internal();

  factory ScalpingNotificationService() => _instance;

  ScalpingNotificationService._internal();

  /// Global key for accessing scaffold messenger
  GlobalKey<ScaffoldMessengerState>? _scaffoldMessengerKey;

  /// Set the scaffold messenger key
  void setScaffoldMessengerKey(GlobalKey<ScaffoldMessengerState> key) {
    _scaffoldMessengerKey = key;
  }

  /// Show a notification using SnackBar
  void _showSnackBar({
    required String message,
    required Color backgroundColor,
    IconData? icon,
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
  }) {
    final messenger = _scaffoldMessengerKey?.currentState;
    if (messenger == null) return;

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: duration,
        action: action,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Notify when an excellent opportunity is found (score >= 9)
  void notifyExcellentOpportunity(ScalpingOpportunity opportunity) {
    _showSnackBar(
      message:
          '🎯 Excellent opportunity! Score: ${opportunity.opportunityScore.toStringAsFixed(1)}',
      backgroundColor: Colors.green,
      icon: Icons.star,
      duration: const Duration(seconds: 6),
    );
  }

  /// Notify when a good opportunity is found (score >= 8)
  void notifyGoodOpportunity(ScalpingOpportunity opportunity) {
    _showSnackBar(
      message:
          '✨ Good opportunity! Score: ${opportunity.opportunityScore.toStringAsFixed(1)}',
      backgroundColor: Colors.blue,
      icon: Icons.thumb_up,
      duration: const Duration(seconds: 5),
    );
  }

  /// Notify when bot executes a trade
  void notifyTradeExecuted({
    required String symbol,
    required String direction,
    required double entryPrice,
  }) {
    _showSnackBar(
      message:
          '💰 Trade executed: ${direction.toUpperCase()} $symbol at \$${entryPrice.toStringAsFixed(2)}',
      backgroundColor: Colors.green,
      icon: Icons.check_circle,
      duration: const Duration(seconds: 5),
    );
  }

  /// Notify when bot starts
  void notifyBotStarted(String symbol) {
    _showSnackBar(
      message: '🤖 Scalping bot started for $symbol',
      backgroundColor: Colors.green,
      icon: Icons.play_arrow,
    );
  }

  /// Notify when bot stops
  void notifyBotStopped(String symbol) {
    _showSnackBar(
      message: '⏸️ Scalping bot stopped for $symbol',
      backgroundColor: Colors.orange,
      icon: Icons.stop,
    );
  }

  /// Notify when bot encounters an error
  void notifyBotError({
    required String symbol,
    required String error,
  }) {
    _showSnackBar(
      message: '❌ Bot error for $symbol: $error',
      backgroundColor: Colors.red,
      icon: Icons.error,
      duration: const Duration(seconds: 6),
    );
  }

  /// Notify when a trade hits target
  void notifyTargetHit({
    required String symbol,
    required double pnl,
  }) {
    _showSnackBar(
      message: '🎯 Target hit! $symbol P&L: +\$${pnl.toStringAsFixed(2)}',
      backgroundColor: Colors.green,
      icon: Icons.flag,
      duration: const Duration(seconds: 5),
    );
  }

  /// Notify when a trade hits stop loss
  void notifyStopLossHit({
    required String symbol,
    required double pnl,
  }) {
    _showSnackBar(
      message:
          '🛑 Stop loss hit: $symbol P&L: -\$${pnl.abs().toStringAsFixed(2)}',
      backgroundColor: Colors.red,
      icon: Icons.block,
      duration: const Duration(seconds: 5),
    );
  }

  /// Notify general success message
  void notifySuccess(String message) {
    _showSnackBar(
      message: message,
      backgroundColor: Colors.green,
      icon: Icons.check_circle,
    );
  }

  /// Notify general error message
  void notifyError(String message) {
    _showSnackBar(
      message: message,
      backgroundColor: Colors.red,
      icon: Icons.error,
      duration: const Duration(seconds: 5),
    );
  }

  /// Notify general info message
  void notifyInfo(String message) {
    _showSnackBar(
      message: message,
      backgroundColor: Colors.blue,
      icon: Icons.info,
    );
  }

  /// Notify general warning message
  void notifyWarning(String message) {
    _showSnackBar(
      message: message,
      backgroundColor: Colors.orange,
      icon: Icons.warning,
      duration: const Duration(seconds: 5),
    );
  }

  // TODO: Implement push notifications using flutter_local_notifications
  // when the package is added to dependencies
  /*
  Future<void> initializeNotifications() async {
    // Initialize flutter_local_notifications
    // Request permissions
    // Setup notification channels
  }

  Future<void> showPushNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    // Show local notification
  }
  */
}
