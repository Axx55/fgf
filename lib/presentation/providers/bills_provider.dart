import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BillsProvider extends ChangeNotifier {
  final SupabaseClient _client;
  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = false;
  String? _error;

  BillsProvider(this._client);

  List<Map<String, dynamic>> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Map<String, dynamic>> get unpaidTransactions =>
      _transactions.where((t) => t['status'] == 'unpaid').toList();

  List<Map<String, dynamic>> get underReviewTransactions =>
      _transactions.where((t) => t['status'] == 'under_review').toList();

  List<Map<String, dynamic>> get paidTransactions =>
      _transactions.where((t) => t['status'] == 'approved').toList();

  Future<void> loadTransactions({String? phone}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _client.rpc(
        'get_client_payments',
        params: {'p_phone': phone ?? ''},
      );
      final list = response as List;
      _transactions = list.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> submitPayment({
    required String requestId,
    required String clientPhone,
    required double amount,
    required String bankId,
    String? receiptUrl,
  }) async {
    try {
      final response = await _client.rpc(
        'submit_payment',
        params: {
          'p_request_id': requestId,
          'p_client_phone': clientPhone,
          'p_amount': amount,
          'p_bank_id': bankId,
          'p_receipt_url': receiptUrl,
        },
      );
      final data = response is Map
          ? Map<String, dynamic>.from(response)
          : jsonDecode(response as String) as Map<String, dynamic>;
      if (data['success'] == true) {
        await loadTransactions(phone: clientPhone);
      }
      return data;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return {'success': false, 'error': e.toString()};
    }
  }
}
