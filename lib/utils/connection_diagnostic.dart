/// Connection Diagnostic Tool
///
/// Provides tools to diagnose and test backend MCP connectivity
library;

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import '../services/mcp_service.dart';
import '../services/websocket_service.dart';
import '../models/websocket_event.dart';

/// Diagnostic tool for testing MCP backend connectivity
class ConnectionDiagnostic {
  final MCPService _mcpService;
  final WebSocketService? _wsService;

  ConnectionDiagnostic(this._mcpService, [this._wsService]);

  /// Test WebSocket availability
  ///
  /// Checks if WebSocket endpoint is available on the backend.
  /// Returns diagnostic result with WebSocket status and connection mode.
  Future<DiagnosticResult> testWebSocketAvailability() async {
    developer.log(
      '=== Testing WebSocket Availability ===',
      name: 'ConnectionDiagnostic',
    );

    if (_wsService == null) {
      developer.log(
        'WebSocket service not provided',
        name: 'ConnectionDiagnostic',
      );
      return DiagnosticResult.warning(
        'WebSocket service not initialized',
        details: {
          'status': 'not_initialized',
          'suggestion': 'WebSocket service may not be configured',
        },
      );
    }

    try {
      final isAvailable = _wsService!.isWebSocketAvailable;
      final disabledReason = _wsService!.disabledReason;
      final connectionState = _wsService!.connectionState;

      developer.log(
        'WebSocket Status: ${isAvailable ? "Available" : "Unavailable"}',
        name: 'ConnectionDiagnostic',
      );

      if (!isAvailable) {
        developer.log(
          'WebSocket disabled: $disabledReason',
          name: 'ConnectionDiagnostic',
        );
        return DiagnosticResult.warning(
          'WebSocket endpoint not available - Using HTTP polling',
          details: {
            'status': 'unavailable',
            'reason': disabledReason ?? 'Unknown',
            'connection_state': connectionState.displayName,
            'fallback_mode': 'HTTP Polling',
            'suggestion':
                'This is normal if backend does not support WebSocket. App will use HTTP polling for updates.',
          },
        );
      }

      final isConnected = _wsService!.isConnected;
      developer.log(
        'WebSocket Connected: $isConnected',
        name: 'ConnectionDiagnostic',
      );

      return DiagnosticResult.success(
        'WebSocket available and ${isConnected ? "connected" : "ready"}',
        details: {
          'status': 'available',
          'connected': isConnected,
          'connection_state': connectionState.displayName,
          'mode': 'Real-time WebSocket',
        },
      );
    } catch (e, stack) {
      developer.log(
        'WebSocket availability test FAILED: $e',
        name: 'ConnectionDiagnostic',
        error: e,
        stackTrace: stack,
      );
      return DiagnosticResult.failure(
        'Failed to check WebSocket availability',
        details: {
          'error_type': e.runtimeType.toString(),
          'error': e.toString(),
          'stack': stack.toString(),
        },
      );
    }
  }

