/// Trailing Stop Template Provider
///
/// Provides trailing stop template management with CRUD operations
library;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'dart:developer' as developer;
import '../models/trailing_stop_template.dart';
import '../models/stop_loss_order.dart';
import '../services/stop_loss_service.dart';
import 'services_provider.dart';
import 'package:dio/dio.dart';

part 'trailing_stop_template_provider.g.dart';

/// Provider for Stop Loss Service (for template operations)
@riverpod
StopLossService stopLossService(StopLossServiceRef ref) {
  final dio = Dio();
  return StopLossService(dio);
}

/// Provider for Trailing Stop Templates
///
/// Fetches all available trailing stop templates (built-in + custom)
@riverpod
Future<List<TrailingStopTemplate>> trailingStopTemplates(
  TrailingStopTemplatesRef ref,
) async {
  try {
    developer.log(
      'Fetching trailing stop templates',
      name: 'TrailingStopTemplatesProvider',
    );

    final service = ref.watch(stopLossServiceProvider);

    try {
      // Try to fetch from backend
      final templates = await service.getStopLossTemplates();

      // Convert to TrailingStopTemplate if needed
      final trailingTemplates = templates.map((t) {
        return TrailingStopTemplate(
          id: t.id,
          name: t.name,
          trailAmount:
              t.defaultTrailingPercent ?? t.defaultTrailingDistance ?? 1.0,
          trailType: t.defaultTrailingPercent != null
              ? TrailType.percentage
              : TrailType.fixed,
          description: t.description,
          createdAt: DateTime.now(),
          isBuiltIn: t.isBuiltIn,
          parameters: t.parameters,
        );
      }).toList();

      developer.log(
        'Loaded ${trailingTemplates.length} templates from backend',
        name: 'TrailingStopTemplatesProvider',
      );

      return trailingTemplates;
    } catch (e) {
      // Fallback to built-in templates if backend fails
      developer.log(
        'Backend unavailable, using built-in templates: $e',
        name: 'TrailingStopTemplatesProvider',
      );

      return TrailingStopTemplate.builtInTemplates;
    }
  } catch (e, stackTrace) {
    developer.log(
      'Error fetching templates: $e',
      name: 'TrailingStopTemplatesProvider',
      error: e,
      stackTrace: stackTrace,
    );

    // Return built-in templates as fallback
    return TrailingStopTemplate.builtInTemplates;
  }
}

/// State notifier for managing trailing stop templates with CRUD operations
@riverpod
class TrailingStopTemplateController extends _$TrailingStopTemplateController {
  @override
  Future<List<TrailingStopTemplate>> build() async {
    return _fetchTemplates();
  }

  /// Fetch templates from service
  Future<List<TrailingStopTemplate>> _fetchTemplates() async {
    try {
      final service = ref.read(stopLossServiceProvider);

      try {
        final templates = await service.getStopLossTemplates();

        return templates.map((t) {
          return TrailingStopTemplate(
            id: t.id,
            name: t.name,
            trailAmount:
                t.defaultTrailingPercent ?? t.defaultTrailingDistance ?? 1.0,
            trailType: t.defaultTrailingPercent != null
                ? TrailType.percentage
                : TrailType.fixed,
            description: t.description,
            createdAt: DateTime.now(),
            isBuiltIn: t.isBuiltIn,
            parameters: t.parameters,
          );
        }).toList();
      } catch (e) {
        developer.log(
          'Backend unavailable, using built-in templates',
          name: 'TrailingStopTemplateController',
        );
        return TrailingStopTemplate.builtInTemplates;
      }
    } catch (e) {
      developer.log(
        'Error fetching templates: $e',
        name: 'TrailingStopTemplateController',
        error: e,
      );
      return TrailingStopTemplate.builtInTemplates;
    }
  }

