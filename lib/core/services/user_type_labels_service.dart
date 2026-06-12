class UserTypeLabelsService {
  static const Map<int, String> clientTypeLabels = {
    1: 'ولي أمر',
    2: 'طالب/ة',
    3: 'موظف/ة',
  };

  static String getClientTypeLabel(int typeId) {
    return clientTypeLabels[typeId] ?? 'غير معروف';
  }

  static String getTabTitle(int typeId) {
    switch (typeId) {
      case 1:
        return 'الأبناء';
      case 2:
        return 'ملفي';
      case 3:
        return 'ملفي';
      default:
        return 'الأبناء';
    }
  }
}
