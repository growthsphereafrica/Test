import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../config/theme.dart';
import '../../../core/utils/formatters.dart';

class SplitPieCard extends StatelessWidget {
  final double totalIncome;
  final double totalExpense;

  const SplitPieCard({
    super.key,
    required this.totalIncome,
    required this.totalExpense,
  });

  @override
  Widget build(BuildContext context) {
    final double total = totalIncome + totalExpense;
    final double incomePercent = total > 0 ? (totalIncome / total) * 100 : 50;
    final double expensePercent = total > 0 ? (totalExpense / total) * 100 : 50;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Income vs Expense Split',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 180,
              child: Row(
                children: [
                  Expanded(
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 4,
                        centerSpaceRadius: 40,
                        sections: [
                          PieChartSectionData(
                            color: AppTheme.primaryGreen,
                            value: totalIncome > 0 ? totalIncome : 1,
                            title: '${incomePercent.toStringAsFixed(0)}%',
                            radius: 35,
                            titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          PieChartSectionData(
                            color: AppTheme.expenseRed,
                            value: totalExpense > 0 ? totalExpense : 1,
                            title: '${expensePercent.toStringAsFixed(0)}%',
                            radius: 35,
                            titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLegendItem('Total Income', Formatters.formatMoney(totalIncome), AppTheme.primaryGreen),
                      const SizedBox(height: 12),
                      _buildLegendItem('Total Expenses', Formatters.formatMoney(totalExpense), AppTheme.expenseRed),
                      const SizedBox(height: 12),
                      _buildLegendItem('Net Profit', Formatters.formatMoney(totalIncome - totalExpense), AppTheme.accentGold),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String title, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            Text(value, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ],
    );
  }
}
