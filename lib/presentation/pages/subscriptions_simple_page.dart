import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/subscriptions_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/shared/loading_widget.dart';
import '../widgets/shared/empty_state_widget.dart';
import '../widgets/shared/error_widget.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_dimensions.dart';
import '../../core/utils/time_formatter.dart';

class SubscriptionsSimplePage extends StatefulWidget {
  const SubscriptionsSimplePage({super.key});

  @override
  State<SubscriptionsSimplePage> createState() =>
      _SubscriptionsSimplePageState();
}

class _SubscriptionsSimplePageState extends State<SubscriptionsSimplePage> {
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final phone = context.read<AuthProvider>().phone;
    if (phone != null) {
      await context.read<SubscriptionsProvider>().loadSubscriptions(
        phone: phone,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SubscriptionsProvider>();
    final filtered = provider.getFilteredSubscriptions(_statusFilter);

    return Scaffold(
      appBar: AppBar(title: const Text('الاشتراكات')),
      body: _buildBody(provider, filtered),
    );
  }

  Widget _buildBody(SubscriptionsProvider provider, List filtered) {
    if (provider.isLoading)
      return const LoadingWidget(message: 'جاري تحميل الاشتراكات...');
    if (provider.error != null)
      return AppErrorWidget(message: provider.error, onRetry: _load);
    if (provider.subscriptions.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.subscriptions_outlined,
        title: 'لا توجد اشتراكات',
        subtitle: 'لم تقم بالاشتراك في أي خدمة نقل بعد',
        actionLabel: 'إضافة اشتراك',
        onAction: () => Navigator.of(context).pushNamed('/add-child'),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingMd),
            child: Row(
              children: [
                _statChip(
                  'نشط',
                  provider.stats['active'] ?? 0,
                  AppColors.success,
                ),
                const SizedBox(width: 8),
                _statChip(
                  'منتهي',
                  provider.stats['expired'] ?? 0,
                  AppColors.overdue,
                ),
                const SizedBox(width: 8),
                _statChip(
                  'المجموع',
                  provider.stats['total'] ?? 0,
                  AppColors.primary,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMd,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterChip('الكل', null),
                  const SizedBox(width: 8),
                  _filterChip('نشط', 'active'),
                  const SizedBox(width: 8),
                  _filterChip('منتهي', 'expired'),
                  const SizedBox(width: 8),
                  _filterChip('ملغي', 'cancelled'),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingSm),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final sub = filtered[index];
                final isActive = sub.status == 'active';
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingMd,
                    vertical: AppDimensions.paddingXs,
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color:
                            (isActive ? AppColors.success : AppColors.overdue)
                                .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusSm,
                        ),
                      ),
                      child: Icon(
                        Icons.subscriptions,
                        color: isActive ? AppColors.success : AppColors.overdue,
                      ),
                    ),
                    title: Text(
                      'اشتراك ${sub.subscriptionType ?? ''}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (sub.amount != null)
                          Text(TimeFormatter.formatCurrency(sub.amount!)),
                        Text(
                          '${sub.startDate != null ? TimeFormatter.formatDate(sub.startDate) : ''} - ${sub.endDate != null ? TimeFormatter.formatDate(sub.endDate) : ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (isActive ? AppColors.success : AppColors.overdue)
                                .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isActive ? 'نشط' : 'منتهي',
                        style: TextStyle(
                          color: isActive
                              ? AppColors.success
                              : AppColors.overdue,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(label, style: TextStyle(fontSize: 12, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, String? value) {
    final isSelected = _statusFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _statusFilter = value),
    );
  }
}
