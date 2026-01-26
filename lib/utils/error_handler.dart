/// Error Handler Utility
///
/// Provides error classification, user-friendly messages, and retry logic
/// Task 26: Enhanced Error Handling
library;

import 'dart:async';
import 'dart:io';

/// Error classification types
enum ErrorType {
  network,
  authentication,
  validation,
  serverError,
  timeout,
  notFound,
  rateLimit,
  unknown,
}

/// Error severity levels
enum ErrorSeverity {
  low, // Can be ignored or retried silently
  medium, // Should show user notification
  high, // Requires user action
  critical, // Blocks functionality
}

/// Classified error with user-friendly information
class ClassifiedError {
  final ErrorType type;
  final ErrorSeverity severity;
  final String userMessage;
  final String technicalMessage;
  final bool canRetry;
  final Duration? retryDelay;

  const ClassifiedError({
    required this.type,
    required this.severity,
    required this.userMessage,
    required this.technicalMessage,
    this.canRetry = false,
    this.retryDelay,
  });
}

/// Error Handler with classification and retry logic
class ErrorHandler {
  /// Classify an error and provide user-friendly information
  static ClassifiedError classify(dynamic error) {
    // Network errors
    if (error is SocketException) {
      return const ClassifiedError(
        type: ErrorType.network,
        severity: ErrorSeverity.high,
        userMessage: 'No internet connection. Please check your network.',
        technicalMessage: 'SocketException: Network unreachable',
        canRetry: true,
        retryDelay: Duration(seconds: 3),
      );
    }

    if (error is TimeoutException) {
      return const ClassifiedError(
        type: ErrorType.timeout,
        severity: ErrorSeverity.medium,
        userMessage: 'Request timed out. Please try again.',
        technicalMessage: 'TimeoutException: Request exceeded time limit',
        canRetry: true,
        retryDelay: Duration(seconds: 2),
      );
    }

    // HTTP errors
    if (error is HttpException) {
      return ClassifiedError(
        type: ErrorType.serverError,
        severity: ErrorSeverity.high,
        userMessage: 'Server error. Please try again later.',
        technicalMessage: 'HttpException: ${error.message}',
        canRetry: true,
        retryDelay: const Duration(seconds: 5),
      );
    }

    // String error messages (from API responses)
    if (error is String) {
      if (error.toLowerCase().contains('unauthorized') ||
          error.toLowerCase().contains('authentication')) {
        return ClassifiedError(
          type: ErrorType.authentication,
          severity: ErrorSeverity.critical,
          userMessage: 'Authentication failed. Please log in again.',
          technicalMessage: error,
          canRetry: false,
        );
      }

      if (error.toLowerCase().contains('not found')) {
        return ClassifiedError(
          type: ErrorType.notFound,
          severity: ErrorSeverity.medium,
          userMessage: 'Resource not found.',
          technicalMessage: error,
          canRetry: false,
        );
      }

      if (error.toLowerCase().contains('rate limit')) {
        return ClassifiedError(
          type: ErrorType.rateLimit,
          severity: ErrorSeverity.medium,
          userMessage: 'Too many requests. Please wait a moment.',
          technicalMessage: error,
          canRetry: true,
          retryDelay: const Duration(seconds: 10),
        );
      }

      if (error.toLowerCase().contains('validation') ||
          error.toLowerCase().contains('invalid')) {
        return ClassifiedError(
          type: ErrorType.validation,
          severity: ErrorSeverity.medium,
          userMessage: 'Invalid input. Please check your data.',
          technicalMessage: error,
          canRetry: false,
        );
      }
    }

    // Generic error
    return ClassifiedError(
      type: ErrorType.unknown,
      severity: ErrorSeverity.medium,
      userMessage: 'An unexpected error occurred. Please try again.',
      technicalMessage: error.toString(),
      canRetry: true,
      retryDelay: const Duration(seconds: 2),
    );
  }

  /// Execute a function with retry logic and exponential backoff
  /// Task 26.2: Retry logic with exponential backoff
  static Future<T> withRetry<T>({
    required Future<T> Function() operation,
    int maxAttempts = 3,
    Duration initialDelay = const Duration(seconds: 1),
    double backoffMultiplier = 2.0,
    bool Function(dynamic error)? shouldRetry,
  }) async {
    int attempt = 0;
    Duration currentDelay = initialDelay;

    while (true) {
      attempt++;

      try {
        return await operation();
      } catch (error) {
        // Check if we should retry
        final classified = classify(error);
        final canRetry = shouldRetry?.call(error) ?? classified.canRetry;

        if (attempt >= maxAttempts || !canRetry) {
          rethrow;
        }

        // Wait before retrying with exponential backoff
        await Future.delayed(currentDelay);
        currentDelay = Duration(
          milliseconds:
              (currentDelay.inMilliseconds * backoffMultiplier).round(),
        );
      }
    }
  }

  /// Get user-friendly error message
  static String getUserMessage(dynamic error) {
    return classify(error).userMessage;
  }

  /// Check if error can be retried
  static bool canRetry(dynamic error) {
    return classify(error).canRetry;
  }

  /// Get recommended retry delay
  static Duration? getRetryDelay(dynamic error) {
    return classify(error).retryDelay;
  }
}
