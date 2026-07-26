import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../config/theme.dart';
import '../../../providers/market_provider.dart';
import 'post_market_media_screen.dart';

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  String _activeTab = 'All'; // 'All', 'Photos', 'Reels'

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  Future<void> _openWhatsApp(String phoneNumber) async {
    final sanitizedPhone = phoneNumber.replaceAll(RegExp(r'\D'), '');
    final Uri whatsappUrl = Uri.parse('https://wa.me/233${sanitizedPhone.startsWith('0') ? sanitizedPhone.substring(1) : sanitizedPhone}');
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final marketState = ref.watch(marketProvider);
    final allItems = marketState.valueOrNull ?? [];

    List<MarketItem> displayedItems = allItems;
    if (_activeTab == 'Photos') {
      displayedItems = allItems.where((i) => i.type == 'photo').toList();
    } else if (_activeTab == 'Reels') {
      displayedItems = allItems.where((i) => i.type == 'video').toList();
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppTheme.primaryGreen,
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text(
                  '8',
                  style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Dwom / Market',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white),
            ),
            const Spacer(),
            const Text(
              'MARKETPLACE',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white70, letterSpacing: 1),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hwɛ nneɛma a users nyinaa de aba Market. Frɛ wɔn anaa kasa ma wɔn wɔ WhatsApp so.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const PostMarketMediaScreen()));
                  },
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('1', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        SizedBox(width: 12),
                        Icon(Icons.add, color: Colors.white, size: 18),
                        SizedBox(width: 4),
                        Text(
                          'FA ADEƐ / POST',
                          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _FilterTab(
                        label: '2 - Nyinaa / All',
                        isActive: _activeTab == 'All',
                        onTap: () => setState(() => _activeTab = 'All'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _FilterTab(
                        label: '3 - Mfonini',
                        isActive: _activeTab == 'Photos',
                        onTap: () => setState(() => _activeTab = 'Photos'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _FilterTab(
                        label: '4 - Reels',
                        isActive: _activeTab == 'Reels',
                        onTap: () => setState(() => _activeTab = 'Reels'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: marketState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.65,
                    ),
                    itemCount: displayedItems.length,
                    itemBuilder: (context, index) {
                      final item = displayedItems[index];
                      return _MarketItemCard(
                        item: item,
                        onCallTap: () => _makePhoneCall(item.sellerPhone),
                        onWhatsAppTap: () => _openWhatsApp(item.sellerPhone),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterTab({required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primaryGreen : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: isActive ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}

class _MarketItemCard extends StatelessWidget {
  final MarketItem item;
  final VoidCallback onCallTap;
  final VoidCallback onWhatsAppTap;

  const _MarketItemCard({
    required this.item,
    required this.onCallTap,
    required this.onWhatsAppTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              color: const Color(0xFFF1F5F9),
              child: item.url.isNotEmpty
                  ? Image.network(item.url, fit: BoxFit.cover)
                  : Stack(
                      children: [
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Text(
                            item.name,
                            style: const TextStyle(color: Colors.black26, fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (item.type == 'video')
                          const Center(
                            child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 40),
                          ),
                      ],
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5F7ED),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'GH₵${item.price.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryGreen),
                      ),
                    ),
                  ],
                ),
                if (item.sellerPhone.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.phone, size: 10, color: Color(0xFFD81B60)),
                      const SizedBox(width: 4),
                      Text(
                        item.sellerPhone,
                        style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Container(height: 1, color: const Color(0xFFE2E8F0)),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onCallTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.phone_in_talk_outlined, size: 14, color: Color(0xFF475569)),
                        SizedBox(width: 4),
                        Text('FRƐ /\nCALL', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF475569))),
                      ],
                    ),
                  ),
                ),
              ),
              Container(width: 1, height: 36, color: const Color(0xFFE2E8F0)),
              Expanded(
                child: GestureDetector(
                  onTap: onWhatsAppTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline, size: 14, color: Color(0xFF475569)),
                        SizedBox(width: 4),
                        Text('WHATSAPP', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF475569))),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
