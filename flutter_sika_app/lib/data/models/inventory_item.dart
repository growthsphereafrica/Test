class InventoryItemModel {
  final String id;
  final String name;
  final String unit;
  final double? costPerUnit;
  final String userId;
  final DateTime createdAt;
  final double currentStock;

  InventoryItemModel({
    required this.id,
    required this.name,
    required this.unit,
    this.costPerUnit,
    required this.userId,
    required this.createdAt,
    this.currentStock = 0.0,
  });

  factory InventoryItemModel.fromJson(Map<String, dynamic> json, {double stock = 0.0}) {
    return InventoryItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      unit: json['unit'] as String? ?? 'pcs',
      costPerUnit: json['cost_per_unit'] != null ? (json['cost_per_unit'] as num).toDouble() : null,
      userId: json['user_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      currentStock: stock,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'unit': unit,
      'cost_per_unit': costPerUnit,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class StockMoveModel {
  final String id;
  final String itemId;
  final double qtyDelta;
  final String userId;
  final DateTime createdAt;

  StockMoveModel({
    required this.id,
    required this.itemId,
    required this.qtyDelta,
    required this.userId,
    required this.createdAt,
  });

  factory StockMoveModel.fromJson(Map<String, dynamic> json) {
    return StockMoveModel(
      id: json['id'] as String,
      itemId: json['item_id'] as String,
      qtyDelta: (json['qty_delta'] as num).toDouble(),
      userId: json['user_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'item_id': itemId,
      'qty_delta': qtyDelta,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
