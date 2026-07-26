import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../providers/transaction_provider.dart';

class RecordSalesDetailsScreen extends ConsumerStatefulWidget {
  final String selectedType;

  const RecordSalesDetailsScreen({super.key, required this.selectedType});

  @override
  ConsumerState<RecordSalesDetailsScreen> createState() => _RecordSalesDetailsScreenState();
}

class _RecordSalesDetailsScreenState extends ConsumerState<RecordSalesDetailsScreen> {
  final _priceController = TextEditingController();
  final _qtyController = TextEditingController();

  void _saveSale() {
    final priceStr = _priceController.text.trim();
    final qtyStr = _qtyController.text.trim();

    if (priceStr.isEmpty || qtyStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter price and quantity')),
      );
      return;
    }

    final price = double.tryParse(priceStr) ?? 0.0;
    final qty = int.tryParse(qtyStr) ?? 1;
    final total = price * qty;

    ref.read(transactionProvider.notifier).addTransaction(
          type: 'income',
          amount: total,
          description: widget.selectedType == 'Pick type' ? 'Sale' : widget.selectedType,
          category: 'Sales',
          source: 'manual',
          rawText: 'Sales $total',
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✓ Sale saved: GH₵${total.toStringAsFixed(2)}'),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );

    // Pop back to home (2 pops: one for details screen, one for sales screen back to shell)
    Navigator.pop(context);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _priceController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppTheme.primaryGreen,
        title: const Text(
          'Twerɛ nneɛma a woatɔn / Sales',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Enter quantity & price of item you just sold',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 24),
            const Text(
              'Price / Boɔ (GH₵)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'e.g. 50',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Quantity / Dodoɔ',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _qtyController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'e.g. 2',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
            ),
            const SizedBox(height: 48),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _priceController.clear();
                      _qtyController.clear();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF475569),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('2 POPA / CLEAR', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveSale,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('1 SIE / SAVE', style: TextStyle(fontWeight: FontWeight.bold)),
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
