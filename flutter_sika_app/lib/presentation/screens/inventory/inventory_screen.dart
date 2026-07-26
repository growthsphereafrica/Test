import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/inventory_provider.dart';
import '../../widgets/sika/guided_voice_sheet.dart';
import 'add_stock_photo_screen.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final String _searchQuery = '';
  bool _voiceStockOpen = false;

  void _showAddItemDialog(BuildContext context, WidgetRef ref) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AddStockPhotoScreen()));
  }

  void _submitVoiceStock(GuidedResult result) {
    final itemName = result.itemName;
    final qty = result.qty;
    final costPerUnit = result.costPerUnit;
    if (itemName == null || qty == null || qty <= 0) return;

    final notifier = ref.read(inventoryProvider.notifier);
    final currentItems = ref.read(inventoryProvider).valueOrNull ?? [];
    final existing = currentItems.where((i) =>
        i.name.toLowerCase() == itemName.toLowerCase()).firstOrNull;

    if (existing != null) {
      notifier.adjustStock(existing.id, qty.toDouble());
      if (costPerUnit != null) {
        notifier.updateCost(existing.id, costPerUnit);
      }
    } else {
      notifier.addItem(name: itemName, unit: 'pcs', costPerUnit: costPerUnit);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✓ Stock added: $itemName × $qty'),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final invState = ref.watch(inventoryProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppTheme.primaryGreen,
        title: const Text('STOCK / INVENTORY'),
        actions: [
          IconButton(
            icon: const Icon(Icons.mic, color: Colors.white),
            onPressed: () => setState(() => _voiceStockOpen = true),
            tooltip: 'Voice Stock Entry',
          ),
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _showAddItemDialog(context, ref),
            tooltip: 'Add Stock',
          ),
        ],
      ),
      body: Stack(
        children: [
          invState.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
            data: (items) {
              final filtered = _searchQuery.isEmpty
                  ? items
                  : items.where((item) =>
                      item.name.toLowerCase().contains(_searchQuery.toLowerCase()))
                      .toList();

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Bar matching Image 2
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: AppTheme.primaryGreen,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Text('2', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'STOCK/INVENTORY',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
                            ),
                          ],
                        ),
                        const Text(
                          'KASA/STOCK',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8), letterSpacing: 1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Big Action Button: 1 + KYERƐW / Type matching Image 2
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AddStockPhotoScreen()),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryGreen,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('1 ', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white)),
                            Icon(Icons.add, size: 22, color: Colors.white),
                            SizedBox(width: 6),
                            Text('KYERƐW / Type', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Recent Stock Header matching Image 2
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Stock a woaka ho / Recent Stock',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
                        ),
                        Text(
                          '${items.length} total · 4/page',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Recent Stock Cards List matching Image 2
                    filtered.isEmpty
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: const Center(
                              child: Text(
                                'No stock items added yet',
                                style: TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              final stock = item.currentStock;
                              final cost = item.costPerUnit ?? 0.0;
                              final total = stock * cost;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.02),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    // Circular thumbnail avatar matching Image 2
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFF1F5F9),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Center(
                                        child: Icon(Icons.inventory_2_outlined, color: AppTheme.primaryGreen, size: 24),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w900,
                                              color: Color(0xFF1E293B),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          const Text(
                                            'Fri, 26 Jun, 02:13 pm · Stock in',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Color(0xFF94A3B8),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '+${stock.toStringAsFixed(0)}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF1E293B),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          Formatters.formatMoney(total),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                    const SizedBox(height: 16),

                    // Pagination bar matching Image 2
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Icon(Icons.chevron_left, size: 20, color: Color(0xFF64748B)),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            '1 / 5',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                          ),
                        ),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Icon(Icons.chevron_right, size: 20, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          GuidedVoiceSheet(
            mode: GuidedMode.stock,
            open: _voiceStockOpen,
            onOpenChange: (v) => setState(() => _voiceStockOpen = v),
            onComplete: _submitVoiceStock,
          ),
        ],
      ),
    );
  }
}
