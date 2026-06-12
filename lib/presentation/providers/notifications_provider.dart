import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppNotification {
  final String id;
  final String? userId;
  final String? type;
  final String title;
  final String body;
  final bool isRead;
  final String? relatedId;
  final String? relatedType;
  final DateTime? createdAt;

  AppNotification({
    required this.id,
    this.userId,
    this.type,
    required this.title,
    required this.body,
    this.isRead = false,
    this.relatedId,
    this.relatedType,
    this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        userId: json['user_id'] as String?,
        type: json['type'] as String?,
        title: json['title'] as String,
        body: json['body'] as String,
        isRead: json['is_read'] as bool? ?? false,
        relatedId: json['related_id'] as String?,
        relatedType: json['related_type'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'] as String)
            : null,
      );
}

class NotificationsProvider extends ChangeNotifier {
  final SupabaseClient _client;
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;

  NotificationsProvider(this._client);

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadNotifications({String? userId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      dynamic queryBuilder = _client.from('notifications').select('*');
      if (userId != null) queryBuilder = queryBuilder.eq('user_id', userId);
      queryBuilder = queryBuilder.order('created_at', ascending: false);
      final data = await queryBuilder as List;
      _notifications = data
          .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (userId != null) {
        final unread = await _client
            .from('notifications')
            .select('id')
            .eq('user_id', userId)
            .eq('is_read', false);
        _unreadCount = unread.length;
      }
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    await _client.from('notifications').update({'is_read': true}).eq('id', id);
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = AppNotification(
        id: _notifications[index].id,
        userId: _notifications[index].userId,
        type: _notifications[index].type,
        title: _notifications[index].title,
        body: _notifications[index].body,
        isRead: true,
        relatedId: _notifications[index].relatedId,
        relatedType: _notifications[index].relatedType,
        createdAt: _notifications[index].createdAt,
      );
      _unreadCount = (_unreadCount - 1).clamp(0, _unreadCount);
      notifyListeners();
    }
  }

  Future<void> markAllAsRead(String userId) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId)
        .eq('is_read', false);
    _unreadCount = 0;
    notifyListeners();
  }
}
