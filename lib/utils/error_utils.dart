/// Error utility functions
///
/// Provides helper functions for error handling and message extraction
library;

/// Extract user-friendly error message from error object
String getErrorMessage(dynamic error) {
  if (error == null) return 'Unknown error';

  if (error is Exception) {
    final message = error.toString();
    // Remove "Exception: " prefix if present
    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }
    return message;
  }

  return error.toString();
}

/// Check if error is a network error
bool isNetworkError(dynamic error) {
  final errorStr = error.toString().toLowerCase();
  return errorStr.contains('network') ||
      errorStr.contains('connection') ||
      errorStr.contains('socket') ||
      errorStr.contains('timeout');
}

/// Check if error is an authentication error
bool isAuthError(dynamic error) {
  final errorStr = error.toString().toLowerCase();
  return errorStr.contains('401') ||
      errorStr.contains('403') ||
      errorStr.contains('unauthorized') ||
      errorStr.contains('authentication');
}

/// Check if error is a server error
bool isServerError(dynamic error) {
  final errorStr = error.toString().toLowerCase();
  return errorStr.contains('500') ||
      errorStr.contains('502') ||
      errorStr.contains('503') ||
      errorStr.contains('504') ||
      errorStr.contains('server error');
}

/// Check if error is retryable
bool isRetryableError(dynamic error) {
  return isNetworkError(error) || isServerError(error);
}
