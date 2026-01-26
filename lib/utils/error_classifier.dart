/// Error Classification Utility
///
/// Provides utilities to classify and handle errors from backend
library;

import 'dart:io';
import 'package:dio/dio.dart';
import '../exceptions/backend_exceptions.dart';
import '../exceptions/trading_api_exceptions.dart';

/// Error classifier for backend errors
class ErrorClassifier {
  /// Classify any error into a BackendException
  static BackendException classify(dynamic error, [StackTrace? stackTrace]) {
    // Already a BackendException
    if (error is BackendException) {
      return error;
    }

    // Dio exceptions
    if (error is DioException) {
      return _classifyDioException(error);
    }

    // Socket exceptions (network errors)
    if (error is SocketException) {
      return BackendConnectionException(
        'Cannot connect to server: ${error.message}',
        originalError: error,
        stackTrace: stackTrace,
      );
    }

    // Timeout exceptions
    if (error is TimeoutException) {
      return BackendTimeoutException(
        'Request timed out: ${error.message}',
        timeout: const Duration(seconds: 30),
        originalError: error,
        stackTrace: stackTrace,
      );
    }

    // Format exceptions (parsing errors)
    if (error is FormatException) {
      return ResponseParseException(
        'Failed to parse response: ${error.message}',
        originalError: error,
        stackTrace: stackTrace,
      );
    }

    // Trading API exceptions
    if (error is TradingApiException) {
      return _classifyTradingApiException(error, stackTrace);
    }

    // Unknown error
    return BackendException(
      'Unexpected error: ${error.toString()}',
      originalError: error,
      stackTrace: stackTrace,
    );
  }

  /// Classify Dio exception
  static BackendException _classifyDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return BackendTimeoutException(
          'Request timed out',
          timeout: const Duration(seconds: 30),
          originalError: error,
          stackTrace: error.stackTrace,
        );

      case DioExceptionType.connectionError:
        return BackendConnectionException(
          'Connection error: ${error.message}',
          originalError: error,
          stackTrace: error.stackTrace,
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode ?? 0;
        if (statusCode >= 500) {
          return ServerErrorException(
            'Server error: ${error.message}',
            statusCode: statusCode,
            originalError: error,
            stackTrace: error.stackTrace,
          );
        } else if (statusCode >= 400) {
          return ClientErrorException(
            'Client error: ${error.message}',
            statusCode: statusCode,
            originalError: error,
            stackTrace: error.stackTrace,
          );
        }
        return BackendException(
          'Bad response: ${error.message}',
          originalError: error,
          stackTrace: error.stackTrace,
        );

      case DioExceptionType.cancel:
        return BackendException(
          'Request cancelled',
          originalError: error,
          stackTrace: error.stackTrace,
        );

      case DioExceptionType.badCertificate:
        return BackendConnectionException(
          'SSL certificate error',
          originalError: error,
          stackTrace: error.stackTrace,
        );

      case DioExceptionType.unknown:
        return BackendException(
          'Unknown error: ${error.message}',
          originalError: error,
          stackTrace: error.stackTrace,
        );
    }
  }

  /// Classify Trading API exception
  static BackendException _classifyTradingApiException(
    TradingApiException error,
    StackTrace? stackTrace,
  ) {
    if (error is ServerException) {
      return ServerErrorException(
        error.message,
        statusCode: error.statusCode ?? 500,
        originalError: error,
        stackTrace: stackTrace,
      );
    }

    if (error is NetworkException) {
      return BackendConnectionException(
        error.message,
        originalError: error,
        stackTrace: stackTrace,
      );
    }

    if (error is TimeoutException) {
      return BackendTimeoutException(
        error.message,
        timeout: const Duration(seconds: 30),
        originalError: error,
        stackTrace: stackTrace,
      );
    }

    if (error.message.contains('validation')) {
      return BackendException(
        error.message,
        originalError: error,
        stackTrace: stackTrace,
      );
    }

    return BackendException(
      error.message,
      originalError: error,
      stackTrace: stackTrace,
    );
  }

  /// Get user-friendly error message
  static String getUserMessage(dynamic error) {
    final classified = classify(error);
    return classified.userMessage;
  }

  /// Check if error is retryable
  static bool isRetryable(dynamic error) {
    final classified = classify(error);
    return classified.isRetryable;
  }

  /// Get error category
  static ErrorCategory getCategory(dynamic error) {
    final classified = classify(error);
    return ClassifiedError.fromException(classified).category;
  }

  /// Get classified error with full details
  static ClassifiedError getClassifiedError(
    dynamic error, [
    StackTrace? stackTrace,
  ]) {
    final classified = classify(error, stackTrace);
    return ClassifiedError.fromException(classified, stackTrace);
  }
}