  /// Test basic connectivity to MCP backend
  Future<DiagnosticResult> testConnection() async {
    developer.log(
      '=== Starting Connection Test ===',
      name: 'ConnectionDiagnostic',
    );

    try {
      final startTime = DateTime.now();

      // Test 1: Can we reach the server?
      developer.log(
        'Test 1: Attempting to reach MCP backend...',
        name: 'ConnectionDiagnostic',
      );

      final response = await _mcpService.callTool(
        toolName: 'tools/list',
        arguments: {},
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Connection timed out after 10 seconds');
        },
      );

      final endTime = DateTime.now();
      final latency = endTime.difference(startTime);

      developer.log(
        'Test 1: SUCCESS - Server responded in ${latency.inMilliseconds}ms',
        name: 'ConnectionDiagnostic',
      );

      // Test 2: Do we get the expected tools?
      developer.log(
        'Test 2: Checking for tools in response...',
        name: 'ConnectionDiagnostic',
      );

      final tools = response['tools'] as List?;
      if (tools == null || tools.isEmpty) {
        developer.log(
          'Test 2: FAILURE - No tools found in response',
          name: 'ConnectionDiagnostic',
        );
        return DiagnosticResult.failure(
          'Backend responded but no tools found',
          details: {
            'response': response,
            'latency_ms': latency.inMilliseconds,
          },
        );
      }

      developer.log(
        'Test 2: SUCCESS - Found ${tools.length} tools',
        name: 'ConnectionDiagnostic',
      );

      // Test 3: Are all expected tools present?
      developer.log(
        'Test 3: Verifying expected tools are present...',
        name: 'ConnectionDiagnostic',
      );

      final expectedTools = _getExpectedTools();
      final toolNames = tools.map((t) => t['name'] as String).toList();
      final missingTools = <String>[];

      for (final tool in expectedTools) {
        if (!toolNames.contains(tool)) {
          missingTools.add(tool);
        }
      }

      if (missingTools.isNotEmpty) {
        developer.log(
          'Test 3: WARNING - ${missingTools.length} tools are missing',
          name: 'ConnectionDiagnostic',
        );
        return DiagnosticResult.warning(
          'Some expected tools are missing from backend',
          details: {
            'missing_tools': missingTools,
            'total_tools': tools.length,
            'expected_tools': expectedTools.length,
            'latency_ms': latency.inMilliseconds,
          },
        );
      }

      developer.log(
        'Test 3: SUCCESS - All expected tools are present',
        name: 'ConnectionDiagnostic',
      );

      return DiagnosticResult.success(
        'Connection successful - All systems operational',
        details: {
          'latency_ms': latency.inMilliseconds,
          'tools_count': tools.length,
          'expected_tools_count': expectedTools.length,
          'all_tools_present': true,
        },
      );
    } on TimeoutException catch (e) {
      developer.log(
        'Connection test FAILED: Timeout',
        name: 'ConnectionDiagnostic',
        error: e,
      );
      return DiagnosticResult.failure(
        'Connection timed out - Server not responding',
        details: {
          'error_type': 'timeout',
          'error': e.toString(),
          'suggestion': 'Check if backend server is running and accessible',
        },
      );
    } catch (e, stack) {
      developer.log(
        'Connection test FAILED: $e',
        name: 'ConnectionDiagnostic',
        error: e,
        stackTrace: stack,
      );
      return DiagnosticResult.failure(
        'Connection failed: ${_getErrorMessage(e)}',
        details: {
          'error_type': e.runtimeType.toString(),
          'error': e.toString(),
          'stack': stack.toString(),
          'suggestion': _getSuggestion(e),
        },
      );
    }
  }

  /// Test a specific tool call
  Future<DiagnosticResult> testToolCall(
    String toolName,
    Map<String, dynamic> arguments,
  ) async {
    developer.log(
      '=== Testing Tool: $toolName ===',
      name: 'ConnectionDiagnostic',
    );
    developer.log(
      'Arguments: ${jsonEncode(arguments)}',
      name: 'ConnectionDiagnostic',
    );

    try {
      final startTime = DateTime.now();

      final response = await _mcpService
          .callTool(
        toolName: toolName,
        arguments: arguments,
      )
          .timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Tool call timed out after 30 seconds');
        },
      );

      final endTime = DateTime.now();
      final latency = endTime.difference(startTime);

      developer.log(
        'Tool call SUCCESS - Response received in ${latency.inMilliseconds}ms',
        name: 'ConnectionDiagnostic',
      );
      developer.log(
        'Response: ${jsonEncode(response)}',
        name: 'ConnectionDiagnostic',
      );

      // Validate response structure
      final validation = _validateToolResponse(toolName, response);
      if (!validation.isValid) {
        developer.log(
          'Response validation WARNING: ${validation.message}',
          name: 'ConnectionDiagnostic',
        );
        return DiagnosticResult.warning(
          'Tool call succeeded but response validation failed',
          details: {
            'tool': toolName,
            'latency_ms': latency.inMilliseconds,
            'response': response,
            'validation_message': validation.message,
            'validation_issues': validation.issues,
          },
        );
      }

      return DiagnosticResult.success(
        'Tool call successful',
        details: {
          'tool': toolName,
          'latency_ms': latency.inMilliseconds,
          'response_size': jsonEncode(response).length,
          'response': response,
        },
      );
    } on TimeoutException catch (e) {
      developer.log(
        'Tool call FAILED: Timeout',
        name: 'ConnectionDiagnostic',
        error: e,
      );
      return DiagnosticResult.failure(
        'Tool call timed out',
        details: {
          'tool': toolName,
          'arguments': arguments,
          'error_type': 'timeout',
          'error': e.toString(),
          'suggestion':
              'Tool may be taking too long to process. Try with simpler parameters.',
        },
      );
    } catch (e, stack) {
      developer.log(
        'Tool call FAILED: $e',
        name: 'ConnectionDiagnostic',
        error: e,
        stackTrace: stack,
      );
      return DiagnosticResult.failure(
        'Tool call failed: ${_getErrorMessage(e)}',
        details: {
          'tool': toolName,
          'arguments': arguments,
          'error_type': e.runtimeType.toString(),
          'error': e.toString(),
          'stack': stack.toString(),
          'suggestion': _getSuggestion(e),
        },
      );
    }
  }

  /// Get list of expected critical tools
  List<String> _getExpectedTools() {
    return [
      'get_portfolio',
      'get_advanced_portfolio_metrics',
      'get_funding_rate',
      'detect_patterns',
      'analyze_scalping_opportunity',
    ];
  }

  /// Validate tool response structure
  ResponseValidation _validateToolResponse(
    String toolName,
    Map<String, dynamic> response,
  ) {
    switch (toolName) {
      case 'get_advanced_portfolio_metrics':
        return _validateAdvancedMetricsResponse(response);
      case 'get_funding_rate':
        return _validateFundingRateResponse(response);
      default:
        if (response.isEmpty) {
          return ResponseValidation.invalid(
            'Response is empty',
            issues: ['Empty response object'],
          );
        }
        return ResponseValidation.valid();
    }
  }

  ResponseValidation _validateAdvancedMetricsResponse(
    Map<String, dynamic> response,
  ) {
    final requiredFields = [
      'sharpe_ratio',
      'win_rate',
      'profit_factor',
    ];

    final issues = <String>[];
    for (final field in requiredFields) {
      if (!response.containsKey(field)) {
        issues.add('Missing required field: $field');
      }
    }

    if (issues.isNotEmpty) {
      return ResponseValidation.invalid(
        'Response missing required fields',
        issues: issues,
      );
    }

    return ResponseValidation.valid();
  }

  ResponseValidation _validateFundingRateResponse(
    Map<String, dynamic> response,
  ) {
    final requiredFields = ['symbol', 'current_rate'];

    final issues = <String>[];
    for (final field in requiredFields) {
      if (!response.containsKey(field)) {
        issues.add('Missing required field: $field');
      }
    }

    if (issues.isNotEmpty) {
      return ResponseValidation.invalid(
        'Response missing required fields',
        issues: issues,
      );
    }

    return ResponseValidation.valid();
  }

  String _getErrorMessage(dynamic error) {
    final errorStr = error.toString();
    if (errorStr.contains('SocketException')) {
      return 'Cannot connect to server';
    }
    if (errorStr.contains('TimeoutException')) {
      return 'Request timed out';
    }
    return errorStr;
  }

  String _getSuggestion(dynamic error) {
    final errorStr = error.toString();
    if (errorStr.contains('SocketException')) {
      return 'Check if backend server is running at the configured URL';
    }
    if (errorStr.contains('TimeoutException')) {
      return 'Check network connection and server responsiveness';
    }
    return 'Check backend server logs for more information';
  }
}

