import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../providers/subscription_provider.dart';
import '../../../providers/pension_provider.dart';
import '../record/record_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../inventory/inventory_screen.dart';
import '../receipt/receipt_screen.dart';
import '../referral/referral_screen.dart';
import '../help/help_screen.dart';
import '../market/market_screen.dart';

class IndexScreen extends ConsumerWidget {
  const IndexScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subState = ref.watch(subscriptionProvider);
    final isPaid = subState.valueOrNull?.isPaid ?? false;
    if (isPaid) {
      ref.read(pensionProvider.notifier).ensureCurrentMonth();
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          children: [
            const Text(
              'Mia Dea Wopɛ',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'PAW / SELECT',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFF94A3B8),
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 16),

            // 2-Column Grid matching Image 1
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.6,
              children: [
                _GridMenuCard(
                  n: '1',
                  title: 'Adwuma Ho Nsɛm/Dashboard',
                  icon: Icons.grid_view,
                  isHighlighted: true,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
                  },
                ),
                _GridMenuCard(
                  n: '2',
                  title: 'FA GU SO/ADD STOCK',
                  icon: Icons.inventory_2_outlined,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen()));
                  },
                ),
                _GridMenuCard(
                  n: '3',
                  title: 'Twerɛ ka a wobo/Record Cost',
                  icon: Icons.mic_outlined,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const RecordScreen(initialType: 'expense')));
                  },
                ),
                _GridMenuCard(
                  n: '4',
                  title: 'Twerɛ nneɛma a woatɔn/Record Sales',
                  icon: Icons.mic_outlined,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const RecordScreen(initialType: 'income')));
                  },
                ),
                _GridMenuCard(
                  n: '5',
                  title: 'Risit/Receipt',
                  icon: Icons.receipt_long_outlined,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ReceiptScreen()));
                  },
                ),
                _GridMenuCard(
                  n: '6',
                  title: 'Nkamfo/Referral',
                  icon: Icons.people_outline,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ReferralScreen()));
                  },
                ),
                _GridMenuCard(
                  n: '7',
                  title: 'Mboa/Help',
                  icon: Icons.help_outline,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpScreen()));
                  },
                ),
                _GridMenuCard(
                  n: '8',
                  title: 'Dwom/Market',
                  icon: Icons.storefront_outlined,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const MarketScreen()));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GridMenuCard extends StatelessWidget {
  final String n;
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool isHighlighted;

  const _GridMenuCard({
    required this.n,
    required this.title,
    required this.icon,
    required this.onTap,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isHighlighted ? AppTheme.primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHighlighted ? AppTheme.primaryGreen : const Color(0xFFE2E8F0),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? Colors.white.withValues(alpha: 0.2)
                        : const Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      n,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: isHighlighted ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                  ),
                ),
                Icon(
                  icon,
                  size: 22,
                  color: isHighlighted ? Colors.white : AppTheme.primaryGreen,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                height: 1.2,
                color: isHighlighted ? Colors.white : const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
