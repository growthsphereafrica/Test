import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../core/utils/text_parser.dart';
import '../../../providers/transaction_provider.dart';
import '../../widgets/sika/guided_voice_sheet.dart';

class RecordScreen extends ConsumerStatefulWidget {
  final String initialType;

  const RecordScreen({super.key, this.initialType = 'expense'});

  @override
  ConsumerState<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends ConsumerState<RecordScreen> {
  final TextEditingController _textController = TextEditingController();
  String _selectedCategory = 'Other';
  bool _voiceOpen = false;

  final List<Map<String, dynamic>> _categories = const [
    {'name': 'Transport', 'icon': Icons.directions_bus_outlined},
    {'name': 'Fuel', 'icon': Icons.local_gas_station_outlined},
    {'name': 'Rent', 'icon': Icons.home_outlined},
    {'name': 'Electricity', 'icon': Icons.flash_on_outlined},
    {'name': 'Water', 'icon': Icons.water_drop_outlined},
    {'name': 'Airtime', 'icon': Icons.phone_android_outlined},
    {'name': 'Stock', 'icon': Icons.inventory_2_outlined},
    {'name': 'Food', 'icon': Icons.restaurant_outlined},
    {'name': 'Salary', 'icon': Icons.account_balance_wallet_outlined},
    {'name': 'Repairs', 'icon': Icons.build_outlined},
    {'name': 'Packaging', 'icon': Icons.inventory_outlined},
    {'name': 'Other', 'icon': Icons.more_horiz_outlined},
  ];

  void _clearInputs() {
    setState(() {
      _textController.clear();
      _selectedCategory = 'Other';
    });
  }

  void _saveCost() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final parsed = TextParser.parse(text: text, type: 'expense');
    final amount = parsed.amount;
    final item = parsed.description.isEmpty ? text : parsed.description;

    ref.read(transactionProvider.notifier).addTransaction(
      type: 'expense',
      amount: amount,
      description: item,
      category: _selectedCategory,
      source: 'typed',
      rawText: text,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✓ Cost saved: $item — GH₵${amount.toStringAsFixed(2)}'),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );

    _clearInputs();
  }

  @override
  Widget build(BuildContext context) {
    final isSale = widget.initialType == 'income';
    final transactionsState = ref.watch(transactionProvider);
    final transactions = transactionsState.valueOrNull ?? [];
    final recentCosts = transactions.where((t) => t.type == 'expense').toList();

    final parsed = TextParser.parse(text: _textController.text, type: 'expense');

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppTheme.primaryGreen,
        title: Text(isSale ? 'Record Sales / Tɔn' : 'Record Cost / Ka'),
        actions: [
          IconButton(
            icon: const Icon(Icons.mic, color: Colors.white),
            onPressed: () => setState(() => _voiceOpen = true),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header matching Image 5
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
                          child: Center(
                            child: Text(
                              isSale ? '4' : '3',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isSale ? 'Twerɛ nneɛma a woatɔn / Sales' : 'Twerɛ ka a wobo / Cost',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
                        ),
                      ],
                    ),
                    const Text(
                      'KASA/RECORD',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8), letterSpacing: 1),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Section 1: YI EXPENSE / PICK EXPENSE matching Image 5
                const Text(
                  'YI EXPENSE / PICK EXPENSE',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF64748B), letterSpacing: 1),
                ),
                const SizedBox(height: 10),

                // 12 Category Buttons Grid matching Image 5
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = _selectedCategory == cat['name'];
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat['name']),
                      child: Column(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isSelected ? AppTheme.primaryGreen : Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? AppTheme.primaryGreen : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Icon(
                              cat['icon'],
                              size: 18,
                              color: isSelected ? Colors.white : const Color(0xFF475569),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            cat['name'],
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                              color: isSelected ? AppTheme.primaryGreen : const Color(0xFF64748B),
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Section 2: TYPE REQUEST matching Image 5
                const Text(
                  'TYPE REQUEST',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF64748B), letterSpacing: 1),
                ),
                const SizedBox(height: 6),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: TextField(
                    controller: _textController,
                    onChanged: (val) => setState(() {}),
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Transport 20',
                      hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      suffixIcon: Icon(Icons.edit_outlined, color: Color(0xFF94A3B8), size: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Type something',
                  style: TextStyle(fontSize: 11, color: AppTheme.expenseRed, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 14),

                // Section 3: Summary Box (ITEM | AMOUNT | CATEGORY) matching Image 5
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('ITEM', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8))),
                            const SizedBox(height: 2),
                            Text(
                              parsed.description.isNotEmpty ? parsed.description : '—',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('AMOUNT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8))),
                            const SizedBox(height: 2),
                            Text(
                              parsed.amount > 0 ? 'GH₵${parsed.amount.toStringAsFixed(2)}' : '—',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('CATEGORY', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8))),
                            const SizedBox(height: 2),
                            Text(
                              _selectedCategory,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Section 4: Action Buttons 1 SIE/SAVE & 2 POPA/CLEAR matching Image 5
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveCost,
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
                const SizedBox(height: 24),

                // Section 5: Recent Costs List matching Image 5
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Ka a wobo / Recent Costs',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
                    ),
                    Text(
                      '${recentCosts.length} total · 5/page',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                recentCosts.isEmpty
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
                            'No cost records recorded yet',
                            style: TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: recentCosts.length,
                        itemBuilder: (context, index) {
                          final cost = recentCosts[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFF1F5F9),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Icon(Icons.south_west, color: Color(0xFF64748B), size: 18),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cost.description ?? 'Expense',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF1E293B),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Thu, 16 Jul, 03:00 pm - ${cost.category ?? 'Other'}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF94A3B8),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  'GH₵${cost.amount.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    ref.read(transactionProvider.notifier).deleteTransaction(cost.id);
                                  },
                                  child: const Icon(Icons.delete_outline, color: Color(0xFF94A3B8), size: 20),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
          GuidedVoiceSheet(
            mode: isSale ? GuidedMode.sale : GuidedMode.cost,
            open: _voiceOpen,
            onOpenChange: (v) => setState(() => _voiceOpen = v),
            onComplete: (result) {
              final amount = result.amount;
              final desc = result.description ?? 'Voice expense';
              if (amount != null && amount > 0) {
                ref.read(transactionProvider.notifier).addTransaction(
                  type: 'expense',
                  amount: amount,
                  description: desc,
                  category: 'Other',
                  source: 'voice',
                  rawText: desc,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
