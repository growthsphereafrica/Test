import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../config/constants.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String type;
  final bool read;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.read,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      type: json['type'] ?? 'info',
      read: json['read'] ?? false,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}

final notificationsProvider = StateNotifierProvider<NotificationsNotifier, AsyncValue<List<AppNotification>>>((ref) {
  return NotificationsNotifier();
});

class NotificationsNotifier extends StateNotifier<AsyncValue<List<AppNotification>>> {
  Timer? _pollTimer;
  DateTime? _lastFetchAt;

  NotificationsNotifier() : super(const AsyncValue.loading()) {
    loadNotifications();
    _startPolling();
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(AppConstants.pollingInterval, (_) => pollNew());
  }

  Future<void> loadNotifications() async {
    try {
      final response = await ApiClient.instance.get(ApiEndpoints.notifications);
      final items = response is List ? response : (response['data'] ?? []);
      final list = (items as List).map((json) => AppNotification.fromJson(json)).toList();
      state = AsyncValue.data(list);
      _lastFetchAt = DateTime.now().toUtc();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> pollNew() async {
    if (_lastFetchAt == null) return;
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.notifications,
        queryParameters: {'since': _lastFetchAt!.toIso8601String()},
      );
      final items = response is List ? response : (response['data'] ?? []);
      if (items is List && items.isNotEmpty) {
        final newItems = items.map((json) => AppNotification.fromJson(json)).toList();
        state.whenData((existing) {
          final merged = <String, AppNotification>{};
          for (final n in existing) {
            merged[n.id] = n;
          }
          for (final n in newItems) {
            merged[n.id] = n;
          }
          final sorted = merged.values.toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          state = AsyncValue.data(sorted);
        });
      }
      _lastFetchAt = DateTime.now().toUtc();
    } catch (_) {}
  }

  Future<void> markRead(String id) async {
    try {
      await ApiClient.instance.put('${ApiEndpoints.notifications}/$id/read');
      state.whenData((list) {
        state = AsyncValue.data([
          for (final n in list)
            if (n.id == id) AppNotification(id: n.id, title: n.title, body: n.body, type: n.type, read: true, createdAt: n.createdAt) else n,
        ]);
      });
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    try {
      await ApiClient.instance.put(ApiEndpoints.notificationsReadAll);
      state.whenData((list) {
        state = AsyncValue.data([
          for (final n in list)
            AppNotification(id: n.id, title: n.title, body: n.body, type: n.type, read: true, createdAt: n.createdAt),
        ]);
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
