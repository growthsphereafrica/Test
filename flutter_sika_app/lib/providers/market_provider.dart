import 'package:flutter_riverpod/flutter_riverpod.dart';

class MarketItem {
  final String id;
  final String name;
  final double price;
  final String type; // 'photo' or 'video'
  final String url;
  final String sellerName;
  final String sellerPhone;
  final DateTime createdAt;

  MarketItem({
    required this.id,
    required this.name,
    required this.price,
    required this.type,
    required this.url,
    required this.sellerName,
    required this.sellerPhone,
    required this.createdAt,
  });
}

class MarketNotifier extends AsyncNotifier<List<MarketItem>> {
  @override
  Future<List<MarketItem>> build() async {
    // Initial dummy data to populate the Marketplace
    return [
      MarketItem(
        id: '1',
        name: 'Rice',
        price: 100.0,
        type: 'photo',
        url: '', // Empty means use placeholder
        sellerName: 'John Doe',
        sellerPhone: '0244123456',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      MarketItem(
        id: '2',
        name: 'Phone Case',
        price: 4.0,
        type: 'photo',
        url: '',
        sellerName: 'Jane Smith',
        sellerPhone: '0244123456',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      MarketItem(
        id: '3',
        name: 'Stock 1',
        price: 20.0,
        type: 'photo',
        url: '',
        sellerName: 'Bob Builder',
        sellerPhone: '0244123456',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      MarketItem(
        id: '4',
        name: 'Rice 50kg',
        price: 26.0,
        type: 'photo',
        url: '',
        sellerName: 'Alice Green',
        sellerPhone: '0244123456',
        createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      ),
    ];
  }

  Future<void> addMarketItem({
    required String name,
    required double price,
    required String type,
    required String url,
  }) async {
    final newItem = MarketItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      price: price,
      type: type,
      url: url,
      sellerName: 'Me',
      sellerPhone: '0244000000',
      createdAt: DateTime.now(),
    );

    final currentState = state.valueOrNull ?? [];
    state = AsyncValue.data([newItem, ...currentState]);
  }
}

final marketProvider = AsyncNotifierProvider<MarketNotifier, List<MarketItem>>(() {
  return MarketNotifier();
});
