import 'package:flutter/foundation.dart';
import '../../core/services/auth_service/auth_service_base.dart';

enum AuthStatus { uninitialized, authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  final AuthServiceBase _authService;
  AuthStatus _status = AuthStatus.uninitialized;
  String? _error;
  String? _phone;
  String? _name;
  int? _clientTypeId;
  String? _clientType;
  String? _avatarUrl;

  AuthProvider(this._authService) {
    _phone = _authService.currentPhone;
    _name = _authService.currentName;
    _clientTypeId = _authService.currentClientTypeId;
    _status = _authService.isLoggedIn
        ? AuthStatus.authenticated
        : AuthStatus.unauthenticated;
  }

  AuthStatus get status => _status;
  String? get error => _error;
  String? get phone => _phone;
  String? get name => _name;
  int? get clientTypeId => _clientTypeId;
  String? get clientType => _clientType;
  String? get avatarUrl => _avatarUrl;
  bool get isLoggedIn => _status == AuthStatus.authenticated;

  Future<void> signIn(String phone, String password) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    final result = await _authService.signIn(phone, password);
    if (result.success) {
      _phone = result.phone;
      _name = result.name;
      _clientTypeId = result.clientTypeId;
      _clientType = result.clientType;
      _avatarUrl = result.avatarUrl;
      _status = AuthStatus.authenticated;
    } else {
      _error = result.error;
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<AuthResult> register({
    required String phone,
    required String name,
    required String password,
    required int clientTypeId,
  }) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    final result = await _authService.register(
      phone: phone,
      name: name,
      password: password,
      clientTypeId: clientTypeId,
    );

    if (!result.success) {
      _error = result.error;
    }
    _status = AuthStatus.unauthenticated;
    notifyListeners();
    return result;
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _phone = null;
    _name = null;
    _clientTypeId = null;
    _clientType = null;
    _avatarUrl = null;
    _error = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
