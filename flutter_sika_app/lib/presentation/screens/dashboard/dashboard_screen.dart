import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../config/theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/transaction_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../providers/pension_provider.dart';
import '../../../providers/inventory_provider.dart';
enum DateFilterPeriod { month, year, all }

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  DateFilterPeriod _period = DateFilterPeriod.month;
  DateTime _selectedDate = DateTime.now();

  void _goBack() {
    setState(() {
      if (_period == DateFilterPeriod.month) {
        _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1);
      } else if (_period == DateFilterPeriod.year) {
        _selectedDate = DateTime(_selectedDate.year - 1, _selectedDate.month);
      }
    });
  }

  void _goForward() {
    final now = DateTime.now();
    setState(() {
      if (_period == DateFilterPeriod.month) {
        final next = DateTime(_selectedDate.year, _selectedDate.month + 1);
        if (next.isBefore(now) || (next.year == now.year && next.month == now.month)) {
          _selectedDate = next;
        }
      } else if (_period == DateFilterPeriod.year) {
        if (_selectedDate.year < now.year) {
          _selectedDate = DateTime(_selectedDate.year + 1, _selectedDate.month);
        }
      }
    });
  }

  String get _periodLabel {
    if (_period == DateFilterPeriod.all) return 'All Time';
    if (_period == DateFilterPeriod.year) return '${_selectedDate.year}';
    final months = ['January','February','March','April','May','June','July','August','September','October','November','December'];
    return '${months[_selectedDate.month - 1]} ${_selectedDate.year}';
  }

  bool get _canGoBack => _period != DateFilterPeriod.all;
  bool get _canGoForward {
    if (_period == DateFilterPeriod.all) return false;
    final now = DateTime.now();
    if (_period == DateFilterPeriod.year) return _selectedDate.year < now.year;
    return _selectedDate.year < now.year ||
        (_selectedDate.year == now.year && _selectedDate.month < now.month);
  }

  @override
  Widget build(BuildContext context) {
    final txState = ref.watch(transactionProvider);
    final subState = ref.watch(subscriptionProvider);
    final pensionState = ref.watch(pensionProvider);
    final invState = ref.watch(inventoryProvider);
    final isPaid = subState.valueOrNull?.isPaid ?? false;
    final pension = pensionState.valueOrNull;
    final inventoryItems = invState.valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Adwuma Ho Nsɛm / Dashboard'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('0 • GO BACK',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1, color: AppTheme.primaryGreen)),
          ),
        ],
      ),
      body: txState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (transactions) {
          final filtered = transactions.where((tx) {
            if (_period == DateFilterPeriod.all) return true;
            if (_period == DateFilterPeriod.year) {
              return tx.createdAt.year == _selectedDate.year;
            }
            return tx.createdAt.month == _selectedDate.month &&
                tx.createdAt.year == _selectedDate.year;
          }).toList();

          final double incomeSum = filtered
              .where((tx) => tx.isIncome)
              .fold(0.0, (sum, tx) => sum + tx.amount);
          final double txExpenseSum = filtered
              .where((tx) => tx.isExpense)
              .fold(0.0, (sum, tx) => sum + tx.amount);

          final double stockTotalValue = inventoryItems.fold(
            0.0,
            (sum, item) => sum + (item.currentStock * (item.costPerUnit ?? 0.0)),
          );
          final double expenseSum = txExpenseSum + stockTotalValue;
          final profit = incomeSum - expenseSum;
          final profitLabel = profit >= 0 ? 'Mfasoɔ / Net Profit' : 'Asɛeɛ / Net Loss';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _filterChip('Bosome / Month', DateFilterPeriod.month, '1'),
                    const SizedBox(width: 8),
                    _filterChip('Afe / Year', DateFilterPeriod.year, '2'),
                    const SizedBox(width: 8),
                    _filterChip('Nyinaa / All', DateFilterPeriod.all, '3'),
                  ],
                ),
                const SizedBox(height: 8),
                if (_period != DateFilterPeriod.all)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_periodLabel,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left, size: 20),
                            onPressed: _canGoBack ? _goBack : null,
                          ),
                          IconButton(
                            icon: const Icon(Icons.chevron_right, size: 20),
                            onPressed: _canGoForward ? _goForward : null,
                          ),
                        ],
                      ),
                    ],
                  )
                else
                  Center(
                    child: Text(_periodLabel,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                  ),
                const SizedBox(height: 16),

                _summaryCard(
                  label: 'Nneɛma wotɔn / Sales',
                  amount: incomeSum,
                  color: AppTheme.primaryGreen,
                  bgColor: AppTheme.primaryGreen.withValues(alpha: 0.1),
                  icon: Icons.trending_up,
                ),
                const SizedBox(height: 12),
                _summaryCard(
                  label: 'Ka wobo / Costs',
                  amount: expenseSum,
                  color: AppTheme.expenseRed,
                  bgColor: AppTheme.expenseRed.withValues(alpha: 0.1),
                  icon: Icons.trending_down,
                ),
                const SizedBox(height: 12),
                _summaryCard(
                  label: profitLabel,
                  amount: profit,
                  color: AppTheme.textPrimary,
                  bgColor: AppTheme.textPrimary,
                  icon: Icons.account_balance_wallet,
                  isProfit: true,
                ),
                const SizedBox(height: 12),

                if (isPaid)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.accentGold.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.shield, color: AppTheme.accentGold),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Pension ne Insurance',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(
                                Formatters.formatMoney(pension?.totalContributed ?? 0),
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'GHS ${pension?.monthlyAmount ?? 50}/month · ${pension?.monthCount ?? 0} months',
                                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),

                if (_period == DateFilterPeriod.year) ...[
                  const Text('Afe mu Nsɛm / Yearly Overview',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 220,
                    child: _YearlyLineChart(
                      transactions: transactions,
                      year: _selectedDate.year,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                const Text('Da mu Nsɛm / Today\'s Activity',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                const SizedBox(height: 12),
                _DailyTransactions(transactions: transactions),

                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: const Text('SAN KƆ AKYI / GO BACK'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _filterChip(String label, DateFilterPeriod period, String n) {
    final selected = _period == period;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _period = period),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primaryGreen : AppTheme.cardDark,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? Colors.white.withValues(alpha: 0.2) : AppTheme.primaryGreen.withValues(alpha: 0.15),
                ),
                child: Center(
                  child: Text(n, style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: selected ? Colors.white : AppTheme.primaryGreen,
                  )),
                ),
              ),
              const SizedBox(width: 4),
              Text(label, style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : AppTheme.textSecondary,
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryCard({
    required String label,
    required double amount,
    required Color color,
    required Color bgColor,
    required IconData icon,
    bool isProfit = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorderDark),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: isProfit ? AppTheme.backgroundDark : AppTheme.textSecondary,
                )),
                const SizedBox(height: 6),
                Text(Formatters.formatMoney(amount), style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.bold,
                  color: isProfit ? AppTheme.backgroundDark : color,
                )),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isProfit ? Colors.white.withValues(alpha: 0.1) : AppTheme.cardDark,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20,
                color: isProfit ? AppTheme.backgroundDark : color),
          ),
        ],
      ),
    );
  }
}

