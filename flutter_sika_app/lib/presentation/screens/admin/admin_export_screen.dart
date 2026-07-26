import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as xlsx;
import '../../../config/theme.dart';
import '../../../core/utils/file_saver.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/transaction_provider.dart';
import '../../../providers/inventory_provider.dart';
import '../../../providers/auth_provider.dart';

class AdminExportScreen extends ConsumerStatefulWidget {
  const AdminExportScreen({super.key});

  @override
  ConsumerState<AdminExportScreen> createState() => _AdminExportScreenState();
}

class _AdminExportScreenState extends ConsumerState<AdminExportScreen> {
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.valueOrNull;
    final roles = (user?['roles'] as List<dynamic>?) ?? [];
    final isAdmin = roles.contains('admin');

    if (!isAdmin) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock, size: 64, color: AppTheme.textSecondary),
              const SizedBox(height: 16),
              const Text('Access Denied', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('This page is for admins only.',
                  style: TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back'),
              ),
            ],
          ),
        ),
      );
    }

    final txState = ref.watch(transactionProvider);
    final invState = ref.watch(inventoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin · Export Transactions'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('← Back',
                style: TextStyle(fontSize: 12, color: AppTheme.primaryGreen)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('All users · live data',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 12),

          // Summary cards
          txState.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (txs) {
              final sales = txs.where((t) => t.type == 'income').toList();
              final costs = txs.where((t) => t.type == 'expense').toList();
              final totalSales = sales.fold<double>(0, (s, t) => s + t.amount);
              final totalCosts = costs.fold<double>(0, (s, t) => s + t.amount);
              final userCount = txs.map((t) => t.userId).toSet().length;
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _SummaryCard(label: 'ROWS', value: '${txs.length}', color: AppTheme.primaryGreen)),
                      const SizedBox(width: 8),
                      Expanded(child: _SummaryCard(label: 'USERS', value: '$userCount', color: AppTheme.accentGold)),
                      const SizedBox(width: 8),
                      Expanded(child: _SummaryCard(label: 'SALES', value: Formatters.formatMoney(totalSales), color: AppTheme.primaryGreen)),
                      const SizedBox(width: 8),
                      Expanded(child: _SummaryCard(label: 'COSTS', value: Formatters.formatMoney(totalCosts), color: AppTheme.expenseRed)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Export buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _exportTransactionsCsv(context, ref),
                          icon: const Icon(Icons.download, size: 18),
                          label: const Text('CSV'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(44),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _exportTransactionsExcel(context, ref, invState.valueOrNull ?? []),
                          icon: const Icon(Icons.table_chart, size: 18),
                          label: const Text('Excel'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentGold,
                            minimumSize: const Size.fromHeight(44),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Transactions table
                  const Text('TRANSACTIONS',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2, color: AppTheme.textSecondary)),
                  const SizedBox(height: 8),
                  Card(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Date', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Type', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Amount', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), numeric: true),
                          DataColumn(label: Text('Category', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Description', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Source', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                        ],
                        rows: txs.take(100).map((tx) => DataRow(cells: [
                          DataCell(Text(Formatters.formatDate(tx.createdAt), style: const TextStyle(fontSize: 11))),
                          DataCell(Text(tx.type, style: const TextStyle(fontSize: 11))),
                          DataCell(Text(Formatters.formatMoney(tx.amount),
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold,
                                  color: tx.isIncome ? AppTheme.primaryGreen : AppTheme.expenseRed))),
                          DataCell(Text(tx.category ?? '—', style: const TextStyle(fontSize: 11))),
                          DataCell(SizedBox(
                            width: 120,
                            child: Text(tx.description ?? '—',
                                style: const TextStyle(fontSize: 11),
                                overflow: TextOverflow.ellipsis),
                          )),
                          DataCell(Text(tx.source ?? '—', style: const TextStyle(fontSize: 11))),
                        ])).toList(),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          // Stock movements
          const Text('STOCK MOVEMENTS',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          _StockMovementsTable(invState: invState),

          const SizedBox(height: 24),

          // Inventory balances
          const Text('INVENTORY BALANCES',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2, color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          const Text('On-hand quantity per item (sum of all stock movements).',
              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          Card(
            child: invState.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('Error loading inventory')),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: Text('No inventory yet.',
                        style: TextStyle(color: AppTheme.textSecondary))),
                  );
                }
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('Item', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('On Hand', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), numeric: true),
                      DataColumn(label: Text('Unit', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Cost/Unit', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), numeric: true),
                      DataColumn(label: Text('Total Value', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), numeric: true),
                    ],
                    rows: items.map((item) => DataRow(cells: [
                      DataCell(Text(item.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
                      DataCell(Text(item.currentStock.toInt().toString(),
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold,
                              color: item.currentStock < 0 ? AppTheme.expenseRed : null))),
                      DataCell(Text(item.unit, style: const TextStyle(fontSize: 11))),
                      DataCell(Text(item.costPerUnit != null ? Formatters.formatMoney(item.costPerUnit!) : '—',
                          style: const TextStyle(fontSize: 11))),
                      DataCell(Text(Formatters.formatMoney(item.currentStock * (item.costPerUnit ?? 0)),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                    ])).toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _exportTransactionsCsv(BuildContext context, WidgetRef ref) {
    final txState = ref.read(transactionProvider);
    txState.whenData((transactions) {
      final rows = <List<dynamic>>[
        ['ID', 'Date', 'Time', 'Type', 'Amount (GHS)', 'Category', 'Description', 'Source'],
      ];
      for (final tx in transactions) {
        rows.add([
          tx.id,
          Formatters.formatDate(tx.createdAt),
          Formatters.formatTime(tx.createdAt),
          tx.type,
          tx.amount,
          tx.category ?? '',
          tx.description ?? '',
          tx.source ?? '',
        ]);
      }
      final csvData = const ListToCsvConverter().convert(rows);
      Share.share(csvData, subject: 'Business_Padi_Transactions.csv');
    });
  }

  void _exportTransactionsExcel(BuildContext context, WidgetRef ref, List inventoryItems) async {
    final txState = ref.read(transactionProvider);
    txState.whenData((transactions) async {
      final excel = xlsx.Excel.createExcel();

      // Transactions sheet
      final txSheet = excel['Transactions'];
      excel.setDefaultSheet('Transactions');
      txSheet.appendRow([
        xlsx.TextCellValue('ID'),
        xlsx.TextCellValue('Date'),
        xlsx.TextCellValue('Time'),
        xlsx.TextCellValue('Type'),
        xlsx.TextCellValue('Amount'),
        xlsx.TextCellValue('Category'),
        xlsx.TextCellValue('Description'),
        xlsx.TextCellValue('Source'),
      ]);
      for (final tx in transactions) {
        txSheet.appendRow([
          xlsx.TextCellValue(tx.id),
          xlsx.TextCellValue(Formatters.formatDate(tx.createdAt)),
          xlsx.TextCellValue(Formatters.formatTime(tx.createdAt)),
          xlsx.TextCellValue(tx.type),
          xlsx.DoubleCellValue(tx.amount),
          xlsx.TextCellValue(tx.category ?? ''),
          xlsx.TextCellValue(tx.description ?? ''),
          xlsx.TextCellValue(tx.source ?? ''),
        ]);
      }

      // Inventory Balances sheet
      final balSheet = excel['Inventory Balances'];
      balSheet.appendRow([
        xlsx.TextCellValue('Item'),
        xlsx.TextCellValue('On Hand'),
        xlsx.TextCellValue('Unit'),
        xlsx.TextCellValue('Cost/Unit'),
        xlsx.TextCellValue('Total Value'),
      ]);
      for (final item in inventoryItems) {
        balSheet.appendRow([
          xlsx.TextCellValue(item.name),
          xlsx.DoubleCellValue(item.currentStock),
          xlsx.TextCellValue(item.unit),
          xlsx.DoubleCellValue(item.costPerUnit ?? 0),
          xlsx.DoubleCellValue(item.currentStock * (item.costPerUnit ?? 0)),
        ]);
      }

      try {
        final encoded = excel.encode();
        if (encoded != null) {
          final bytes = Uint8List.fromList(encoded);
          await saveAndShareBytes(
            bytes,
            'Business_Padi_Export.xlsx',
            'Business_Padi_Export.xlsx',
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.expenseRed),
          );
        }
      }
    });
  }
}

class _StockMovementsTable extends ConsumerWidget {
  final AsyncValue invState;
  const _StockMovementsTable({required this.invState});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: invState.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (_, __) => const Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: Text('Error loading stock')),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('No stock movements yet.',
                  style: TextStyle(color: AppTheme.textSecondary))),
            );
          }
          final totalStock = items.fold<double>(0, (sum, item) => sum + item.currentStock);
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${items.length} items tracked',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    Text('Total movements: ${totalStock.toInt()}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: item.currentStock > 20
                              ? AppTheme.primaryGreen
                              : item.currentStock > 5
                                  ? AppTheme.accentGold
                                  : AppTheme.expenseRed,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(item.name,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      ),
                      Text('${item.currentStock.toInt()} ${item.unit}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                )),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(label,
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1, color: color)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
