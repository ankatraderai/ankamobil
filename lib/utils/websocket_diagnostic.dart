/// WebSocket Diagnostic Tool
///
/// Provides detailed diagnostics for WebSocket connectivity issues
library;

import 'dart:async';
import 'dart:developer' as developer;
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config/environment.dart';
import '../services/websocket_service.dart';
import '../models/websocket_event.dart';

/// WebSocket diagnostic results
class WebSocketDiagnosticResult {
  final bool success;
  final String message;
  final Map<String, dynamic> details;
  final DateTime timestamp;

  WebSocketDiagnosticResult({
    required this.success,
    required this.message,
    required this.details,
  }) : timestamp = DateTime.now();

  @override
  String toString() {
    return '''
WebSocket Diagnostic Result
---------------------------
Success: $success
Message: $message
Timestamp: $timestamp
Details:
${details.entries.map((e) => '  ${e.key}: ${e.value}').join('\n')}
''';
  }
}

/// WebSocket Diagnostic Tool
class WebSocketDiagnostic {
  /// Run comprehensive WebSocket diagnostics
  static Future<WebSocketDiagnosticResult> runDiagnostics({
    WebSocketService? wsService,
  }) async {
    developer.log(
      '╔════════════════════════════════════════════════════════════════╗',
      name: 'WebSocketDiagnostic',
    );
    developer.log(
      '║ Starting WebSocket Diagnostics                                ║',
      name: 'WebSocketDiagnostic',
    );
    developer.log(
      '╚════════════════════════════════════════════════════════════════╝',
      name: 'WebSocketDiagnostic',
    );

    final details = <String, dynamic>{};
    final issues = <String>[];

    // Step 1: Check configuration
    developer.log('Step 1: Checking WebSocket configuration...',
        name: 'WebSocketDiagnostic');
    final wsUrl = Environment.wsBaseUrl;
    details['configured_url'] = wsUrl;
    details['server_ip'] = Environment.serverIp;
    details['ws_port'] = Environment.wsBaseUrl.split(':').last.split('/').first;
    developer.log('  WebSocket URL: $wsUrl', name: 'WebSocketDiagnostic');

    // Step 2: Check if WebSocket service is initialized
    developer.log('Step 2: Checking WebSocket service status...',
        name: 'WebSocketDiagnostic');
    if (wsService == null) {
      issues.add('WebSocket service not provided for diagnostics');
      developer.log('  ⚠️  WebSocket service not provided',
          name: 'WebSocketDiagnostic');
    } else {
      details['service_initialized'] = true;
      details['is_connected'] = wsService.isConnected;
      details['is_available'] = wsService.isWebSocketAvailable;
      details['connection_state'] = wsService.connectionState.displayName;
      details['disabled_reason'] = wsService.disabledReason;

      developer.log('  ✓ Service initialized', name: 'WebSocketDiagnostic');
      developer.log('  Connected: ${wsService.isConnected}',
          name: 'WebSocketDiagnostic');
      developer.log('  Available: ${wsService.isWebSocketAvailable}',
          name: 'WebSocketDiagnostic');
      developer.log('  State: ${wsService.connectionState.displayName}',
          name: 'WebSocketDiagnostic');

      if (!wsService.isWebSocketAvailable) {
        issues.add(
            'WebSocket unavailable: ${wsService.disabledReason ?? "Unknown reason"}');
        developer.log('  ⚠️  ${wsService.disabledReason}',
            name: 'WebSocketDiagnostic');
      }
    }

    // Step 3: Test raw WebSocket connection
    developer.log('Step 3: Testing raw WebSocket connection...',
        name: 'WebSocketDiagnostic');
    try {
      final testResult = await _testRawConnection(wsUrl);
      details['raw_connection_test'] = testResult;

      if (testResult['success'] == true) {
        developer.log('  ✓ Raw connection successful',
            name: 'WebSocketDiagnostic');
      } else {
        issues.add('Raw connection failed: ${testResult['error']}');
        developer.log('  ✗ Raw connection failed: ${testResult['error']}',
            name: 'WebSocketDiagnostic');
      }
    } catch (e) {
      issues.add('Raw connection test error: $e');
      developer.log('  ✗ Test error: $e', name: 'WebSocketDiagnostic');
      details['raw_connection_test'] = {
        'success': false,
        'error': e.toString()
      };
    }

    // Step 4: Network reachability check
    developer.log('Step 4: Checking network reachability...',
        name: 'WebSocketDiagnostic');
    final httpUrl = wsUrl
        .replaceFirst('ws://', 'http://')
        .replaceFirst('wss://', 'https://')
        .replaceFirst('/ws', '');
    details['http_equivalent'] = httpUrl;
    developer.log('  HTTP equivalent: $httpUrl', name: 'WebSocketDiagnostic');

    // Summary
    developer.log('', name: 'WebSocketDiagnostic');
    developer.log(
        '╔════════════════════════════════════════════════════════════════╗',
        name: 'WebSocketDiagnostic');
    developer.log(
        '║ Diagnostic Summary                                            ║',
        name: 'WebSocketDiagnostic');
    developer.log(
        '╠════════════════════════════════════════════════════════════════╣',
        name: 'WebSocketDiagnostic');

    if (issues.isEmpty) {
      developer.log(
          '║ ✓ All checks passed                                           ║',
          name: 'WebSocketDiagnostic');
      developer.log(
          '╚════════════════════════════════════════════════════════════════╝',
          name: 'WebSocketDiagnostic');
      return WebSocketDiagnosticResult(
        success: true,
        message: 'WebSocket diagnostics passed',
        details: details,
      );
    } else {
      developer.log(
          '║ ✗ Issues found:                                               ║',
          name: 'WebSocketDiagnostic');
      for (final issue in issues) {
        developer.log('║   - $issue', name: 'WebSocketDiagnostic');
      }
      developer.log(
          '╚════════════════════════════════════════════════════════════════╝',
          name: 'WebSocketDiagnostic');

      details['issues'] = issues;
      return WebSocketDiagnosticResult(
        success: false,
        message: 'WebSocket diagnostics found ${issues.length} issue(s)',
        details: details,
      );
    }
  }

