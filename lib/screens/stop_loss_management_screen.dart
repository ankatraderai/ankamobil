import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stop_loss_order.dart';
import '../providers/stop_loss_provider.dart';
import '../widgets/stop_loss_order_card.dart';
import '../widgets/stop_loss_form.dart';
import '../widgets/stop_loss_analytics_widget.dart';
import '../utils/error_handler.dart';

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
                  child: StopLossOrderCard(
                    order: order,
                    onUpdate: () => _showUpdateDialog(order),
                    onCancel: () => _cancelOrder(order.id),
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stop-Loss Templates',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Use templates for quick stop-loss creation with predefined settings.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
          const SizedBox(height: 24),

          // Built-in Templates
          if (stopLossState.builtInTemplates.isNotEmpty) ...[
            Text(
              'Built-in Templates',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...stopLossState.builtInTemplates
                .map((template) => _buildTemplateCard(template)),
            const SizedBox(height: 24),
          ],

          // Custom Templates
          Row(
            children: [
              Text(
                'Custom Templates',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _showCreateTemplateDialog(),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Create Template'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (stopLossState.customTemplates.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(
                      Icons.bookmark_outline,
                      size: 48,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No Custom Templates',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Create custom templates for your trading strategies',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...stopLossState.customTemplates
                .map((template) => _buildTemplateCard(template)),
        ],
      ),
    );
  }

  Widget _buildTemplateCard(StopLossTemplate template) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: template.isBuiltIn
              ? Colors.blue.withValues(alpha: 0.2)
              : Colors.purple.withValues(alpha: 0.2),
          child: Icon(
            _getTemplateIcon(template.type),
            color: template.isBuiltIn ? Colors.blue : Colors.purple,
          ),
        ),
        title: Text(template.name),
        subtitle: Text(template.description),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (template.isBuiltIn)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Built-in',
                  style: TextStyle(fontSize: 10, color: Colors.blue),
                ),
              ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: () => _useTemplate(template),
      ),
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

  IconData _getTemplateIcon(StopLossType type) {
    switch (type) {
      case StopLossType.fixed:
        return Icons.gps_fixed;
      case StopLossType.trailing:
        return Icons.trending_up;
      case StopLossType.percentage:
        return Icons.percent;
      case StopLossType.atr:
        return Icons.show_chart;
      case StopLossType.volatility:
        return Icons.waves;
      case StopLossType.timeBasedTrailing:
        return Icons.schedule;
    }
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
    // This would show a dialog to create a custom template
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Custom Template'),
        content: const Text('Create template dialog would go here'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _useTemplate(StopLossTemplate template) {
    // Switch to create tab and pre-fill with template
    _tabController.animateTo(1);
    // The form would be pre-filled with template data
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
