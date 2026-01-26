/// Backend Integration Test Screen
///
/// Interactive screen for testing backend MCP integration
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import '../utils/connection_diagnostic.dart';
import '../providers/services_provider.dart';

/// Screen for testing backend integration
class BackendIntegrationTestScreen extends ConsumerStatefulWidget {
  const BackendIntegrationTestScreen({super.key});

  @override
  ConsumerState<BackendIntegrationTestScreen> createState() =>
      _BackendIntegrationTestScreenState();
}

class _BackendIntegrationTestScreenState
    extends ConsumerState<BackendIntegrationTestScreen> {
  final List<TestResult> _testResults = [];
  bool _isRunning = false;
  int _completedTests = 0;
  final int _totalTests = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backend Integration Tests'),
        actions: [
          if (!_isRunning)
            IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: _runAllTests,
              tooltip: 'Run All Tests',
            ),
          if (_isRunning)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _testResults.isEmpty
                ? null
                : () {
                    setState(() {
                      _testResults.clear();
                      _completedTests = 0;
                    });
                  },
            tooltip: 'Clear Results',
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isRunning)
            LinearProgressIndicator(
              value: _completedTests / _totalTests,
            ),
          if (_testResults.isEmpty && !_isRunning)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.science_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No tests run yet',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the play button to run integration tests',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[500],
                          ),
                    ),
                  ],
                ),
              ),
            ),
          if (_testResults.isNotEmpty)
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _testResults.length,
                itemBuilder: (context, index) {
                  final testResult = _testResults[index];
                  return _buildTestResultCard(testResult);
                },
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _runAllTests() async {
    setState(() {
      _isRunning = true;
      _testResults.clear();
      _completedTests = 0;
    });

    final diagnostic = ConnectionDiagnostic(ref.read(mcpServiceProvider));

    // Test 1: Basic connection
    await _runTest(
      'Connection Test',
      'Testing basic connectivity to MCP backend',
      () => diagnostic.testConnection(),
    );

    // Test 2: Advanced Portfolio Metrics
    await _runTest(
      'Advanced Portfolio Metrics',
      'Testing get_advanced_portfolio_metrics tool',
      () => diagnostic.testToolCall(
        'get_advanced_portfolio_metrics',
        {'exchange': 'kucoin', 'period_days': 30},
      ),
    );

    // Test 3: Funding Rate
    await _runTest(
      'Funding Rate',
      'Testing get_funding_rate tool',
      () => diagnostic.testToolCall(
        'get_funding_rate',
        {'exchange': 'kucoin', 'pair': 'BTC-USDT'},
      ),
    );

    // Test 4: Pattern Detection
    await _runTest(
      'Pattern Detection',
      'Testing detect_patterns tool',
      () => diagnostic.testToolCall(
        'detect_patterns',
        {
          'exchange': 'kucoin',
          'pair': 'BTC-USDT',
          'timeframe': '1h',
        },
      ),
    );

    // Test 5: Scalping Opportunity
    await _runTest(
      'Scalping Opportunity',
      'Testing analyze_scalping_opportunity tool',
      () => diagnostic.testToolCall(
        'analyze_scalping_opportunity',
        {
          'exchange': 'kucoin',
          'pair': 'BTC-USDT',
          'timeframe': '1m',
        },
      ),
    );

    setState(() {
      _isRunning = false;
    });

    // Show summary
    _showTestSummary();
  }

  Future<void> _runTest(
    String name,
    String description,
    Future<DiagnosticResult> Function() testFunction,
  ) async {
    final result = await testFunction();

    setState(() {
      _testResults.add(TestResult(
        name: name,
        description: description,
        timestamp: DateTime.now(),
        result: result,
      ));
      _completedTests++;
    });
  }

  void _showTestSummary() {
    final passed = _testResults.where((r) => r.result.success).length;
    final failed = _testResults.length - passed;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test Summary'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total Tests: ${_testResults.length}'),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 20),
                const SizedBox(width: 8),
                Text('Passed: $passed'),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.error, color: Colors.red, size: 20),
                const SizedBox(width: 8),
                Text('Failed: $failed'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildTestResultCard(TestResult testResult) {
    final result = testResult.result;
    final color = result.success ? Colors.green : Colors.red;
    final icon = result.success ? Icons.check_circle : Icons.error;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(
          testResult.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              testResult.description,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              result.message,
              style: TextStyle(
                fontSize: 13,
                color: result.success ? Colors.green[700] : Colors.red[700],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTimestamp(testResult.timestamp),
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.grey[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Details',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: SelectableText(
                    _formatJson(result.details),
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:'
        '${timestamp.minute.toString().padLeft(2, '0')}:'
        '${timestamp.second.toString().padLeft(2, '0')}';
  }

  String _formatJson(Map<String, dynamic> json) {
    try {
      const encoder = JsonEncoder.withIndent('  ');
      return encoder.convert(json);
    } catch (e) {
      return json.toString();
    }
  }
}

/// Test result model
class TestResult {
  final String name;
  final String description;
  final DateTime timestamp;
  final DiagnosticResult result;

  TestResult({
    required this.name,
    required this.description,
    required this.timestamp,
    required this.result,
  });
}
