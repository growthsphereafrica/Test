import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme.dart';
import '../../core/services/sound_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notifications_provider.dart';
import '../screens/home/index_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/inventory/inventory_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../../providers/subscription_provider.dart';
import '../widgets/sika/sound_settings_sheet.dart';
import '../widgets/sika/trial_widgets.dart';

class MobileShell extends ConsumerStatefulWidget {
  final int initialIndex;

  const MobileShell({super.key, this.initialIndex = 0});

  @override
  ConsumerState<MobileShell> createState() => _MobileShellState();
}

class _MobileShellState extends ConsumerState<MobileShell> {
  late int _currentIndex;

  final _pages = const [
    IndexScreen(),
    HistoryScreen(),
    DashboardScreen(),
    InventoryScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    SoundService.instance.playRouteAudio('/');
  }

  @override
  Widget build(BuildContext context) {
    final subState = ref.watch(subscriptionProvider);
    final sub = subState.valueOrNull;
    final trialExpired = sub != null && !sub.isPaid && sub.isTrialExpired;

    if (trialExpired && _currentIndex != 4) {
      _currentIndex = 4;
    }

    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          const TrialWarningBanner(),
          Expanded(
            child: trialExpired
                ? const TrialLockScreen()
                : _pages[_currentIndex],
          ),
        ],
      ),
      bottomNavigationBar: _buildFooterNav(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: AppTheme.primaryGreen,
      title: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.volunteer_activism, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 8),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Business Padi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              Text('Sika Kasa',
                  style: TextStyle(fontSize: 10, color: Colors.white70)),
            ],
          ),
        ],
      ),
      actions: [
        const _KasaToggle(),
        const SizedBox(width: 4),
        _NotificationBell(),
        const SizedBox(width: 2),
        IconButton(
          icon: const Icon(Icons.logout, size: 18, color: Colors.white),
          onPressed: () async {
            await ref.read(authProvider.notifier).signOut();
          },
          tooltip: 'Sign out',
        ),
        IconButton(
          icon: const Icon(Icons.tune, size: 18, color: Colors.white),
          onPressed: () => _showSoundSettings(context),
          tooltip: 'Sound Settings',
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildFooterNav() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(left: 8, right: 8, top: 8, bottom: 12),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: _navPill(n: '0', label: 'Akyi', isGreen: false, onTap: () => _onTabTapped(0))),
                const SizedBox(width: 6),
                Expanded(child: _navPill(n: '1', label: 'Adwuma', isGreen: true, onTap: () => _onTabTapped(2))),
                const SizedBox(width: 6),
                Expanded(child: _navPill(n: '2', label: 'Nneɛma', isGreen: true, onTap: () => _onTabTapped(3))),
                const SizedBox(width: 6),
                Expanded(child: _navPill(n: '3', label: 'Ka Wobo', isGreen: true, onTap: () => _onTabTapped(4))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  void _showSoundSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SoundSettingsSheet(),
    );
  }

  Widget _navPill({
    required String n,
    required String label,
    required bool isGreen,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: isGreen ? AppTheme.primaryGreen : const Color(0xFFEEEEEE),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(n, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: isGreen ? Colors.white : const Color(0xFF1E293B))),
            const SizedBox(width: 4),
            Flexible(
              child: Text(label, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isGreen ? Colors.white : const Color(0xFF1E293B))),
            ),
          ],
        ),
      ),
    );
  }
}

class _KasaToggle extends StatefulWidget {
  const _KasaToggle();

  @override
  State<_KasaToggle> createState() => _KasaToggleState();
}

class _KasaToggleState extends State<_KasaToggle> {
  bool _enabled = SoundService.instance.isEnabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _enabled = !_enabled;
          SoundService.instance.isEnabled = _enabled;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: _enabled ? const Color(0xFFFACC15) : const Color(0xFFE2E8F0),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_enabled ? Icons.volume_up : Icons.volume_off, size: 18, color: const Color(0xFF1E293B)),
            const SizedBox(width: 6),
            const Text('KASA', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 0.5, color: Color(0xFF1E293B))),
          ],
        ),
      ),
    );
  }
}

class _NotificationBell extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifState = ref.watch(notificationsProvider);
    final unread = notifState.valueOrNull?.where((n) => !n.read).length ?? 0;

    return GestureDetector(
      onTap: () => _showNotifications(context, ref),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Icon(Icons.notifications_outlined, size: 22, color: AppTheme.textSecondary),
          ),
          if (unread > 0)
            Positioned(
              right: 4,
              top: 4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: AppTheme.expenseRed, shape: BoxShape.circle),
                child: Text(unread > 9 ? '9+' : '$unread',
                    style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }

  void _showNotifications(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          final notifs = ref.watch(notificationsProvider).valueOrNull ?? [];
          return Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppTheme.cardBorderDark, borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Nkra / Notifications', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    if (notifs.any((n) => !n.read))
                      TextButton(
                        onPressed: () => ref.read(notificationsProvider.notifier).markAllRead(),
                        child: const Text('Mark all read', style: TextStyle(fontSize: 12)),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppTheme.cardBorderDark),
              Expanded(
                child: notifs.isEmpty
                    ? const Center(child: Text('Nkra biara nni hɔ.\nNo notifications yet.',
                        textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSecondary)))
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: notifs.length,
                        itemBuilder: (context, index) {
                          final n = notifs[index];
                          return ListTile(
                            tileColor: n.read ? null : AppTheme.primaryGreen.withValues(alpha: 0.03),
                            title: Text(n.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                            subtitle: Text(n.body, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                            trailing: n.read ? null : const CircleAvatar(radius: 4, backgroundColor: AppTheme.primaryGreen),
                            onTap: () {
                              if (!n.read) {
                                ref.read(notificationsProvider.notifier).markRead(n.id);
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
