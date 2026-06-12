import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SubscriptionData {
  final String id;
  final String requesterPhone;
  final String? requestId;
  final String? subscriptionType;
  final double? amount;
  final DateTime? startDate;
  final DateTime? endDate;
  final String status;
  final DateTime? createdAt;

  SubscriptionData({
    required this.id,
    required this.requesterPhone,
    this.requestId,
    this.subscriptionType,
    this.amount,
    this.startDate,
    this.endDate,
    required this.status,
    this.createdAt,
  });

  factory SubscriptionData.fromJson(Map<String, dynamic> json) =>
      SubscriptionData(
        id: json['id'] as String,
        requesterPhone: json['requester_phone'] as String,
        requestId: json['request_id'] as String?,
        subscriptionType: json['subscription_type'] as String?,
        amount: (json['amount'] as num?)?.toDouble(),
        startDate: json['start_date'] != null
            ? DateTime.tryParse(json['start_date'] as String)
            : null,
        endDate: json['end_date'] != null
            ? DateTime.tryParse(json['end_date'] as String)
            : null,
        status: json['status'] as String,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
      );
}

class SubscriptionsProvider extends ChangeNotifier {
  final SupabaseClient _client;
  List<SubscriptionData> _subscriptions = [];
  bool _isLoading = false;
  String? _error;
  Map<String, int> _stats = {};

  SubscriptionsProvider(this._client);

  List<SubscriptionData> get subscriptions => _subscriptions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, int> get stats => _stats;

  List<SubscriptionData> getFilteredSubscriptions(String? statusFilter) {
    if (statusFilter == null || statusFilter == 'all') return _subscriptions;
    return _subscriptions.where((s) => s.status == statusFilter).toList();
  }

  Future<void> loadSubscriptions({String? phone}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      dynamic queryBuilder = _client.from('subscriptions').select('*');
      if (phone != null)
        queryBuilder = queryBuilder.eq('requester_phone', phone);
      queryBuilder = queryBuilder.order('created_at', ascending: false);
      final data = await queryBuilder as List;
      _subscriptions = data
          .map((e) => SubscriptionData.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      _stats = {
        'active': _subscriptions.where((s) => s.status == 'active').length,
        'expired': _subscriptions.where((s) => s.status == 'expired').length,
        'total': _subscriptions.length,
      };
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }
}
