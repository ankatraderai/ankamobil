/// Trailing Stop Widgets
///
/// Widgets for managing trailing stop templates and status
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/trailing_stop_template.dart';
import '../providers/trailing_stop_template_provider.dart';

/// List widget for displaying trailing stop templates
///
/// Features:
/// - Template list with CRUD operations
/// - Template application to positions
/// - Status indicators
/// - Search and filter
///
/// Requirements: 3.1
class TrailingStopTemplateList extends ConsumerWidget {
  final String? exchange;
  final VoidCallback? onTemplateSelected;

  const TrailingStopTemplateList({
    super.key,
    this.exchange,
    this.onTemplateSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templatesAsync = ref.watch(trailingStopTemplatesProvider);

    return templatesAsync.when(
      data: (templates) {
        // Filter by exchange if specified
        final filteredTemplates = templates;

        if (filteredTemplates.isEmpty) {
          return _buildEmptyState(context, ref);
        }

        return Column(
          children: [
            // Header with add button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Trailing Stop Templates',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _showTemplateDialog(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('New'),
                  ),
                ],
              ),
            ),

            // Template list
            Expanded(
              child: ListView.builder(
                itemCount: filteredTemplates.length,
                itemBuilder: (context, index) {
                  final template = filteredTemplates[index];
                  return _TrailingStopTemplateCard(
                    template: template,
                    onEdit: () => _showTemplateDialog(
                      context,
                      ref,
                      template: template,
                    ),
                    onDelete: () => _deleteTemplate(context, ref, template.id),
                    onApply: onTemplateSelected,
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator.adaptive(),
      ),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error loading templates: $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.invalidate(trailingStopTemplatesProvider),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.list_alt,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'No templates yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first trailing stop template',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _showTemplateDialog(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Create Template'),
          ),
        ],
      ),
    );
  }

  void _showTemplateDialog(
    BuildContext context,
    WidgetRef ref, {
    TrailingStopTemplate? template,
  }) {
    showDialog(
      context: context,
      builder: (context) => TemplateFormDialog(
        template: template,
        exchange: exchange,
      ),
    );
  }

  Future<void> _deleteTemplate(
    BuildContext context,
    WidgetRef ref,
    String templateId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Template'),
        content: const Text('Are you sure you want to delete this template?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref
            .read(trailingStopTemplateControllerProvider.notifier)
            .deleteTemplate(templateId);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Template deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete template: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}

/// Card widget for displaying a single template
class _TrailingStopTemplateCard extends StatelessWidget {
  final TrailingStopTemplate template;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onApply;

  const _TrailingStopTemplateCard({
    required this.template,
    required this.onEdit,
    required this.onDelete,
    this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onApply,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      template.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: onEdit,
                        tooltip: 'Edit',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, size: 20),
                        onPressed: onDelete,
                        tooltip: 'Delete',
                        color: Colors.red,
                      ),
                    ],
                  ),
                ],
              ),

              if (template.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  template.description!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Parameters
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _buildChip(
                    context,
                    Icons.trending_down,
                    'Trail: ${template.trailAmount}%',
                  ),
                  _buildChip(
                    context,
                    Icons.update,
                    'Type: ${template.trailType.displayName}',
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Exchange and pair info (if available)
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Template ID: ${template.id}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(BuildContext context, IconData icon, String label) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Dialog for creating/editing trailing stop templates
///
/// Requirements: 3.2
class TemplateFormDialog extends ConsumerStatefulWidget {
  final TrailingStopTemplate? template;
  final String? exchange;

  const TemplateFormDialog({
    super.key,
    this.template,
    this.exchange,
  });

  @override
  ConsumerState<TemplateFormDialog> createState() => _TemplateFormDialogState();
}

class _TemplateFormDialogState extends ConsumerState<TemplateFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _activationController;
  late final TextEditingController _trailingController;
  late final TextEditingController _exchangeController;
  late final TextEditingController _pairController;
  String _updateFrequency = '1m';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.template?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.template?.description ?? '');
    _activationController = TextEditingController(
      text: widget.template?.trailAmount.toString() ?? '2.0',
    );
    _trailingController = TextEditingController(text: '1.0');
    _exchangeController =
        TextEditingController(text: widget.exchange ?? 'kucoin');
    _pairController = TextEditingController(text: '');
    _updateFrequency = '1m';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _activationController.dispose();
    _trailingController.dispose();
    _exchangeController.dispose();
    _pairController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.template != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Template' : 'Create Template'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Template Name',
                  hintText: 'Conservative Trailing Stop',
                  prefixIcon: Icon(Icons.label),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'For low volatility markets',
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _activationController,
                decoration: const InputDecoration(
                  labelText: 'Trail Amount',
                  hintText: '2.0',
                  prefixIcon: Icon(Icons.trending_down),
                  suffixText: '%',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter trail amount';
                  }
                  final percent = double.tryParse(value);
                  if (percent == null || percent <= 0) {
                    return 'Must be a positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _updateFrequency,
                decoration: const InputDecoration(
                  labelText: 'Update Frequency',
                  prefixIcon: Icon(Icons.update),
                ),
                items: const [
                  DropdownMenuItem(value: '1m', child: Text('1 minute')),
                  DropdownMenuItem(value: '5m', child: Text('5 minutes')),
                  DropdownMenuItem(value: '15m', child: Text('15 minutes')),
                  DropdownMenuItem(value: '1h', child: Text('1 hour')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _updateFrequency = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _exchangeController,
                decoration: const InputDecoration(
                  labelText: 'Exchange (optional)',
                  hintText: 'kucoin',
                  prefixIcon: Icon(Icons.account_balance),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pairController,
                decoration: const InputDecoration(
                  labelText: 'Trading Pair (optional)',
                  hintText: 'BTC-USDT',
                  prefixIcon: Icon(Icons.currency_bitcoin),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saveTemplate,
          child: Text(isEditing ? 'Update' : 'Create'),
        ),
      ],
    );
  }

  Future<void> _saveTemplate() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final template = TrailingStopTemplate(
      id: widget.template?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      description: _descriptionController.text.isEmpty
          ? null
          : _descriptionController.text,
      trailAmount: double.parse(_activationController.text),
      trailType: TrailType.percentage,
      createdAt: widget.template?.createdAt ?? DateTime.now(),
    );

    try {
      if (widget.template != null) {
        await ref
            .read(trailingStopTemplateControllerProvider.notifier)
            .updateTemplate(template);
      } else {
        await ref
            .read(trailingStopTemplateControllerProvider.notifier)
            .createTemplate(template);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.template != null
                  ? 'Template updated successfully'
                  : 'Template created successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save template: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

/// Card widget for displaying trailing stop status
///
/// Requirements: 3.4
class TrailingStopStatusCard extends ConsumerWidget {
  final String positionId;

  const TrailingStopStatusCard({
    super.key,
    required this.positionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(trailingStopStatusControllerProvider(
      positionId: positionId,
    ));

    return statusAsync.when(
      data: (status) {
        if (status == null) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No trailing stop active',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          );
        }
        return _buildStatusCard(context, status);
      },
      loading: () => const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(child: CircularProgressIndicator.adaptive()),
        ),
      ),
      error: (error, stack) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text('Error: $error'),
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, TrailingStopStatus status) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Trailing Stop Status',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _buildStatusChip(context, status),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              context,
              'Current Stop',
              '\$${status.triggerPrice.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              context,
              'Highest Price',
              '\$${status.peakPrice.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              context,
              'Last Updated',
              _formatTimestamp(status.lastUpdated),
            ),
            if (status.state == TrailingStopState.triggered) ...[
              const SizedBox(height: 8),
              _buildInfoRow(
                context,
                'Triggered At',
                _formatTimestamp(status.activatedAt),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, TrailingStopStatus status) {
    final theme = Theme.of(context);
    final stateColor = Color(status.state.colorValue);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: stateColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: stateColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getIconForState(status.state),
            size: 16,
            color: stateColor,
          ),
          const SizedBox(width: 6),
          Text(
            status.state.displayName.toUpperCase(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: stateColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForState(TrailingStopState state) {
    switch (state) {
      case TrailingStopState.active:
        return Icons.check_circle;
      case TrailingStopState.triggered:
        return Icons.warning;
      case TrailingStopState.cancelled:
        return Icons.cancel;
      case TrailingStopState.expired:
        return Icons.info;
    }
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
