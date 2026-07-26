import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../config/constants.dart';
import '../data/models/inventory_item.dart';

final inventoryProvider = StateNotifierProvider<InventoryNotifier, AsyncValue<List<InventoryItemModel>>>((ref) {
  return InventoryNotifier();
});

class InventoryNotifier extends StateNotifier<AsyncValue<List<InventoryItemModel>>> {
  Timer? _pollTimer;
  DateTime? _lastFetchAt;

  InventoryNotifier() : super(const AsyncValue.loading()) {
    loadInventory();
    _startPolling();
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(AppConstants.pollingIntervalSlow, (_) => pollNew());
  }

  Future<void> loadInventory() async {
    state = const AsyncValue.loading();
    try {
      final response = await ApiClient.instance.get(ApiEndpoints.inventory);
      final items = response is List ? response : (response['data'] ?? []);
      final list = (items as List).map((json) => InventoryItemModel.fromJson(json)).toList();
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
        ApiEndpoints.inventory,
        queryParameters: {'since': _lastFetchAt!.toIso8601String()},
      );
      final items = response is List ? response : (response['data'] ?? []);
      if (items is List && items.isNotEmpty) {
        final newItems = items.map((json) => InventoryItemModel.fromJson(json)).toList();
        state.whenData((existing) {
          final merged = <String, InventoryItemModel>{};
          for (final item in existing) {
            merged[item.id] = item;
          }
          for (final item in newItems) {
            merged[item.id] = item;
          }
          state = AsyncValue.data(merged.values.toList()..sort((a, b) => a.name.compareTo(b.name)));
        });
      }
      _lastFetchAt = DateTime.now().toUtc();
    } catch (_) {}
  }

  Future<InventoryItemModel?> addItem({
    required String name,
    required String unit,
    double? costPerUnit,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.inventory,
        body: {
          'name': name,
          'unit': unit,
          if (costPerUnit != null) 'cost_per_unit': costPerUnit,
        },
      );
      final item = InventoryItemModel.fromJson(response);
      state.whenData((list) {
        state = AsyncValue.data([item, ...list]);
      });
      return item;
    } catch (e) {
      return null;
    }
  }

  Future<void> adjustStock(String id, double qtyDelta) async {
    await addStockMove(itemId: id, qtyDelta: qtyDelta);
  }

  Future<void> updateCost(String id, double costPerUnit) async {
    try {
      await ApiClient.instance.put(
        '${ApiEndpoints.inventory}/$id',
        body: {'cost_per_unit': costPerUnit},
      );
      await loadInventory();
    } catch (_) {}
  }

  Future<void> addStockMove({
    required String itemId,
    required double qtyDelta,
  }) async {
    try {
      await ApiClient.instance.post(
        ApiEndpoints.inventoryMoves,
        body: {
          'item_id': itemId,
          'qty_delta': qtyDelta,
        },
      );
      await loadInventory();
    } catch (_) {}
  }

  Future<void> deleteItem(String id) async {
    try {
      await ApiClient.instance.delete('${ApiEndpoints.inventory}/$id');
    } catch (_) {}
    state.whenData((list) {
      state = AsyncValue.data(list.where((item) => item.id != id).toList());
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
