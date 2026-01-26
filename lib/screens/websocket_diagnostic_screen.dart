/// WebSocket Diagnostic Screen
///
/// Provides UI for running WebSocket diagnostics and viewing results
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/websocket_diagnostic.dart';
import '../providers/services_provider.dart';
import '../config/environment.dart';

/// WebSocket Diagnostic Screen
class WebSocketDiagnosticScreen extends ConsumerStatefulWidget {
  const WebSocketDiagnosticScreen({super.key});

  @override
  ConsumerState<WebSocketDiagnosticScreen> createState() =>
      _WebSocketDiagnosticScreenState();
}

class _WebSocketDiagnosticScreenState
    extends ConsumerState<WebSocketDiagnosticScreen> {
  WebSocketDiagnosticResult? _result;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    // Run diagnostics automatically on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runDiagnostics();
    });
  }

  Future<void> _runDiagnostics() async {
    setState(() {
      _isRunning = true;
      _result = null;
    });

    try {
      final wsService = ref.read(websocketServiceProvider);
      final result = await WebSocketDiagnostic.runDiagnostics(
        wsService: wsService,
      );

      WebSocketDiagnostic.printReport(result);

      if (mounted) {
        setState(() {
          _result = result;
          _isRunning = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _result = WebSocketDiagnosticResult(
            success: false,
            message: 'Diagnostic failed: $e',
            details: {'error': e.toString()},
          );
          _isRunning = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WebSocket Diagnostics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isRunning ? null : _runDiagnostics,
            tooltip: 'Run Diagnostics',
          ),
        ],
      ),
      body: _isRunning
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Running diagnostics...'),
                ],
              ),
            )
          : _result == null
              ? const Center(child: Text('No diagnostics run yet'))
              : _buildResultView(),
    );
  }

  Widget _buildResultView() {
    if (_result == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Card
          Card(
            color: _result!.success ? Colors.green.shade50 : Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    _result!.success ? Icons.check_circle : Icons.error,
                    color: _result!.success ? Colors.green : Colors.red,
                    size: 48,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _result!.success ? 'PASSED' : 'FAILED',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: _result!.success ? Colors.green : Colors.red,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _result!.message,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Timestamp: ${_result!.timestamp.toLocal()}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Configuration Section
          _buildSection(
            'Configuration',
            Icons.settings,
            [
              _buildDetailRow(
                  'WebSocket URL', _result!.details['configured_url']),
              _buildDetailRow('Server IP', _result!.details['server_ip']),
              _buildDetailRow('Port', _result!.details['ws_port']),
              _buildDetailRow(
                  'HTTP Equivalent', _result!.details['http_equivalent']),
            ],
          ),

          const SizedBox(height: 16),

          // Service Status Section
          if (_result!.details['service_initialized'] != null)
            _buildSection(
              'Service Status',
              Icons.cloud,
              [
                _buildDetailRow(
                    'Initialized', _result!.details['service_initialized']),
                _buildDetailRow('Connected', _result!.details['is_connected']),
                _buildDetailRow('Available', _result!.details['is_available']),
                _buildDetailRow('State', _result!.details['connection_state']),
                if (_result!.details['disabled_reason'] != null)
                  _buildDetailRow(
                      'Disabled Reason', _result!.details['disabled_reason']),
              ],
            ),

          const SizedBox(height: 16),

          // Connection Test Section
          if (_result!.details['raw_connection_test'] != null)
            _buildSection(
              'Connection Test',
              Icons.network_check,
              [
                _buildDetailRow(
                  'Result',
                  _result!.details['raw_connection_test']['success'] == true
                      ? '✓ Success'
                      : '✗ Failed',
                ),
                if (_result!.details['raw_connection_test']['error'] != null)
                  _buildDetailRow('Error',
                      _result!.details['raw_connection_test']['error']),
                if (_result!.details['raw_connection_test']['message'] != null)
                  _buildDetailRow('Message',
                      _result!.details['raw_connection_test']['message']),
                if (_result!.details['raw_connection_test']['suggestion'] !=
                    null)
                  _buildSuggestionCard(
                      _result!.details['raw_connection_test']['suggestion']),
              ],
            ),

          const SizedBox(height: 16),

          // Issues Section
          if (_result!.details['issues'] != null &&
              (_result!.details['issues'] as List).isNotEmpty)
            _buildSection(
              'Issues Found',
              Icons.warning,
              [
                ...((_result!.details['issues'] as List).map((issue) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.error_outline,
                              color: Colors.orange, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              issue.toString(),
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ))),
              ],
            ),

          const SizedBox(height: 16),

          // Environment Info
          _buildSection(
            'Environment Info',
            Icons.info,
            [
              _buildDetailRow('Environment', Environment.environment),
              _buildDetailRow('Is Development', Environment.isDevelopment),
              _buildDetailRow('MCP Base URL', Environment.mcpBaseUrl),
            ],
          ),

          const SizedBox(height: 32),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _runDiagnostics,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Run Again'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _copyToClipboard,
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy Report'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? 'N/A',
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionCard(String suggestion) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: Colors.blue.shade700, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              suggestion,
              style: TextStyle(
                fontSize: 13,
                color: Colors.blue.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _copyToClipboard() {
    if (_result == null) return;

    final report = _result!.toString();
    Clipboard.setData(ClipboardData(text: report));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report copied to clipboard')),
    );
  }
}