/// Result of a diagnostic test
class DiagnosticResult {
  final bool success;
  final String message;
  final Map<String, dynamic> details;
  final DiagnosticSeverity severity;
  final DateTime timestamp;

  DiagnosticResult._({
    required this.success,
    required this.message,
    required this.details,
    required this.severity,
  }) : timestamp = DateTime.now();

  factory DiagnosticResult.success(
    String message, {
    required Map<String, dynamic> details,
  }) {
    return DiagnosticResult._(
      success: true,
      message: message,
      details: details,
      severity: DiagnosticSeverity.success,
    );
  }

  factory DiagnosticResult.warning(
    String message, {
    required Map<String, dynamic> details,
  }) {
    return DiagnosticResult._(
      success: true,
      message: message,
      details: details,
      severity: DiagnosticSeverity.warning,
    );
  }

  factory DiagnosticResult.failure(
    String message, {
    required Map<String, dynamic> details,
  }) {
    return DiagnosticResult._(
      success: false,
      message: message,
      details: details,
      severity: DiagnosticSeverity.error,
    );
  }

  String get detailsJson => jsonEncode(details);
}

enum DiagnosticSeverity {
  success,
  warning,
  error,
}

class ResponseValidation {
  final bool isValid;
  final String message;
  final List<String> issues;

  ResponseValidation._({
    required this.isValid,
    required this.message,
    required this.issues,
  });

  factory ResponseValidation.valid() {
    return ResponseValidation._(
      isValid: true,
      message: 'Response is valid',
      issues: [],
    );
  }

  factory ResponseValidation.invalid(
    String message, {
    required List<String> issues,
  }) {
    return ResponseValidation._(
      isValid: false,
      message: message,
      issues: issues,
    );
  }
}
