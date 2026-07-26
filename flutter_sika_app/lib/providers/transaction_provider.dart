import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../config/constants.dart';
import '../data/models/transaction.dart';

final transactionProvider = StateNotifierProvider<TransactionNotifier, AsyncValue<List<TransactionModel>>>((ref) {
  return TransactionNotifier();
});

class TransactionNotifier extends StateNotifier<AsyncValue<List<TransactionModel>>> {
  Timer? _pollTimer;
  DateTime? _lastFetchAt;

  TransactionNotifier() : super(const AsyncValue.loading()) {
    loadTransactions();
    _startPolling();
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(AppConstants.pollingInterval, (_) => pollNew());
  }

  Future<void> loadTransactions() async {
    state = const AsyncValue.loading();
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.transactions,
        queryParameters: {'per_page': '500'},
      );

      final items = response is List ? response : (response['data'] ?? []);
      final list = (items as List).map((json) => TransactionModel.fromJson(json)).toList();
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
        ApiEndpoints.transactions,
        queryParameters: {
          'since': _lastFetchAt!.toIso8601String(),
          'per_page': '500',
        },
      );

      final items = response is List ? response : (response['data'] ?? []);
      if (items is List && items.isNotEmpty) {
        final newItems = items.map((json) => TransactionModel.fromJson(json)).toList();
        state.whenData((existing) {
          final merged = <String, TransactionModel>{};
          for (final tx in existing) {
            merged[tx.id] = tx;
          }
          for (final tx in newItems) {
            merged[tx.id] = tx;
          }
          final sorted = merged.values.toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          state = AsyncValue.data(sorted);
        });
      }
      _lastFetchAt = DateTime.now().toUtc();
    } catch (_) {}
  }

  Future<TransactionModel?> addTransaction({
    required double amount,
    required String type,
    String? category,
    String? description,
    String? rawText,
    String? source,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.transactions,
        body: {
          'amount': amount,
          'type': type,
          if (category != null) 'category': category,
          if (description != null) 'description': description,
          if (rawText != null) 'raw_text': rawText,
          'source': source ?? 'manual',
        },
      );

      final newTx = TransactionModel.fromJson(response);
      state.whenData((list) {
        state = AsyncValue.data([newTx, ...list]);
      });
      return newTx;
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await ApiClient.instance.delete('${ApiEndpoints.transactions}/$id');
    } catch (_) {}
    state.whenData((list) {
      state = AsyncValue.data(list.where((tx) => tx.id != id).toList());
    });
  }

  Future<void> clearAll() async {
    try {
      await ApiClient.instance.delete(ApiEndpoints.transactions);
    } catch (_) {}
    state = const AsyncValue.data([]);
  }

  double get totalSales => (state.valueOrNull ?? [])
      .where((tx) => tx.type == 'sale' || tx.type == 'income')
      .fold(0.0, (sum, tx) => sum + tx.amount);

  double get totalCosts => (state.valueOrNull ?? [])
      .where((tx) => tx.type == 'cost' || tx.type == 'expense')
      .fold(0.0, (sum, tx) => sum + tx.amount);

  double get profit => totalSales - totalCosts;

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