class _YearlyLineChart extends StatelessWidget {
  final List transactions;
  final int year;

  const _YearlyLineChart({required this.transactions, required this.year});

  @override
  Widget build(BuildContext context) {
    final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

    final List<FlSpot> salesSpots = [];
    final List<FlSpot> costsSpots = [];
    final List<FlSpot> profitSpots = [];
    double maxVal = 0;

    for (int m = 0; m < 12; m++) {
      final monthTxs = transactions.where((tx) {
        return tx.createdAt.year == year && tx.createdAt.month == (m + 1);
      }).toList();

      final sales = monthTxs
          .where((t) => t.isIncome)
          .fold(0.0, (sum, t) => sum + t.amount);
      final costs = monthTxs
          .where((t) => t.isExpense)
          .fold(0.0, (sum, t) => sum + t.amount);
      final profit = sales - costs;

      salesSpots.add(FlSpot(m.toDouble(), sales));
      costsSpots.add(FlSpot(m.toDouble(), costs));
      profitSpots.add(FlSpot(m.toDouble(), profit));

      if (sales > maxVal) maxVal = sales;
      if (costs > maxVal) maxVal = costs;
      if (profit.abs() > maxVal) maxVal = profit.abs();
    }

    if (maxVal == 0) maxVal = 100;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _legendDot(AppTheme.primaryGreen, 'Sales'),
                const SizedBox(width: 16),
                _legendDot(AppTheme.expenseRed, 'Costs'),
                const SizedBox(width: 16),
                _legendDot(AppTheme.accentGold, 'Profit'),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxVal / 4,
                    getDrawingHorizontalLine: (value) => const FlLine(
                      color: AppTheme.cardBorderDark,
                      strokeWidth: 0.5,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          if (value >= 1000) {
                            return Text('${(value / 1000).toStringAsFixed(0)}k',
                                style: const TextStyle(fontSize: 9, color: AppTheme.textSecondary));
                          }
                          return Text(value.toInt().toString(),
                              style: const TextStyle(fontSize: 9, color: AppTheme.textSecondary));
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx >= 0 && idx < 12) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(months[idx],
                                  style: const TextStyle(fontSize: 9, color: AppTheme.textSecondary)),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: 11,
                  minY: 0,
                  maxY: maxVal * 1.1,
                  lineBarsData: [
                    LineChartBarData(
                      spots: salesSpots,
                      isCurved: true,
                      color: AppTheme.primaryGreen,
                      barWidth: 2.5,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(radius: 3, color: AppTheme.primaryGreen),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.primaryGreen.withValues(alpha: 0.08),
                      ),
                    ),
                    LineChartBarData(
                      spots: costsSpots,
                      isCurved: true,
                      color: AppTheme.expenseRed,
                      barWidth: 2.5,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(radius: 3, color: AppTheme.expenseRed),
                      ),
                    ),
                    LineChartBarData(
                      spots: profitSpots,
                      isCurved: true,
                      color: AppTheme.accentGold,
                      barWidth: 2,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(radius: 2.5, color: AppTheme.accentGold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
      ],
    );
  }
}