  /// Create a new template
  Future<void> createTemplate(TrailingStopTemplate template) async {
    try {
      developer.log(
        'Creating template: ${template.name}',
        name: 'TrailingStopTemplateController',
      );

      final service = ref.read(stopLossServiceProvider);

      // Create template via backend
      await service.createStopLossTemplate(
        name: template.name,
        description: template.description ?? '',
        type: template.trailType == TrailType.percentage
            ? StopLossType.trailing
            : StopLossType.fixed,
        defaultTrailingPercent: template.trailType == TrailType.percentage
            ? template.trailAmount
            : null,
        defaultTrailingDistance:
            template.trailType == TrailType.fixed ? template.trailAmount : null,
        parameters: template.parameters,
      );

      developer.log(
        'Template created successfully',
        name: 'TrailingStopTemplateController',
      );

      // Refresh templates list
      await refresh();
    } catch (e) {
      developer.log(
        'Error creating template: $e',
        name: 'TrailingStopTemplateController',
        error: e,
      );
      rethrow;
    }
  }

  /// Delete a template
  Future<void> deleteTemplate(String templateId) async {
    try {
      developer.log(
        'Deleting template: $templateId',
        name: 'TrailingStopTemplateController',
      );

      final mcpService = ref.read(mcpServiceProvider);

      // Delete template via MCP
      await mcpService.callTool(
        toolName: 'delete_stop_loss_template',
        arguments: {'template_id': templateId},
      );

      developer.log(
        'Template deleted successfully',
        name: 'TrailingStopTemplateController',
      );

      // Refresh templates list
      await refresh();
    } catch (e) {
      developer.log(
        'Error deleting template: $e',
        name: 'TrailingStopTemplateController',
        error: e,
      );
      rethrow;
    }
  }

  /// Update a template
  Future<void> updateTemplate(TrailingStopTemplate template) async {
    try {
      developer.log(
        'Updating template: ${template.id}',
        name: 'TrailingStopTemplateController',
      );

      // Delete old and create new (simple approach)
      await deleteTemplate(template.id);
      await createTemplate(template);

      developer.log(
        'Template updated successfully',
        name: 'TrailingStopTemplateController',
      );
    } catch (e) {
      developer.log(
        'Error updating template: $e',
        name: 'TrailingStopTemplateController',
        error: e,
      );
      rethrow;
    }
  }

  /// Refresh templates list
  Future<void> refresh() async {
    developer.log(
      'Refreshing templates list',
      name: 'TrailingStopTemplateController',
    );

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchTemplates());
  }

  /// Get template by ID
  TrailingStopTemplate? getTemplateById(String id) {
    return state.value?.firstWhere(
      (t) => t.id == id,
      orElse: () => TrailingStopTemplate.builtInTemplates.first,
    );
  }

  /// Get built-in templates only
  List<TrailingStopTemplate> get builtInTemplates {
    return state.value?.where((t) => t.isBuiltIn).toList() ?? [];
  }

  /// Get custom templates only
  List<TrailingStopTemplate> get customTemplates {
    return state.value?.where((t) => !t.isBuiltIn).toList() ?? [];
  }

  /// Check if currently loading
  bool get isLoading => state.isLoading;

  /// Check if has error
  bool get hasError => state.hasError;

  /// Check if has data
  bool get hasData => state.hasValue;
}

/// Provider for Trailing Stop Status
///
/// Fetches status of active trailing stops for a position
@riverpod
Future<TrailingStopStatus?> trailingStopStatus(
  TrailingStopStatusRef ref, {
  required String positionId,
}) async {
  try {
    developer.log(
      'Fetching trailing stop status for position: $positionId',
      name: 'TrailingStopStatusProvider',
    );

    final mcpService = ref.watch(mcpServiceProvider);

    final result = await mcpService.callTool(
      toolName: 'get_trailing_stop_status',
      arguments: {'position_id': positionId},
    );

    if (result.isEmpty || result['status'] == null) {
      return null;
    }

    final status = TrailingStopStatus.fromJson(result);

    developer.log(
      'Trailing stop status loaded: ${status.state.displayName}',
      name: 'TrailingStopStatusProvider',
    );

    return status;
  } catch (e, stackTrace) {
    developer.log(
      'Error fetching trailing stop status: $e',
      name: 'TrailingStopStatusProvider',
      error: e,
      stackTrace: stackTrace,
    );
    return null; // Return null if not found or error
  }
}

