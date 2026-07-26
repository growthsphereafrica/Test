import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../config/theme.dart';
import '../../../core/utils/file_saver.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/transaction_provider.dart';
import '../../../providers/profile_provider.dart';

class ReceiptScreen extends ConsumerStatefulWidget {
  const ReceiptScreen({super.key});

  @override
  ConsumerState<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends ConsumerState<ReceiptScreen> {
  final _receiptKey = GlobalKey();
  bool _sharing = false;

  @override
  Widget build(BuildContext context) {
    final txState = ref.watch(transactionProvider);
    final txs = txState.valueOrNull ?? [];
    final sales = txs.where((t) => t.type == 'income').toList();
    final todaySales = sales.where((t) {
      final now = DateTime.now();
      final d = t.createdAt;
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }).toList();
    final totalSales = sales.fold<double>(0, (s, t) => s + t.amount);
    final todayTotal = todaySales.fold<double>(0, (s, t) => s + t.amount);

    final grouped = <String, List<dynamic>>{};
    for (final tx in sales) {
      final day = '${tx.createdAt.month}/${tx.createdAt.day}/${tx.createdAt.year}';
      grouped.putIfAbsent(day, () => []).add(tx);
    }
    final groupedEntries = grouped.entries.toList();

    final profile = ref.watch(profileProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('RISIT / RECEIPT'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: AppTheme.primaryGreen),
            onPressed: () => _shareReceiptImage(context, todaySales, profile),
            tooltip: 'Share as Image',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Today's Summary Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Ɛnnɛ / Today',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                      Text(Formatters.formatMoney(todayTotal),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.primaryGreen)),
                    ],
                  ),
                  Text('${todaySales.length} adwuma / sale${todaySales.length != 1 ? 's' : ''}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _sharing ? null : () => _shareReceiptImage(context, todaySales, profile),
                          icon: _sharing
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.image, size: 16),
                          label: Text(_sharing ? '...' : 'Kyɛ / Share'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _sharing ? null : () => _downloadReceiptImage(context, todaySales, profile),
                          icon: _sharing
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.download, size: 16),
                          label: Text(_sharing ? '...' : 'Save / Download'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Receipt Card (capturable as image)
          RepaintBoundary(
            key: _receiptKey,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text('🧾 Business Padi',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.black87)),
                    const SizedBox(height: 4),
                    Text(
                      DateTime.now().toString().split(' ')[0],
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    if (profile?.phone != null && profile!.phone!.isNotEmpty)
                      Text('📞 ${profile.phone}', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                    if (profile?.momo != null && profile!.momo!.isNotEmpty)
                      Text('💰 MoMo: ${profile.momo}', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      height: 1,
                      child: CustomPaint(painter: _DashedPainter(color: AppTheme.textSecondary), size: Size.infinite),
                    ),
                    if (todaySales.isNotEmpty) ...[
                      for (final s in todaySales)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(s.description ?? s.category ?? 'Sale',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                              ),
                              Text(Formatters.formatMoney(s.amount),
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        height: 1,
                        child: CustomPaint(painter: _DashedPainter(color: AppTheme.textSecondary), size: Size.infinite),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('BOƆ NYINAA / TOTAL',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
                          Text(Formatters.formatMoney(todayTotal),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.primaryGreen)),
                        ],
                      ),
                    ] else ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text('Hwee nni hɔ seesei.\nNo sales today yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                      ),
                    ],
                    const SizedBox(height: 12),
                    const Text('Powered by Business Padi 🟢',
                        style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // All Sales Grouped
          if (groupedEntries.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Nyinaa / All Receipts',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    for (final entry in groupedEntries) ...[
                      Text(entry.key,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      for (final t in entry.value)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(t.description ?? t.category,
                                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                    ),
                                    Text(Formatters.formatTime(t.createdAt),
                                        style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                  ],
                                ),
                              ),
                              Text(Formatters.formatMoney(t.amount),
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),

          // Total Summary
          Card(
            color: AppTheme.primaryGreen.withValues(alpha: 0.05),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tɔn Nyinaa / Total Sales',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  Text(Formatters.formatMoney(totalSales),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primaryGreen)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Go Back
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
  }

  Future<Uint8List?> _captureReceiptImage() async {
    try {
      final boundary = _receiptKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }

  Future<void> _shareReceiptImage(BuildContext context, List sales, profile) async {
    if (sales.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No sales to share yet.'), backgroundColor: AppTheme.accentGold),
        );
      }
      return;
    }
    setState(() => _sharing = true);
    try {
      final bytes = await _captureReceiptImage();
      if (bytes != null) {
        final filename = 'receipt-${DateTime.now().toIso8601String().substring(0, 10)}.png';
        await saveAndShareBytes(bytes, filename, 'Business Padi Receipt');
      } else if (mounted) {
        _shareReceiptText(context, sales, profile);
      }
    } catch (e) {
      if (mounted) _shareReceiptText(context, sales, profile);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _downloadReceiptImage(BuildContext context, List sales, profile) async {
    if (sales.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No sales to download.'), backgroundColor: AppTheme.accentGold),
        );
      }
      return;
    }
    setState(() => _sharing = true);
    try {
      final bytes = await _captureReceiptImage();
      if (bytes != null) {
        final filename = 'receipt-${DateTime.now().toIso8601String().substring(0, 10)}.png';
        await saveAndShareBytes(bytes, filename, 'Receipt saved');
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not capture image.'), backgroundColor: AppTheme.expenseRed),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error saving image.'), backgroundColor: AppTheme.expenseRed),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  void _shareReceiptText(BuildContext context, List sales, profile) {
    final buf = StringBuffer();
    buf.writeln('🧾 *Business Padi Receipt*');
    buf.writeln('📅 ${DateTime.now().toString().split(' ')[0]}');
    buf.writeln('----------------------------');
    for (final s in sales) {
      buf.writeln('${s.description ?? s.category}  ${Formatters.formatMoney(s.amount)}');
    }
    buf.writeln('----------------------------');
    final total = sales.fold<double>(0, (a, b) => a + (b.amount as double));
    buf.writeln('TOTAL: *${Formatters.formatMoney(total)}*');
    if (profile?.phone != null && (profile!.phone as String).isNotEmpty) {
      buf.writeln('📞 ${profile.phone}');
    }
    buf.writeln('Powered by Business Padi 🟢');
    Share.share(buf.toString(), subject: 'Business Padi Receipt');
  }
}

class _DashedPainter extends CustomPainter {
  final Color color;
  _DashedPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
