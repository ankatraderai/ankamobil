/// Error Display Widget
///
/// Reusable widget for displaying user-friendly error messages
/// Task 26.3: User-friendly error messages
library;

import 'package:flutter/material.dart';
import '../utils/error_handler.dart';

/// Error display widget with retry capability
class ErrorDisplayWidget extends StatelessWidget {
  final dynamic error;
  final VoidCallback? onRetry;
  final String? customMessage;
  final bool showTechnicalDetails;

  const ErrorDisplayWidget({
    super.key,
    required this.error,
    this.onRetry,
    this.customMessage,
    this.showTechnicalDetails = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final classified = ErrorHandler.classify(error);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Error icon based on severity
            Icon(
              _getIconForSeverity(classified.severity),
              size: 64,
              color: _getColorForSeverity(classified.severity, theme),
            ),
            const SizedBox(height: 16),

            // User-friendly message
            Text(
              customMessage ?? classified.userMessage,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Error type badge
            Chip(
              label: Text(_getErrorTypeLabel(classified.type)),
              backgroundColor: _getColorForSeverity(classified.severity, theme)
                  .withValues(alpha: 0.1),
            ),

            // Technical details (debug mode)
            if (showTechnicalDetails) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Technical Details:',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      classified.technicalMessage,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Retry button
            if (classified.canRetry && onRetry != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
              if (classified.retryDelay != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Recommended wait: ${classified.retryDelay!.inSeconds}s',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getIconForSeverity(ErrorSeverity severity) {
    switch (severity) {
      case ErrorSeverity.low:
        return Icons.info_outline;
      case ErrorSeverity.medium:
        return Icons.warning_amber;
      case ErrorSeverity.high:
        return Icons.error_outline;
      case ErrorSeverity.critical:
        return Icons.dangerous;
    }
  }

  Color _getColorForSeverity(ErrorSeverity severity, ThemeData theme) {
    switch (severity) {
      case ErrorSeverity.low:
        return Colors.blue;
      case ErrorSeverity.medium:
        return Colors.orange;
      case ErrorSeverity.high:
        return Colors.red;
      case ErrorSeverity.critical:
        return Colors.red[900]!;
    }
  }

  String _getErrorTypeLabel(ErrorType type) {
    switch (type) {
      case ErrorType.network:
        return 'Network Error';
      case ErrorType.authentication:
        return 'Authentication Error';
      case ErrorType.validation:
        return 'Validation Error';
      case ErrorType.serverError:
        return 'Server Error';
      case ErrorType.timeout:
        return 'Timeout';
      case ErrorType.notFound:
        return 'Not Found';
      case ErrorType.rateLimit:
        return 'Rate Limit';
      case ErrorType.unknown:
        return 'Error';
    }
  }
}

/// Compact error display for inline use
class CompactErrorDisplay extends StatelessWidget {
  final dynamic error;
  final VoidCallback? onRetry;

  const CompactErrorDisplay({
    super.key,
    required this.error,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final classified = ErrorHandler.classify(error);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red[700], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              classified.userMessage,
              style: theme.textTheme.bodySmall,
            ),
          ),
          if (classified.canRetry && onRetry != null) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.refresh, size: 20),
              onPressed: onRetry,
              tooltip: 'Retry',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Snackbar helper for showing errors
class ErrorSnackBar {
  static void show(BuildContext context, dynamic error) {
    final classified = ErrorHandler.classify(error);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              _getIconForSeverity(classified.severity),
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(classified.userMessage),
            ),
          ],
        ),
        backgroundColor: _getColorForSeverity(classified.severity),
        duration: Duration(
          seconds: classified.severity == ErrorSeverity.critical ? 10 : 4,
        ),
        action: classified.canRetry
            ? SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: () {
                  // Retry action should be handled by caller
                },
              )
            : null,
      ),
    );
  }

  static IconData _getIconForSeverity(ErrorSeverity severity) {
    switch (severity) {
      case ErrorSeverity.low:
        return Icons.info;
      case ErrorSeverity.medium:
        return Icons.warning;
      case ErrorSeverity.high:
      case ErrorSeverity.critical:
        return Icons.error;
    }
  }

  static Color _getColorForSeverity(ErrorSeverity severity) {
    switch (severity) {
      case ErrorSeverity.low:
        return Colors.blue;
      case ErrorSeverity.medium:
        return Colors.orange;
      case ErrorSeverity.high:
        return Colors.red;
      case ErrorSeverity.critical:
        return Colors.red[900]!;
    }
  }
}