class _DailyTransactions extends ConsumerWidget {
  final List transactions;
  const _DailyTransactions({required this.transactions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final cutoff = now.subtract(const Duration(hours: 24));
    final today = transactions.where((tx) {
      return tx.createdAt.isAfter(cutoff);
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (today.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: Text('Nsɛm biara nni hɔ Ɛnnɛ.\nNo transactions in last 24h.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          ),
        ),
      );
    }

    final dailySales = today.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
    final dailyCosts = today.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);
    final dailyProfit = dailySales - dailyCosts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _miniSummaryCard('Sales', dailySales, AppTheme.primaryGreen, AppTheme.primaryGreen.withValues(alpha: 0.1)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _miniSummaryCard('Costs', dailyCosts, AppTheme.expenseRed, AppTheme.expenseRed.withValues(alpha: 0.1)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _miniSummaryCard(
                dailyProfit >= 0 ? 'Profit' : 'Loss',
                dailyProfit,
                AppTheme.textPrimary,
                dailyProfit >= 0 ? AppTheme.primaryGreen.withValues(alpha: 0.1) : AppTheme.expenseRed.withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              for (int i = 0; i < today.length; i++) ...[
                ListTile(
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: today[i].isIncome
                        ? AppTheme.primaryGreen.withValues(alpha: 0.15)
                        : AppTheme.expenseRed.withValues(alpha: 0.15),
                    child: Icon(
                      today[i].isIncome ? Icons.trending_up : Icons.trending_down,
                      size: 16,
                      color: today[i].isIncome ? AppTheme.primaryGreen : AppTheme.expenseRed,
                    ),
                  ),
                  title: Text(today[i].description ?? today[i].category,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: Text(Formatters.formatTime(today[i].createdAt),
                      style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${today[i].isIncome ? '+' : '-'}${Formatters.formatMoney(today[i].amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: today[i].isIncome ? AppTheme.primaryGreen : AppTheme.expenseRed,
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => _confirmDelete(context, ref, today[i]),
                        child: const Icon(Icons.close, size: 16, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                ),
                if (i < today.length - 1)
                  const Divider(height: 1, indent: 56, color: AppTheme.cardBorderDark),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniSummaryCard(String label, double amount, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5, color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          Text(Formatters.formatMoney(amount), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, tx) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction?'),
        content: Text('Remove ${tx.description ?? tx.category}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(transactionProvider.notifier).deleteTransaction(tx.id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.expenseRed)),
          ),
        ],
      ),
    );
  }
}