/// State notifier for managing trailing stop status
@riverpod
class TrailingStopStatusController extends _$TrailingStopStatusController {
  String _positionId = '';

  @override
  Future<TrailingStopStatus?> build({required String positionId}) async {
    _positionId = positionId;
    return _fetchStatus();
  }

  /// Fetch status from service
  Future<TrailingStopStatus?> _fetchStatus() async {
    try {
      final mcpService = ref.read(mcpServiceProvider);

      final result = await mcpService.callTool(
        toolName: 'get_trailing_stop_status',
        arguments: {'position_id': _positionId},
      );

      if (result.isEmpty || result['status'] == null) {
        return null;
      }

      return TrailingStopStatus.fromJson(result);
    } catch (e) {
      developer.log(
        'Error fetching trailing stop status: $e',
        name: 'TrailingStopStatusController',
        error: e,
      );
      return null;
    }
  }

  /// Modify trailing stop
  Future<void> modifyTrailingStop({
    required double newTrailAmount,
  }) async {
    try {
      developer.log(
        'Modifying trailing stop for position: $_positionId',
        name: 'TrailingStopStatusController',
      );

      final mcpService = ref.read(mcpServiceProvider);

      await mcpService.callTool(
        toolName: 'modify_trailing_stop',
        arguments: {
          'position_id': _positionId,
          'new_trail_amount': newTrailAmount,
        },
      );

      developer.log(
        'Trailing stop modified successfully',
        name: 'TrailingStopStatusController',
      );

      // Refresh status
      await refresh();
    } catch (e) {
      developer.log(
        'Error modifying trailing stop: $e',
        name: 'TrailingStopStatusController',
        error: e,
      );
      rethrow;
    }
  }

  /// Cancel trailing stop
  Future<void> cancelTrailingStop() async {
    try {
      developer.log(
        'Cancelling trailing stop for position: $_positionId',
        name: 'TrailingStopStatusController',
      );

      final mcpService = ref.read(mcpServiceProvider);

      await mcpService.callTool(
        toolName: 'cancel_trailing_stop',
        arguments: {'position_id': _positionId},
      );

      developer.log(
        'Trailing stop cancelled successfully',
        name: 'TrailingStopStatusController',
      );

      // Refresh status
      await refresh();
    } catch (e) {
      developer.log(
        'Error cancelling trailing stop: $e',
        name: 'TrailingStopStatusController',
        error: e,
      );
      rethrow;
    }
  }

  /// Refresh status
  Future<void> refresh() async {
    developer.log(
      'Refreshing trailing stop status',
      name: 'TrailingStopStatusController',
    );

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchStatus());
  }

  /// Check if trailing stop is active
  bool get isActive => state.value?.state == TrailingStopState.active;

  /// Check if close to trigger
  bool get isCloseToTrigger => state.value?.isCloseToTrigger ?? false;

  /// Check if very close to trigger
  bool get isVeryCloseToTrigger => state.value?.isVeryCloseToTrigger ?? false;
}

/// Provider for applying template to position
///
/// Helper provider for applying a template to a position
@riverpod
Future<bool> applyTemplateToPosition(
  ApplyTemplateToPositionRef ref, {
  required String templateId,
  required String positionId,
  required String symbol,
  required double entryPrice,
}) async {
  try {
    developer.log(
      'Applying template $templateId to position $positionId',
      name: 'ApplyTemplateToPositionProvider',
    );

    final service = ref.watch(stopLossServiceProvider);

    await service.createFromTemplate(
      templateId: templateId,
      symbol: symbol,
      side: 'long', // TODO: Get from position
      entryPrice: entryPrice,
      exchange: 'kucoin',
    );

    developer.log(
      'Template applied successfully',
      name: 'ApplyTemplateToPositionProvider',
    );

    return true;
  } catch (e, stackTrace) {
    developer.log(
      'Error applying template: $e',
      name: 'ApplyTemplateToPositionProvider',
      error: e,
      stackTrace: stackTrace,
    );
    return false;
  }
}
