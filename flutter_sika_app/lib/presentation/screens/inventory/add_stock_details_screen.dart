import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../core/utils/platform_file.dart';
import '../../../providers/inventory_provider.dart';

class AddStockDetailsScreen extends ConsumerStatefulWidget {
  final String? imagePath;

  const AddStockDetailsScreen({super.key, this.imagePath});

  @override
  ConsumerState<AddStockDetailsScreen> createState() => _AddStockDetailsScreenState();
}

class _AddStockDetailsScreenState extends ConsumerState<AddStockDetailsScreen> {
  final TextEditingController _nameController = TextEditingController(text: 'Item / Adɛɛ');
  final TextEditingController _qtyController = TextEditingController(text: '10');
  final TextEditingController _costController = TextEditingController();

  void _clearInputs() {
    setState(() {
      _qtyController.clear();
      _costController.clear();
    });
  }

  void _saveStock() {
    final qty = double.tryParse(_qtyController.text) ?? 1;
    final cost = double.tryParse(_costController.text) ?? 0;
    final name = _nameController.text.trim().isEmpty ? 'Item / Adɛɛ' : _nameController.text.trim();

    final notifier = ref.read(inventoryProvider.notifier);
    final items = ref.read(inventoryProvider).valueOrNull ?? [];
    final existing = items.where((i) => i.name.toLowerCase() == name.toLowerCase()).firstOrNull;

    if (existing != null) {
      notifier.adjustStock(existing.id, qty);
      if (cost > 0) {
        notifier.updateCost(existing.id, cost);
      }
    } else {
      notifier.addItem(name: name, unit: 'pcs', costPerUnit: cost > 0 ? cost : null);
      final updatedItems = ref.read(inventoryProvider).valueOrNull ?? [];
      final newItem = updatedItems.where((i) => i.name.toLowerCase() == name.toLowerCase()).lastOrNull;
      if (newItem != null && qty > 1) {
        notifier.adjustStock(newItem.id, qty - 1);
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✓ Stock saved successfully!'),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );

    // Navigate back to Stock screen
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppTheme.primaryGreen,
        title: const Text('Add Stock / Kyerɛw Stock'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Navigation sub-header matching Image 4
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Row(
                      children: [
                        Text('0', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_back, size: 14),
                        SizedBox(width: 2),
                        Text('San kɔ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                const Text(
                  'Kyerɛw Stock / Add Stock',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
                ),
                const Text(
                  'STK #1',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Captured / Selected Photo Banner matching Image 4
            Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.grey[200],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: widget.imagePath != null && widget.imagePath!.isNotEmpty
                    ? buildFileImage(
                        widget.imagePath!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      )
                    : Image.asset(
                        'assets/images/market_trader.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppTheme.primaryGreen.withValues(alpha: 0.2),
                          child: const Center(
                            child: Icon(Icons.inventory_2, size: 60, color: AppTheme.primaryGreen),
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 12),

            // Example Pill Badge matching Image 4
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Nhwɛsoɔ / Example — 10 qty, GHS 25 cost',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF475569),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Item Name Input
            const Text(
              'Item Name / Nneɛma Din',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: 'e.g. Rice 50kg',
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Inputs Row: 1 Qty & 2 Cost matching Image 4
            Row(
              children: [
                // Field 1: Qty
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryGreen,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text('1', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text('Dodoɔ / Qty', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _qtyController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
                        decoration: InputDecoration(
                          hintText: '10',
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Field 2: Cost
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE2E8F0),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text('2', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 13)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text('Boɔ / Cost (GHS)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _costController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
                        decoration: InputDecoration(
                          hintText: 'GHS',
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Action Buttons: 1 SIE/SAVE & 2 POPA/CLEAR matching Image 4
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveStock,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('1 ', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                        Text('SIE/SAVE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _clearInputs,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEEEEEE),
                      foregroundColor: const Color(0xFF1E293B),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('2 ', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF1E293B))),
                        Text('POPA/CLEAR', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF1E293B))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
