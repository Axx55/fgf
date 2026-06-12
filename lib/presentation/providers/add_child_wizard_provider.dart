import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';

class WizardStep {
  final int step;
  final String title;
  const WizardStep({required this.step, required this.title});
}

class AddChildWizardProvider extends ChangeNotifier {
  final SupabaseClient _client;

  int _currentStep = 0;
  bool _isLoading = false;
  String? _error;
  bool _isEditMode = false;
  String? _editRequestId;

  String? _childImagePath;
  String? _gender;
  final _fullNameController = TextEditingController();
  String? _educationLevelId;

  String? _cityId;
  String? _districtId;
  String? _schoolId;

  String _tripType = 'ذهاب وعودة';
  String? _startTime;
  String? _endTime;

  double? _latitude;
  double? _longitude;
  String? _locationAddress;

  List<String> _selectedDays = [];
  String _subscriptionType = 'شهري';

  List<Map<String, dynamic>> _cities = [];
  List<Map<String, dynamic>> _districts = [];
  List<Map<String, dynamic>> _schools = [];

  static const List<WizardStep> steps = [
    WizardStep(step: 0, title: 'نوع الرحلة'),
    WizardStep(step: 1, title: 'معلومات الطفل'),
    WizardStep(step: 2, title: 'معلومات المدرسة'),
    WizardStep(step: 3, title: 'أوقات الرحلة'),
    WizardStep(step: 4, title: 'اختيار الخطة'),
  ];

  AddChildWizardProvider(this._client);

  int get currentStep => _currentStep;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isFirstStep => _currentStep == 0;
  bool get isLastStep => _currentStep == steps.length - 1;
  bool get isEditMode => _isEditMode;
  String? get editRequestId => _editRequestId;
  double get progress => (_currentStep + 1) / steps.length;

  String? get childImagePath => _childImagePath;
  String? get gender => _gender;
  TextEditingController get fullNameController => _fullNameController;
  String? get educationLevelId => _educationLevelId;

  String? get cityId => _cityId;
  String? get districtId => _districtId;
  String? get schoolId => _schoolId;

  String get tripType => _tripType;
  String? get startTime => _startTime;
  String? get endTime => _endTime;

  double? get latitude => _latitude;
  double? get longitude => _longitude;
  String? get locationAddress => _locationAddress;

  List<String> get selectedDays => _selectedDays;
  String get subscriptionType => _subscriptionType;

  List<Map<String, dynamic>> get cities => _cities;
  List<Map<String, dynamic>> get districts => _districts;
  List<Map<String, dynamic>> get schools => _schools;

  bool get showEndTime => _tripType == 'اياب' || _tripType == 'ذهاب وعودة';
  bool get showBothTimes => _tripType == 'ذهاب وعودة';

  void loadForEdit(Map<String, dynamic> request) {
    _isEditMode = true;
    _editRequestId = request['id'] as String?;
    _fullNameController.text = request['student_name'] as String? ?? '';
    _educationLevelId = request['student_education_level'] as String?;
    _schoolId = request['student_school_id'] as String?;
    _cityId = request['city_id'] as String?;
    _districtId = request['district_id'] as String?;
    _tripType = request['trip_type'] as String? ?? 'ذهاب وعودة';
    _subscriptionType = request['subscription_type'] as String? ?? 'شهري';
    _latitude = (request['latitude'] as num?)?.toDouble();
    _longitude = (request['longitude'] as num?)?.toDouble();
    _currentStep = 0;
    notifyListeners();
  }

