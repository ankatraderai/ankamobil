/// Backend Integration Exceptions
///
/// Custom exception classes for backend integration errors
library;

/// Base exception for all backend errors
class BackendException implements Exception {
  final String message;
  final dynamic originalError;
  final StackTrace? stackTrace;

  BackendException(
    this.message, {
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() => 'BackendException: $message';

  /// Get user-friendly error message
  String get userMessage => message;

  /// Check if error is retryable
  bool get isRetryable => false;
}

/// Exception for network connection errors
class BackendConnectionException extends BackendException {
  BackendConnectionException(
    super.message, {
    super.originalError,
    super.stackTrace,
  });

  @override
  String toString() => 'BackendConnectionException: $message';

  @override
  String get userMessage =>
      'No se puede conectar al servidor. Verifica tu conexión a internet.';

  @override
  bool get isRetryable => true;
}

/// Exception for timeout errors
class BackendTimeoutException extends BackendException {
  final Duration timeout;

  BackendTimeoutException(
    super.message, {
    required this.timeout,
    super.originalError,
    super.stackTrace,
  });

  @override
  String toString() => 'BackendTimeoutException: $message (timeout: $timeout)';

  @override
  String get userMessage =>
      'La operación tardó demasiado tiempo. Por favor, intenta de nuevo.';

  @override
  bool get isRetryable => true;
}

/// Exception for response parsing errors
class ResponseParseException extends BackendException {
  final String? rawResponse;
  final String? fieldName;

  ResponseParseException(
    super.message, {
    this.rawResponse,
    this.fieldName,
    super.originalError,
    super.stackTrace,
  });

  @override
  String toString() {
    final buffer = StringBuffer('ResponseParseException: $message');
    if (fieldName != null) {
      buffer.write(' (field: $fieldName)');
    }
    return buffer.toString();
  }

  @override
  String get userMessage =>
      'Error procesando datos del servidor. Por favor, intenta de nuevo.';

  @override
  bool get isRetryable => false;
}

/// Exception for server errors (5xx)
class ServerErrorException extends BackendException {
  final int statusCode;

  ServerErrorException(
    super.message, {
    required this.statusCode,
    super.originalError,
    super.stackTrace,
  });

  @override
  String toString() => 'ServerErrorException: $message (status: $statusCode)';

  @override
  String get userMessage =>
      'Error del servidor. Por favor, intenta de nuevo más tarde.';

  @override
  bool get isRetryable => true;
}

/// Exception for client errors (4xx)
class ClientErrorException extends BackendException {
  final int statusCode;

  ClientErrorException(
    super.message, {
    required this.statusCode,
    super.originalError,
    super.stackTrace,
  });

  @override
  String toString() => 'ClientErrorException: $message (status: $statusCode)';

  @override
  String get userMessage {
    switch (statusCode) {
      case 400:
        return 'Solicitud inválida. Verifica los datos ingresados.';
      case 401:
        return 'No autorizado. Por favor, inicia sesión nuevamente.';
      case 403:
        return 'Acceso denegado. No tienes permisos para esta operación.';
      case 404:
        return 'Recurso no encontrado.';
      case 429:
        return 'Demasiadas solicitudes. Por favor, espera un momento.';
      default:
        return 'Error en la solicitud. Por favor, intenta de nuevo.';
    }
  }

  @override
  bool get isRetryable => statusCode == 429; // Only retry rate limits
}

/// Exception for tool not found errors
class ToolNotFoundException extends BackendException {
  final String toolName;

  ToolNotFoundException(
    this.toolName, {
    super.originalError,
    super.stackTrace,
  }) : super('Tool not found: $toolName');

  @override
  String toString() => 'ToolNotFoundException: $toolName';

  @override
  String get userMessage =>
      'Herramienta "$toolName" no encontrada en el backend.';

  @override
  bool get isRetryable => false;
}

/// Exception for validation errors
class ValidationException extends BackendException {
  final Map<String, List<String>>? fieldErrors;

  ValidationException(
    super.message, {
    this.fieldErrors,
    super.originalError,
    super.stackTrace,
  });

  @override
  String toString() {
    final buffer = StringBuffer('ValidationException: $message');
    if (fieldErrors != null && fieldErrors!.isNotEmpty) {
      buffer.write('\nField errors:');
      fieldErrors!.forEach((field, errors) {
        buffer.write('\n  $field: ${errors.join(", ")}');
      });
    }
    return buffer.toString();
  }

  @override
  String get userMessage {
    if (fieldErrors != null && fieldErrors!.isNotEmpty) {
      final firstError = fieldErrors!.values.first.first;
      return firstError;
    }
    return message;
  }

  @override
  bool get isRetryable => false;
}

/// Error category for classification
enum ErrorCategory {
  network,
  timeout,
  serverError,
  clientError,
  parseError,
  validation,
  toolNotFound,
  unknown,
}

/// Classified error with category and metadata
class ClassifiedError {
  final ErrorCategory category;
  final String userMessage;
  final String technicalMessage;
  final bool isRetryable;
  final dynamic originalError;
  final StackTrace? stackTrace;

  ClassifiedError({
    required this.category,
    required this.userMessage,
    required this.technicalMessage,
    required this.isRetryable,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() {
    return 'ClassifiedError(category: $category, message: $technicalMessage)';
  }

  /// Create from exception
  factory ClassifiedError.fromException(dynamic error, [StackTrace? stack]) {
    if (error is BackendConnectionException) {
      return ClassifiedError(
        category: ErrorCategory.network,
        userMessage: error.userMessage,
        technicalMessage: error.message,
        isRetryable: error.isRetryable,
        originalError: error.originalError,
        stackTrace: stack ?? error.stackTrace,
      );
    }

    if (error is BackendTimeoutException) {
      return ClassifiedError(
        category: ErrorCategory.timeout,
        userMessage: error.userMessage,
        technicalMessage: error.message,
        isRetryable: error.isRetryable,
        originalError: error.originalError,
        stackTrace: stack ?? error.stackTrace,
      );
    }

    if (error is ServerErrorException) {
      return ClassifiedError(
        category: ErrorCategory.serverError,
        userMessage: error.userMessage,
        technicalMessage: error.message,
        isRetryable: error.isRetryable,
        originalError: error.originalError,
        stackTrace: stack ?? error.stackTrace,
      );
    }

    if (error is ClientErrorException) {
      return ClassifiedError(
        category: ErrorCategory.clientError,
        userMessage: error.userMessage,
        technicalMessage: error.message,
        isRetryable: error.isRetryable,
        originalError: error.originalError,
        stackTrace: stack ?? error.stackTrace,
      );
    }

    if (error is ResponseParseException) {
      return ClassifiedError(
        category: ErrorCategory.parseError,
        userMessage: error.userMessage,
        technicalMessage: error.message,
        isRetryable: error.isRetryable,
        originalError: error.originalError,
        stackTrace: stack ?? error.stackTrace,
      );
    }

    if (error is ValidationException) {
      return ClassifiedError(
        category: ErrorCategory.validation,
        userMessage: error.userMessage,
        technicalMessage: error.message,
        isRetryable: error.isRetryable,
        originalError: error.originalError,
        stackTrace: stack ?? error.stackTrace,
      );
    }

    if (error is ToolNotFoundException) {
      return ClassifiedError(
        category: ErrorCategory.toolNotFound,
        userMessage: error.userMessage,
        technicalMessage: error.message,
        isRetryable: error.isRetryable,
        originalError: error.originalError,
        stackTrace: stack ?? error.stackTrace,
      );
    }

    // Unknown error
    return ClassifiedError(
      category: ErrorCategory.unknown,
      userMessage: 'Ocurrió un error inesperado. Por favor, intenta de nuevo.',
      technicalMessage: error.toString(),
      isRetryable: false,
      originalError: error,
      stackTrace: stack,
    );
  }
}
