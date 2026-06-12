import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ParentProfileProvider extends ChangeNotifier {
  final SupabaseClient _client;
  Map<String, dynamic>? _profile;
  bool _isLoading = false;
  String? _error;

  ParentProfileProvider(this._client);

  Map<String, dynamic>? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get error => _error;

  String? get fullName => _profile?['full_name'] as String?;
  String? get phone => _profile?['phone_number'] as String?;
  String? get avatarUrl => _profile?['avatar_url'] as String?;
  int? get clientTypeId => _profile?['client_type_id'] as int?;
  DateTime? get createdAt => _profile?['created_at'] != null
      ? DateTime.tryParse(_profile!['created_at'] as String)
      : null;

  Future<void> loadProfile(String phone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _client.rpc(
        'get_client_by_phone',
        params: {'p_phone': phone},
      );
      _profile = response is Map ? Map<String, dynamic>.from(response) : null;
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }
}