  Future<void> loadCities() async {
    try {
      final response = await _client.rpc('get_cities');
      _cities = (response as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadDistricts(String cityId) async {
    try {
      final response = await _client.rpc(
        'get_districts_by_city',
        params: {'p_city_id': cityId},
      );
      _districts = (response as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadSchools(String districtId) async {
    try {
      final response = await _client.rpc(
        'get_schools_by_district',
        params: {'p_district_id': districtId},
      );
      _schools = (response as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      notifyListeners();
    } catch (_) {
      try {
        final response = await _client.rpc(
          'get_schools_by_city',
          params: {'p_city_id': _cityId},
        );
        _schools = (response as List)
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        notifyListeners();
      } catch (_) {}
    }
  }

  void setChildImage(String path) {
    _childImagePath = path;
    notifyListeners();
  }

  void setGender(String? gender) {
    _gender = gender;
    notifyListeners();
  }

  void setEducationLevel(String? id) {
    _educationLevelId = id;
    notifyListeners();
  }

  void setTripType(String type) {
    _tripType = type;
    if (type == 'ذهاب') {
      _endTime = null;
    }
    notifyListeners();
  }

  void setCity(String? id) {
    _cityId = id;
    _districtId = null;
    _schoolId = null;
    _districts = [];
    _schools = [];
    if (id != null) loadDistricts(id);
    notifyListeners();
  }

  void setDistrict(String? id) {
    _districtId = id;
    _schoolId = null;
    _schools = [];
    if (id != null) loadSchools(id);
    notifyListeners();
  }

  void setSchool(String? id) {
    _schoolId = id;
    notifyListeners();
  }

  void setStartTime(String? time) {
    _startTime = time;
    notifyListeners();
  }

  void setEndTime(String? time) {
    _endTime = time;
    notifyListeners();
  }

  void setLocation(double lat, double lng, {String? address}) {
    _latitude = lat;
    _longitude = lng;
    _locationAddress = address;
    notifyListeners();
  }

  void toggleDay(String day) {
    if (_selectedDays.contains(day)) {
      _selectedDays.remove(day);
    } else {
      _selectedDays.add(day);
    }
    notifyListeners();
  }

  void setSubscriptionType(String type) {
    _subscriptionType = type;
    notifyListeners();
  }

  void nextStep() {
    if (_currentStep < steps.length - 1) {
      _currentStep++;
      if (_currentStep == 2) loadCities();
      notifyListeners();
    }
  }

  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  bool validateStep(int step) {
    switch (step) {
      case 0:
        return true;
      case 1:
        return _fullNameController.text.trim().isNotEmpty;
      case 2:
        return _schoolId != null;
      case 3:
        return _startTime != null &&
            (!showEndTime || _endTime != null) &&
            _selectedDays.isNotEmpty;
      case 4:
        return true;
      default:
        return false;
    }
  }

  Future<bool> submit({
    required String requesterPhone,
    required int requesterTypeId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = {
        'p_requester_phone': requesterPhone,
        'p_requester_type_id': requesterTypeId,
        'p_subscription_type': _subscriptionType,
        'p_student_name': _fullNameController.text.trim(),
        'p_student_education_level': _educationLevelId,
        'p_student_school_id': _schoolId,
        'p_city_id': _cityId,
        'p_district_id': _districtId,
        'p_trip_type': _tripType,
        'p_latitude': _latitude,
        'p_longitude': _longitude,
        'p_notes': _buildNotes(),
      };

      final response = await _client.rpc('submit_request', params: params);
      final data = response is Map
          ? Map<String, dynamic>.from(response)
          : jsonDecode(response as String) as Map<String, dynamic>;

      if (data['success'] == true) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = data['error'] as String? ?? 'فشل إرسال الطلب';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateRequest() async {
    if (_editRequestId == null) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final params = {
        'p_id': _editRequestId,
        'p_student_name': _fullNameController.text.trim(),
        'p_student_education_level': _educationLevelId,
        'p_student_school_id': _schoolId,
        'p_city_id': _cityId,
        'p_district_id': _districtId,
        'p_trip_type': _tripType,
        'p_subscription_type': _subscriptionType,
        'p_latitude': _latitude,
        'p_longitude': _longitude,
        'p_notes': _buildNotes(),
      };

      final response = await _client.rpc('update_request', params: params);
      final data = response is Map
          ? Map<String, dynamic>.from(response)
          : jsonDecode(response as String) as Map<String, dynamic>;

      if (data['success'] == true) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = data['error'] as String? ?? 'فشل تحديث الطلب';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  String _buildNotes() {
    final parts = <String>[];
    if (_startTime != null) parts.add('وقت الحضور: $_startTime');
    if (_endTime != null && showEndTime) parts.add('وقت الانصراف: $_endTime');
    if (_selectedDays.isNotEmpty)
      parts.add('أيام: ${_selectedDays.join("، ")}');
    if (_locationAddress != null) parts.add('الموقع: $_locationAddress');
    return parts.join(' | ');
  }

  void reset() {
    _currentStep = 0;
    _isEditMode = false;
    _editRequestId = null;
    _childImagePath = null;
    _gender = null;
    _fullNameController.clear();
    _educationLevelId = null;
    _cityId = null;
    _districtId = null;
    _schoolId = null;
    _tripType = 'ذهاب وعودة';
    _startTime = null;
    _endTime = null;
    _latitude = null;
    _longitude = null;
    _locationAddress = null;
    _selectedDays = [];
    _subscriptionType = 'شهري';
    _cities = [];
    _districts = [];
    _schools = [];
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    super.dispose();
  }
}
