import 'package:supabase_flutter/supabase_flutter.dart';

class AuthResult {
  final bool success;
  final String? phone;
  final String? name;
  final int? clientTypeId;
  final String? clientType;
  final String? avatarUrl;
  final String? error;

  AuthResult({
    required this.success,
    this.phone,
    this.name,
    this.clientTypeId,
    this.clientType,
    this.avatarUrl,
    this.error,
  });
}

abstract class AuthServiceBase {
  SupabaseClient? _supabase;

  AuthServiceBase({SupabaseClient? supabase}) : _supabase = supabase;

  SupabaseClient? get supabase => _supabase;

  Future<AuthResult> signIn(String phone, String password);
  Future<AuthResult> register({
    required String phone,
    required String name,
    required String password,
    required int clientTypeId,
    String? avatarUrl,
  });
  Future<void> signOut();
  bool get isLoggedIn;
  String? get currentPhone;
  String? get currentName;
  int? get currentClientTypeId;
}