  /// Test raw WebSocket connection
  static Future<Map<String, dynamic>> _testRawConnection(String url) async {
    try {
      developer.log('  Attempting connection to: $url',
          name: 'WebSocketDiagnostic');

      final channel = WebSocketChannel.connect(Uri.parse(url));

      // Wait for connection with timeout
      await channel.ready.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw TimeoutException('Connection timeout after 5 seconds');
        },
      );

      developer.log('  Connection established', name: 'WebSocketDiagnostic');

      // Close the test connection
      await channel.sink.close();

      return {
        'success': true,
        'message': 'Connection successful',
      };
    } on TimeoutException catch (e) {
      return {
        'success': false,
        'error': 'Timeout',
        'message': e.message ?? 'Connection timed out',
        'suggestion': 'Check if backend server is running and accessible',
      };
    } catch (e) {
      final errorStr = e.toString().toLowerCase();

      if (errorStr.contains('404') ||
          errorStr.contains('not upgraded to websocket')) {
        return {
          'success': false,
          'error': 'HTTP 404',
          'message': 'WebSocket endpoint not found',
          'suggestion':
              'Backend does not provide WebSocket endpoint. This is normal - app will use HTTP polling.',
        };
      }

      if (errorStr.contains('connection refused') ||
          errorStr.contains('failed to connect')) {
        return {
          'success': false,
          'error': 'Connection Refused',
          'message': 'Cannot connect to server',
          'suggestion':
              'Check if backend server is running at the configured address',
        };
      }

      if (errorStr.contains('network is unreachable') ||
          errorStr.contains('no route to host')) {
        return {
          'success': false,
          'error': 'Network Unreachable',
          'message': 'Cannot reach server network',
          'suggestion': 'Check network connectivity and server IP address',
        };
      }

      return {
        'success': false,
        'error': 'Unknown Error',
        'message': e.toString(),
        'suggestion': 'Check backend server logs for more information',
      };
    }
  }

  /// Print diagnostic report
  static void printReport(WebSocketDiagnosticResult result) {
    developer.log('', name: 'WebSocketDiagnostic');
    developer.log(
        '═══════════════════════════════════════════════════════════════',
        name: 'WebSocketDiagnostic');
    developer.log('WEBSOCKET DIAGNOSTIC REPORT', name: 'WebSocketDiagnostic');
    developer.log(
        '═══════════════════════════════════════════════════════════════',
        name: 'WebSocketDiagnostic');
    developer.log('', name: 'WebSocketDiagnostic');
    developer.log('Status: ${result.success ? "✓ PASS" : "✗ FAIL"}',
        name: 'WebSocketDiagnostic');
    developer.log('Message: ${result.message}', name: 'WebSocketDiagnostic');
    developer.log('Timestamp: ${result.timestamp}',
        name: 'WebSocketDiagnostic');
    developer.log('', name: 'WebSocketDiagnostic');
    developer.log('Details:', name: 'WebSocketDiagnostic');
    result.details.forEach((key, value) {
      developer.log('  $key: $value', name: 'WebSocketDiagnostic');
    });
    developer.log('', name: 'WebSocketDiagnostic');
    developer.log(
        '═══════════════════════════════════════════════════════════════',
        name: 'WebSocketDiagnostic');
  }
}
