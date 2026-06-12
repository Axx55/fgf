import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RequestData {
  final String id;
  final String requesterPhone;
  final int requesterTypeId;
  final String? subscriptionType;
  final String? studentName;
  final String? studentEducationLevel;
  final String? studentSchoolId;
  final String? cityId;
  final String? districtId;
  final String? notes;
  final String status;
  final String? adminPhone;
  final double? subscriptionAmount;
  final String? rejectionReason;
  final String? tripType;
  final double? latitude;
  final double? longitude;
  final DateTime? createdAt;

  RequestData({
    required this.id,
    required this.requesterPhone,
    required this.requesterTypeId,
    this.subscriptionType,
    this.studentName,
    this.studentEducationLevel,
    this.studentSchoolId,
    this.cityId,
    this.districtId,
    this.notes,
    required this.status,
    this.adminPhone,
    this.subscriptionAmount,
    this.rejectionReason,
    this.tripType,
    this.latitude,
    this.longitude,
    this.createdAt,
  });

  factory RequestData.fromJson(Map<String, dynamic> json) => RequestData(
    id: json['id'] as String,
    requesterPhone: json['requester_phone'] as String,
    requesterTypeId: json['requester_type_id'] as int,
    subscriptionType: json['subscription_type'] as String?,
    studentName: json['student_name'] as String?,
    studentEducationLevel: json['student_education_level'] as String?,
    studentSchoolId: json['student_school_id'] as String?,
    cityId: json['city_id'] as String?,
    districtId: json['district_id'] as String?,
    notes: json['notes'] as String?,
    status: json['status'] as String,
    adminPhone: json['admin_phone'] as String?,
    subscriptionAmount: (json['subscription_amount'] as num?)?.toDouble(),
    rejectionReason: json['rejection_reason'] as String?,
    tripType: json['trip_type'] as String?,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    createdAt: json['created_at'] != null
        ? DateTime.tryParse(json['created_at'] as String)
        : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'requester_phone': requesterPhone,
    'requester_type_id': requesterTypeId,
    'subscription_type': subscriptionType,
    'student_name': studentName,
    'student_education_level': studentEducationLevel,
    'student_school_id': studentSchoolId,
    'city_id': cityId,
    'district_id': districtId,
    'notes': notes,
    'status': status,
    'admin_phone': adminPhone,
    'subscription_amount': subscriptionAmount,
    'rejection_reason': rejectionReason,
    'trip_type': tripType,
    'latitude': latitude,
    'longitude': longitude,
    'created_at': createdAt?.toIso8601String(),
  };
}

class RequestsProvider extends ChangeNotifier {
  final SupabaseClient _client;
  List<RequestData> _requests = [];
  bool _isLoading = false;
  String? _error;

  RequestsProvider(this._client);

  List<RequestData> get requests => _requests;
  bool get isLoading => _isLoading;
  String? get error => _error;

  RequestData? getRequestById(String id) {
    try {
      return _requests.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadRequests({String? phone}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _client.rpc(
        'get_client_requests',
        params: {'p_phone': phone ?? ''},
      );
      final list = response as List;
      _requests = list
          .map((e) => RequestData.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> submitRequest({
    required String requesterPhone,
    required int requesterTypeId,
    required String subscriptionType,
    String? studentName,
    String? studentEducationLevel,
    String? studentSchoolId,
    String? cityId,
    String? districtId,
    String? tripType,
    double? latitude,
    double? longitude,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _client.rpc(
        'submit_request',
        params: {
          'p_requester_phone': requesterPhone,
          'p_requester_type_id': requesterTypeId,
          'p_subscription_type': subscriptionType,
          'p_student_name': studentName,
          'p_student_education_level': studentEducationLevel,
          'p_student_school_id': studentSchoolId,
          'p_city_id': cityId,
          'p_district_id': districtId,
          'p_trip_type': tripType,
          'p_latitude': latitude,
          'p_longitude': longitude,
          'p_notes': notes,
        },
      );
      final data = response is Map
          ? Map<String, dynamic>.from(response)
          : jsonDecode(response as String) as Map<String, dynamic>;
      if (data['success'] == true) {
        await loadRequests(phone: requesterPhone);
      }
      _isLoading = false;
      notifyListeners();
      return data;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<bool> updateRequest(String id, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final params = {
        'p_id': id,
        'p_student_name': data['student_name'],
        'p_student_education_level': data['student_education_level'],
        'p_student_school_id': data['student_school_id'],
        'p_city_id': data['city_id'],
        'p_district_id': data['district_id'],
        'p_trip_type': data['trip_type'],
        'p_subscription_type': data['subscription_type'],
        'p_latitude': data['latitude'],
        'p_longitude': data['longitude'],
        'p_notes': data['notes'],
      };
      final response = await _client.rpc('update_request', params: params);
      final result = response is Map
          ? Map<String, dynamic>.from(response)
          : jsonDecode(response as String) as Map<String, dynamic>;
      if (result['success'] == true) {
        final phone = _requests.isNotEmpty
            ? _requests.first.requesterPhone
            : null;
        if (phone != null) await loadRequests(phone: phone);
      }
      _isLoading = false;
      notifyListeners();
      return result['success'] == true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteRequest(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await _client.rpc(
        'delete_request',
        params: {'p_id': id},
      );
      final result = response is Map
          ? Map<String, dynamic>.from(response)
          : jsonDecode(response as String) as Map<String, dynamic>;
      if (result['success'] == true) {
        _requests.removeWhere((r) => r.id == id);
      }
      _isLoading = false;
      notifyListeners();
      return result['success'] == true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
