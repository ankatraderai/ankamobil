import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stop_loss_order.dart';
import '../models/trailing_stop_template.dart';
import '../providers/stop_loss_provider.dart';
import '../providers/trailing_stop_template_provider.dart';
import '../widgets/stop_loss_order_card.dart';
import '../widgets/stop_loss_form.dart';
import '../widgets/stop_loss_analytics_widget.dart';
import '../widgets/trailing_stop_widgets.dart';
import '../widgets/error_display.dart';

/// Advanced Stop-Loss Management Screen
///
/// Provides comprehensive stop-loss management functionality:
/// - View and manage all stop-loss orders
/// - Create advanced stop-loss orders with templates
/// - Real-time monitoring and alerts
/// - Performance analytics and optimization
/// - Bulk operations and risk management
class StopLossManagementScreen extends ConsumerStatefulWidget {
  const StopLossManagementScreen({super.key});

  @override
  ConsumerState<StopLossManagementScreen> createState() =>
      _StopLossManagementScreenState();
}

class _StopLossManagementScreenState
    extends ConsumerState<StopLossManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedSymbolFilter;
  StopLossStatus? _selectedStatusFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    // Load stop-loss data on screen init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(stopLossProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stopLossState = ref.watch(stopLossProvider);

    // Listen for errors and show snackbars
    ref.listen<StopLossState>(stopLossProvider, (previous, current) {
      if (current.error != null &&
          (previous?.error != current.error) &&
          mounted) {
        showErrorSnackbar(context, current.error!);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stop-Loss Management'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(
              icon: Icon(Icons.list),
              text: 'Orders',
            ),
            Tab(
              icon: Icon(Icons.add_circle_outline),
              text: 'Create',
            ),
            Tab(
              icon: Icon(Icons.bookmark_outline),
              text: 'Templates',
            ),
            Tab(
              icon: Icon(Icons.analytics),
              text: 'Analytics',
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: stopLossState.isLoading
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    ref.read(stopLossProvider.notifier).refresh();
                  },
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'cancel_all',
                child: ListTile(
                  leading: Icon(Icons.cancel),
                  title: Text('Cancel All Orders'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'update_trailing',
                child: ListTile(
                  leading: Icon(Icons.trending_up),
                  title: Text('Update All Trailing'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'filter',
                child: ListTile(
                  leading: Icon(Icons.filter_list),
                  title: Text('Filter Orders'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrdersTab(stopLossState),
          _buildCreateTab(),
          _buildTemplatesTab(stopLossState),
          _buildAnalyticsTab(stopLossState),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                _tabController.animateTo(1);
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildOrdersTab(StopLossState stopLossState) {
    if (stopLossState.isLoading && stopLossState.orders.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final filteredOrders = _getFilteredOrders(stopLossState.orders);

    if (filteredOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shield_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No Stop-Loss Orders',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first stop-loss order to manage risk',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                _tabController.animateTo(1);
              },
              icon: const Icon(Icons.add),
              label: const Text('Create Stop-Loss'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(stopLossProvider.notifier).refresh(),
      child: Column(
        children: [
          // Summary Card
          _buildSummaryCard(stopLossState),

          // Filter Bar
          if (_selectedSymbolFilter != null || _selectedStatusFilter != null)
            _buildFilterBar(),

          // Orders List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredOrders.length,
              itemBuilder: (context, index) {
                final order = filteredOrders[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      StopLossOrderCard(
                        order: order,
                        onUpdate: () => _showUpdateDialog(order),
                        onCancel: () => _cancelOrder(order.id),
                      ),
                      // NEW - Task 20.4: Add trailing stop status monitoring
                      if (order.type == StopLossType.trailing &&
                          order.status == StopLossStatus.pending)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: TrailingStopStatusCard(
                            positionId: order.id,
                          ),
                        ),
                      // NEW - Task 20.3: Add template application button
                      if (order.status == StopLossStatus.pending)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => _showApplyTemplateDialog(order),
                              icon: const Icon(Icons.bookmark_add),
                              label: const Text('Apply Template'),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(StopLossState stopLossState) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.dashboard,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Stop-Loss Summary',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryItem(
                      'Active Orders',
                      '${stopLossState.activeOrders.length}',
                      Icons.shield,
                      Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _buildSummaryItem(
                      'Trailing Orders',
                      '${stopLossState.trailingOrders.length}',
                      Icons.trending_up,
                      Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryItem(
                      'Executed',
                      '${stopLossState.executedOrders.length}',
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ),
                  Expanded(
                    child: _buildSummaryItem(
                      'Cancelled',
                      '${stopLossState.cancelledOrders.length}',
                      Icons.cancel,
                      Colors.grey,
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

  Widget _buildSummaryItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.filter_list, size: 16),
              const SizedBox(width: 8),
              const Text('Filters:'),
              const SizedBox(width: 8),
              if (_selectedSymbolFilter != null) ...[
                Chip(
                  label: Text(_selectedSymbolFilter!),
                  onDeleted: () {
                    setState(() {
                      _selectedSymbolFilter = null;
                    });
                  },
                ),
                const SizedBox(width: 8),
              ],
              if (_selectedStatusFilter != null) ...[
                Chip(
                  label: Text(_selectedStatusFilter!.displayName),
                  onDeleted: () {
                    setState(() {
                      _selectedStatusFilter = null;
                    });
                  },
                ),
              ],
              const Spacer(),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedSymbolFilter = null;
                    _selectedStatusFilter = null;
                  });
                },
                child: const Text('Clear All'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreateTab() {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: StopLossForm(),
    );
  }

  Widget _buildTemplatesTab(StopLossState stopLossState) {
    // NEW - Task 20.1: Integrate TrailingStopTemplateList
    // NEW - Task 20.2: Add template creation dialog
    return Column(
      children: [
        // Header with create button
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                Icons.bookmark_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Trailing Stop Templates',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _showCreateTemplateDialog,
                icon: const Icon(Icons.add),
                label: const Text('Create Template'),
              ),
            ],
          ),
        ),
        // Templates list
        const Expanded(
          child: TrailingStopTemplateList(
            exchange: 'kucoin',
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsTab(StopLossState stopLossState) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stop-Loss Analytics',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),

          // Analytics Widget
          const StopLossAnalyticsWidget(),
        ],
      ),
    );
  }

  List<AdvancedStopLossOrder> _getFilteredOrders(
      List<AdvancedStopLossOrder> orders) {
    var filtered = orders;

    if (_selectedSymbolFilter != null) {
      filtered =
          filtered.where((o) => o.symbol == _selectedSymbolFilter).toList();
    }

    if (_selectedStatusFilter != null) {
      filtered =
          filtered.where((o) => o.status == _selectedStatusFilter).toList();
    }

    return filtered;
  }

  void _handleMenuAction(String action) async {
    HapticFeedback.lightImpact();

    switch (action) {
      case 'cancel_all':
        final confirmed = await _showConfirmDialog(
          'Cancel All Orders',
          'Are you sure you want to cancel all active stop-loss orders?',
        );
        if (confirmed) {
          await ref.read(stopLossProvider.notifier).cancelAllStopLossOrders();
        }
        break;

      case 'update_trailing':
        _showUpdateTrailingDialog();
        break;

      case 'filter':
        _showFilterDialog();
        break;
    }
  }

  Future<void> _cancelOrder(String orderId) async {
    final confirmed = await _showConfirmDialog(
      'Cancel Stop-Loss Order',
      'Are you sure you want to cancel this stop-loss order?',
    );

    if (confirmed) {
      await ref
          .read(stopLossProvider.notifier)
          .cancelStopLossOrder(orderId: orderId);
    }
  }

  void _showUpdateDialog(AdvancedStopLossOrder order) {
    // This would show a dialog to update the stop-loss order
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update Stop-Loss for ${order.symbol}'),
        content: const Text('Update dialog would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showUpdateTrailingDialog() {
    // This would show a dialog to update all trailing stops
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update All Trailing Stops'),
        content: const Text('Update trailing dialog would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    // This would show a dialog to set filters
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Orders'),
        content: const Text('Filter dialog would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showCreateTemplateDialog() {
    // NEW - Task 20.2: Show template creation dialog
    showDialog(
      context: context,
      builder: (context) => const TemplateFormDialog(
        exchange: 'kucoin',
      ),
    );
  }

  void _showApplyTemplateDialog(AdvancedStopLossOrder order) {
    // NEW - Task 20.3: Show template selection dialog
    showDialog(
      context: context,
      builder: (context) => _ApplyTemplateDialog(
        order: order,
      ),
    );
  }

  Future<bool> _showConfirmDialog(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    return result ?? false;
  }
}

/// Dialog for applying a template to a position
///
/// Requirements: 3.5
class _ApplyTemplateDialog extends ConsumerStatefulWidget {
  final AdvancedStopLossOrder order;

  const _ApplyTemplateDialog({
    required this.order,
  });

  @override
  ConsumerState<_ApplyTemplateDialog> createState() =>
      _ApplyTemplateDialogState();
}

class _ApplyTemplateDialogState extends ConsumerState<_ApplyTemplateDialog> {
  String? _selectedTemplateId;
  bool _isApplying = false;

  @override
  Widget build(BuildContext context) {
    final templatesAsync = ref.watch(trailingStopTemplateControllerProvider);

    return AlertDialog(
      title: const Text('Apply Template'),
      content: templatesAsync.when(
        data: (templates) {
          if (templates.isEmpty) {
            return const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bookmark_border, size: 48),
                SizedBox(height: 16),
                Text('No templates available'),
                Text(
                  'Create a template first',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            );
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select a template to apply to ${widget.order.symbol}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedTemplateId,
                decoration: const InputDecoration(
                  labelText: 'Template',
                  prefixIcon: Icon(Icons.bookmark),
                ),
                items: templates.map((template) {
                  return DropdownMenuItem(
                    value: template.id,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(template.name),
                        if (template.description != null)
                          Text(
                            template.description!,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedTemplateId = value;
                  });
                },
              ),
              if (_selectedTemplateId != null) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'Template Details',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Builder(
                  builder: (context) {
                    final template = templates.firstWhere(
                      (t) => t.id == _selectedTemplateId,
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDetailRow(
                          'Trail Amount',
                          '${template.trailAmount.toStringAsFixed(2)}${template.trailType == TrailType.percentage ? '%' : ''}',
                        ),
                        _buildDetailRow(
                          'Trail Type',
                          template.trailType.displayName,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text('Error loading templates: $error'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isApplying ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isApplying || _selectedTemplateId == null
              ? null
              : _applyTemplate,
          child: _isApplying
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Apply'),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  Future<void> _applyTemplate() async {
    if (_selectedTemplateId == null) return;

    setState(() {
      _isApplying = true;
    });

    try {
      final success = await ref.read(
        applyTemplateToPositionProvider(
          templateId: _selectedTemplateId!,
          positionId: widget.order.id,
          symbol: widget.order.symbol,
          entryPrice: widget.order.triggerPrice,
        ).future,
      );

      if (mounted) {
        Navigator.of(context).pop();

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Template applied successfully'),
              backgroundColor: Colors.green,
            ),
          );

          // Refresh stop loss orders
          ref.read(stopLossProvider.notifier).refresh();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to apply template'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isApplying = false;
        });
      }
    }
  }
}
