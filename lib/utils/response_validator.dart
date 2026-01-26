/// Response Validation Utility
///
/// Validates backend responses to ensure they have required fields
library;

import 'dart:developer' as developer;

/// Response validator for MCP tool responses
class ResponseValidator {
  /// Validate response for get_advanced_portfolio_metrics
  static ValidationResult validateAdvancedMetrics(
    Map<String, dynamic> response,
  ) {
    final requiredFields = [
      'sharpe_ratio',
      'calmar_ratio',
      'sortino_ratio',
      'max_drawdown_percent',
      'var_95',
      'var_99',
      'win_rate',
      'profit_factor',
    ];

    return _validateFields(response, requiredFields, 'advanced_metrics');
  }

  /// Validate response for get_funding_rate
  static ValidationResult validateFundingRate(
    Map<String, dynamic> response,
  ) {
    final requiredFields = [
      'symbol',
      'current_rate',
      'next_funding_time',
    ];

    return _validateFields(response, requiredFields, 'funding_rate');
  }

  /// Validate response for detect_patterns
  static ValidationResult validatePatterns(
    Map<String, dynamic> response,
  ) {
    if (!response.containsKey('patterns')) {
      return ValidationResult.invalid(
        'Response missing patterns field',
        issues: ['Missing patterns array'],
      );
    }

    final patterns = response['patterns'];
    if (patterns is! List) {
      return ValidationResult.invalid(
        'Patterns field is not an array',
        issues: ['patterns field should be an array'],
      );
    }

    return ValidationResult.valid();
  }

  /// Validate response for analyze_scalping_opportunity
  static ValidationResult validateScalpingOpportunity(
    Map<String, dynamic> response,
  ) {
    final requiredFields = [
      'opportunity_score',
      'direction',
      'entry_price',
      'target_price',
      'stop_loss',
    ];

    return _validateFields(response, requiredFields, 'scalping_opportunity');
  }

  /// Validate response for get_trailing_stop_status
  static ValidationResult validateTrailingStopStatus(
    Map<String, dynamic> response,
  ) {
    final requiredFields = [
      'status',
      'current_price',
      'trigger_price',
    ];

    return _validateFields(response, requiredFields, 'trailing_stop_status');
  }

  /// Generic field validation
  static ValidationResult _validateFields(
    Map<String, dynamic> response,
    List<String> requiredFields,
    String responseName,
  ) {
    final issues = <String>[];

    for (final field in requiredFields) {
      if (!response.containsKey(field)) {
        issues.add('Missing required field: $field');
        developer.log(
          'Validation warning: $responseName missing field $field',
          name: 'ResponseValidator',
        );
      }
    }

    if (issues.isNotEmpty) {
      return ValidationResult.invalid(
        'Response missing required fields',
        issues: issues,
      );
    }

    return ValidationResult.valid();
  }

  /// Validate response based on tool name
  static ValidationResult validateByToolName(
    String toolName,
    Map<String, dynamic> response,
  ) {
    switch (toolName) {
      case 'get_advanced_portfolio_metrics':
        return validateAdvancedMetrics(response);
      case 'get_funding_rate':
        return validateFundingRate(response);
      case 'detect_patterns':
        return validatePatterns(response);
      case 'analyze_scalping_opportunity':
        return validateScalpingOpportunity(response);
      case 'get_trailing_stop_status':
        return validateTrailingStopStatus(response);
      default:
        // Generic validation - just check it's not empty
        if (response.isEmpty) {
          return ValidationResult.invalid(
            'Response is empty',
            issues: ['Empty response object'],
          );
        }
        return ValidationResult.valid();
    }
  }
}

/// Result of response validation
class ValidationResult {
  final bool isValid;
  final String message;
  final List<String> issues;

  ValidationResult._({
    required this.isValid,
    required this.message,
    required this.issues,
  });

  factory ValidationResult.valid() {
    return ValidationResult._(
      isValid: true,
      message: 'Response is valid',
      issues: [],
    );
  }

  factory ValidationResult.invalid(
    String message, {
    required List<String> issues,
  }) {
    return ValidationResult._(
      isValid: false,
      message: message,
      issues: issues,
    );
  }

  @override
  String toString() {
    if (isValid) {
      return 'ValidationResult: Valid';
    }
    return 'ValidationResult: Invalid - $message (${issues.length} issues)';
  }
}
