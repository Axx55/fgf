import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service_base.dart';

class CustomAuthService extends AuthServiceBase {
  String? _currentPhone;
  String? _currentName;
  int? _currentClientTypeId;

  CustomAuthService({required SupabaseClient supabase})
    : super(supabase: supabase);

  SupabaseClient get _client => supabase!;

  @override
  Future<AuthResult> signIn(String phone, String password) async {
    try {
      final response = await _client.rpc(
        'verify_client_login',
        params: {'p_phone': phone, 'p_password': password},
      );

      final data = response is Map
          ? Map<String, dynamic>.from(response)
          : jsonDecode(response as String) as Map<String, dynamic>;

      if (data['success'] == true) {
        _currentPhone = data['phone'];
        _currentName = data['name'];
        _currentClientTypeId = data['client_type_id'] is int
            ? data['client_type_id']
            : int.tryParse(data['client_type_id'].toString());

        return AuthResult(
          success: true,
          phone: _currentPhone,
          name: _currentName,
          clientTypeId: _currentClientTypeId,
          clientType: data['client_type'],
          avatarUrl: data['avatar_url'],
        );
      } else {
        return AuthResult(
          success: false,
          error: data['error'] ?? 'خطأ في تسجيل الدخول',
        );
      }
    } catch (e) {
      return AuthResult(success: false, error: 'فشل الاتصال بالخادم: $e');
    }
  }

  @override
  Future<AuthResult> register({
    required String phone,
    required String name,
    required String password,
    required int clientTypeId,
    String? avatarUrl,
  }) async {
    try {
      final response = await _client.rpc(
        'register_client',
        params: {
          'p_phone': phone,
          'p_name': name,
          'p_password': password,
          'p_client_type_id': clientTypeId,
          'p_avatar_url': avatarUrl,
        },
      );

      final data = response is Map
          ? Map<String, dynamic>.from(response)
          : jsonDecode(response as String) as Map<String, dynamic>;

      if (data['success'] == true) {
        return AuthResult(success: true, phone: phone);
      } else {
        return AuthResult(
          success: false,
          error: data['error'] ?? 'فشل إنشاء الحساب',
        );
      }
    } catch (e) {
      return AuthResult(success: false, error: 'فشل الاتصال بالخادم: $e');
    }
  }

  @override
  Future<void> signOut() async {
    _currentPhone = null;
    _currentName = null;
    _currentClientTypeId = null;
  }

  @override
  bool get isLoggedIn => _currentPhone != null;

  @override
  String? get currentPhone => _currentPhone;

  @override
  String? get currentName => _currentName;

  @override
  int? get currentClientTypeId => _currentClientTypeId;
}
