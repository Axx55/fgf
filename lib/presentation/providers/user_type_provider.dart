import 'package:flutter/foundation.dart';
import '../../core/services/user_type_labels_service.dart';

class UserTypeProvider extends ChangeNotifier {
  int? _clientTypeId;
  String? _phone;

  int? get clientTypeId => _clientTypeId;
  String? get phone => _phone;
  String get userTypeLabel =>
      UserTypeLabelsService.getClientTypeLabel(_clientTypeId ?? 0);
  String get tabTitle => UserTypeLabelsService.getTabTitle(_clientTypeId ?? 1);

  bool get isParent => _clientTypeId == 1;
  bool get isStudent => _clientTypeId == 2;
  bool get isEmployee => _clientTypeId == 3;
  bool get isAdmin => false;

  void setUserType(int typeId, String phone) {
    _clientTypeId = typeId;
    _phone = phone;
    notifyListeners();
  }

  void clear() {
    _clientTypeId = null;
    _phone = null;
    notifyListeners();
  }
}
