import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/bills_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/shared/loading_widget.dart';
import '../widgets/shared/error_widget.dart';
import '../../core/themes/app_colors.dart';
import '../../core/themes/app_dimensions.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/utils/time_formatter.dart';

class BillsMainPage extends StatefulWidget {
  const BillsMainPage({super.key});

  @override
  State<BillsMainPage> createState() => _BillsMainPageState();
}

class _BillsMainPageState extends State<BillsMainPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final phone = context.read<AuthProvider>().phone;
    if (phone != null) {
      await context.read<BillsProvider>().loadTransactions(phone: phone);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BillsProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('الفواتير'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: 'غير مدفوعة (${provider.unpaidTransactions.length})'),
            Tab(
              text: 'قيد المراجعة (${provider.underReviewTransactions.length})',
            ),
            Tab(text: 'مدفوعة (${provider.paidTransactions.length})'),
          ],
        ),
      ),
      body: provider.isLoading
          ? const LoadingWidget()
          : provider.error != null
          ? AppErrorWidget(message: provider.error, onRetry: _load)
          : TabBarView(
              controller: _tabController,
              children: [
                _buildTransactionList(
                  provider.unpaidTransactions,
                  _BillType.unpaid,
                ),
                _buildTransactionList(
                  provider.underReviewTransactions,
                  _BillType.underReview,
                ),
                _buildTransactionList(
                  provider.paidTransactions,
                  _BillType.paid,
                ),
              ],
            ),
    );
  }

  Widget _buildTransactionList(List transactions, _BillType type) {
    if (transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(
              type == _BillType.unpaid
                  ? 'لا توجد فواتير غير مدفوعة'
                  : type == _BillType.underReview
                  ? 'لا توجد فواتير قيد المراجعة'
                  : 'لا توجد فواتير مدفوعة',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: AppDimensions.paddingSm),
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final tx = transactions[index] as Map<String, dynamic>;
          final amount = (tx['amount'] as num?)?.toDouble() ?? 0;
          final status = tx['status'] as String? ?? '';
          final createdAt = tx['created_at'] as String?;

          return Card(
            margin: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingMd,
              vertical: AppDimensions.paddingXs,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        TimeFormatter.formatCurrency(amount),
                        style: const TextStyle(
                          fontSize: AppDimensions.fontLg,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getStatusLabel(status),
                          style: TextStyle(
                            color: _getStatusColor(status),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.paddingSm),
                  if (createdAt != null)
                    Text(
                      'تاريخ الإنشاء: ${TimeFormatter.formatDate(DateTime.parse(createdAt))}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  if (type == _BillType.unpaid) ...[
                    const SizedBox(height: AppDimensions.paddingSm),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _showPaymentSheet(context, tx),
                        child: const Text('دفع'),
                      ),
                    ),
                  ],
                  if (type == _BillType.underReview)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.info,
                              size: 16,
                              color: AppColors.warning,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'الدفع قيد المراجعة من قبل الإدارة',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'approved':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      case 'under_review':
        return AppColors.warning;
      default:
        return AppColors.warning;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'approved':
        return 'مدفوع';
      case 'rejected':
        return 'مرفوض';
      case 'under_review':
        return 'قيد المراجعة';
      default:
        return 'غير مدفوع';
    }
  }

  Future<void> _showPaymentSheet(
    BuildContext context,
    Map<String, dynamic> tx,
  ) async {
    List<Map<String, dynamic>> banks = [];
    try {
      final client = Supabase.instance.client;
      final response = await client.from('banks').select('*');
      banks = (response as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {}

    String? selectedBankId;
    XFile? receiptImage;
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'تفاصيل الدفع',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('المبلغ'),
                  Text(
                    TimeFormatter.formatCurrency(
                      (tx['amount'] as num?)?.toDouble() ?? 0,
                    ),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'اختر البنك',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedBankId,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
                hint: const Text('اختر البنك'),
                items: banks
                    .map(
                      (b) => DropdownMenuItem(
                        value: b['id'] as String?,
                        child: Text(b['name'] as String? ?? ''),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setSheetState(() => selectedBankId = v),
              ),
              if (selectedBankId != null) ...[
                const SizedBox(height: 12),
                _buildBankDetails(
                  banks.firstWhere((b) => b['id'] == selectedBankId),
                ),
              ],
              const SizedBox(height: 16),
              const Text(
                'إرفاق صورة السداد',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final picker = ImagePicker();
                    final image = await picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (image != null) {
                      setSheetState(() => receiptImage = image);
                    }
                  },
                  icon: Icon(
                    receiptImage != null
                        ? Icons.check_circle
                        : Icons.add_photo_alternate,
                    color: receiptImage != null ? AppColors.success : null,
                  ),
                  label: Text(
                    receiptImage != null
                        ? 'تم اختيار الصورة'
                        : 'اختيار صورة من المعرض',
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: AppDimensions.buttonHeight,
                child: ElevatedButton(
                  onPressed:
                      isSubmitting ||
                          selectedBankId == null ||
                          receiptImage == null
                      ? null
                      : () async {
                          setSheetState(() => isSubmitting = true);
                          final phone = context.read<AuthProvider>().phone;
                          if (phone != null) {
                            await context.read<BillsProvider>().submitPayment(
                              requestId: tx['request_id'] as String? ?? '',
                              clientPhone: phone,
                              amount: (tx['amount'] as num?)?.toDouble() ?? 0,
                              bankId: selectedBankId!,
                              receiptUrl: receiptImage!.path,
                            );
                          }
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'تأكيد الدفع',
                          style: TextStyle(fontSize: AppDimensions.fontMd),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBankDetails(Map<String, dynamic> bank) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primaryLight.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            bank['name'] as String? ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (bank['account_name'] != null)
            _detailRow('اسم الحساب', bank['account_name'] as String),
          if (bank['account_number'] != null)
            _detailRow('رقم الحساب', bank['account_number'] as String),
          if (bank['iban'] != null) _detailRow('IBAN', bank['iban'] as String),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

enum _BillType { unpaid, underReview, paid }
