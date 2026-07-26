import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/transaction_provider.dart';
import '../receipt/receipt_screen.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _filterType = 'all'; // 'all', 'income', 'expense'
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final txState = ref.watch(transactionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nsɛm a Atwam / HISTORY'),
        actions: [
          txState.whenOrNull(
            data: (txs) => txs.isNotEmpty
                ? TextButton.icon(
                    onPressed: () => _showClearAllDialog(context, ref),
                    icon: const Icon(Icons.delete_sweep, size: 18, color: AppTheme.expenseRed),
                    label: const Text('Clear All',
                        style: TextStyle(color: AppTheme.expenseRed, fontSize: 12)),
                  )
                : null,
          ) ?? const SizedBox.shrink(),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                  decoration: const InputDecoration(
                    hintText: 'Search transactions...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _filterType == 'all',
                      onSelected: (val) => setState(() => _filterType = 'all'),
                    ),
                    ChoiceChip(
                      label: const Text('Income Only'),
                      selected: _filterType == 'income',
                      selectedColor: AppTheme.primaryGreen,
                      onSelected: (val) => setState(() => _filterType = 'income'),
                    ),
                    ChoiceChip(
                      label: const Text('Expense Only'),
                      selected: _filterType == 'expense',
                      selectedColor: AppTheme.expenseRed,
                      onSelected: (val) => setState(() => _filterType = 'expense'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Entry count
          txState.whenOrNull(
            data: (txs) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text('${txs.length} ENTRIES',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1, color: AppTheme.textSecondary)),
                ],
              ),
            ),
          ) ?? const SizedBox.shrink(),
          const SizedBox(height: 8),
          Expanded(
            child: txState.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error loading history: $err')),
              data: (transactions) {
                final filtered = transactions.where((tx) {
                  if (_filterType == 'income' && !tx.isIncome) return false;
                  if (_filterType == 'expense' && !tx.isExpense) return false;
                  if (_searchQuery.isNotEmpty) {
                    final desc = (tx.description ?? '').toLowerCase();
                    final cat = (tx.category ?? '').toLowerCase();
                    return desc.contains(_searchQuery) || cat.contains(_searchQuery);
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No matching transactions found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final tx = filtered[index];
                    return Dismissible(
                      key: Key(tx.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        color: AppTheme.expenseRed,
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (direction) {
                        ref.read(transactionProvider.notifier).deleteTransaction(tx.id);
                      },
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ReceiptScreen(),
                              ),
                            );
                          },
                          leading: CircleAvatar(
                            backgroundColor: tx.isIncome
                                ? AppTheme.primaryGreen.withValues(alpha: 0.2)
                                : AppTheme.expenseRed.withValues(alpha: 0.2),
                            child: Icon(
                              tx.isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                              color: tx.isIncome ? AppTheme.primaryGreen : AppTheme.expenseRed,
                            ),
                          ),
                          title: Text(tx.description ?? tx.category ?? 'Transaction',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              '${Formatters.formatDate(tx.createdAt)} ${Formatters.formatTime(tx.createdAt)} • ${tx.category ?? "General"}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${tx.isIncome ? "+" : "-"}${Formatters.formatMoney(tx.amount)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: tx.isIncome ? AppTheme.primaryGreen : AppTheme.expenseRed,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.receipt_long, size: 20, color: AppTheme.accentGold),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showClearAllDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Transactions?'),
        content: const Text('This will delete ALL transactions. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(transactionProvider.notifier).clearAll();
              Navigator.pop(context);
            },
            child: const Text('Clear All', style: TextStyle(color: AppTheme.expenseRed)),
          ),
        ],
      ),
    );
  }
}
