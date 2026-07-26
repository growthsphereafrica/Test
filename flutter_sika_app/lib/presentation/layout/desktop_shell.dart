import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme.dart';
import '../../core/services/sound_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/subscription_provider.dart';
import '../../providers/notifications_provider.dart';
import '../screens/home/index_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/inventory/inventory_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../widgets/sika/trial_widgets.dart';

class DesktopShell extends ConsumerStatefulWidget {
  final int initialIndex;

  const DesktopShell({super.key, this.initialIndex = 0});

  @override
  ConsumerState<DesktopShell> createState() => _DesktopShellState();
}

class _DesktopShellState extends ConsumerState<DesktopShell> {
  late int _currentIndex;
  bool _sidebarExpanded = true;

  final _navItems = const [
    _NavItem(Icons.home_outlined, 'Home', '/'),
    _NavItem(Icons.grid_view, 'Dashboard', '/dashboard'),
    _NavItem(Icons.inventory_2_outlined, 'Inventory', '/inventory'),
    _NavItem(Icons.receipt_long_outlined, 'History', '/history'),
    _NavItem(Icons.settings_outlined, 'Settings', '/settings'),
  ];

  final _pages = const [
    IndexScreen(),
    DashboardScreen(),
    InventoryScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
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
      body: Row(
        children: [
          // Sidebar
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: _sidebarExpanded ? 220 : 64,
            decoration: const BoxDecoration(
              color: AppTheme.cardDark,
              border: Border(
                right: BorderSide(color: AppTheme.cardBorderDark),
              ),
            ),
            child: Column(
              children: [
                // Logo
                Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.volunteer_activism, color: Colors.white, size: 20),
                      ),
                      if (_sidebarExpanded) ...[
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Business Padi',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                              Text('Sika Kasa',
                                  style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppTheme.cardBorderDark),

                // Toggle button
                IconButton(
                  icon: Icon(
                    _sidebarExpanded ? Icons.chevron_left : Icons.chevron_right,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _sidebarExpanded = !_sidebarExpanded),
                ),

                // Nav items
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    itemCount: _navItems.length,
                    itemBuilder: (context, index) {
                      final item = _navItems[index];
                      final isSelected = _currentIndex == index;
                      return _SidebarNavItem(
                        icon: item.icon,
                        label: item.label,
                        isSelected: isSelected,
                        expanded: _sidebarExpanded,
                        onTap: () => setState(() => _currentIndex = index),
                      );
                    },
                  ),
                ),

                // KASA toggle and logout
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      _KasaToggleCompact(expanded: _sidebarExpanded),
                      const SizedBox(height: 4),
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.logout, size: 18, color: AppTheme.textSecondary),
                        title: _sidebarExpanded
                            ? const Text('Sign Out', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary))
                            : null,
                        onTap: () => ref.read(authProvider.notifier).signOut(),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                        minLeadingWidth: 0,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Main content
          Expanded(
            child: Column(
              children: [
                // Top bar
                Container(
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppTheme.cardDark,
                    border: Border(bottom: BorderSide(color: AppTheme.cardBorderDark)),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 24),
                      Text(
                        _navItems[_currentIndex].label,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      _NotificationBellCompact(),
                      const SizedBox(width: 16),
                    ],
                  ),
                ),

                // Page content
                Expanded(
                  child: trialExpired
                      ? const TrialLockScreen()
                      : _pages[_currentIndex],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String route;
  const _NavItem(this.icon, this.label, this.route);
}

class _SidebarNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool expanded;
  final VoidCallback onTap;

  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: isSelected ? AppTheme.primaryGreen.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isSelected ? AppTheme.primaryGreen : AppTheme.textSecondary,
                ),
                if (expanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? AppTheme.primaryGreen : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KasaToggleCompact extends StatefulWidget {
  final bool expanded;
  const _KasaToggleCompact({required this.expanded});

  @override
  State<_KasaToggleCompact> createState() => _KasaToggleCompactState();
}

class _KasaToggleCompactState extends State<_KasaToggleCompact> {
  bool _enabled = SoundService.instance.isEnabled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _enabled
          ? AppTheme.accentGold.withValues(alpha: 0.15)
          : AppTheme.cardBorderDark.withValues(alpha: 0.3),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: () {
          setState(() {
            _enabled = !_enabled;
            SoundService.instance.isEnabled = _enabled;
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                _enabled ? Icons.volume_up : Icons.volume_off,
                size: 18,
                color: _enabled ? AppTheme.accentGold : AppTheme.textSecondary,
              ),
              if (widget.expanded) ...[
                const SizedBox(width: 12),
                Text(
                  'KASA',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: _enabled ? AppTheme.accentGold : AppTheme.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationBellCompact extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifState = ref.watch(notificationsProvider);
    final unread = notifState.valueOrNull?.where((n) => !n.read).length ?? 0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, size: 20, color: AppTheme.textSecondary),
          onPressed: () => _showNotifications(context, ref),
        ),
        if (unread > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppTheme.expenseRed,
                shape: BoxShape.circle,
              ),
              child: Text(
                unread > 9 ? '9+' : '$unread',
                style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }

  void _showNotifications(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: const Text('Notifications'),
        content: SizedBox(
          width: 400,
          height: 400,
          child: Consumer(
            builder: (context, ref, _) {
              final notifs = ref.watch(notificationsProvider).valueOrNull ?? [];
              if (notifs.isEmpty) {
                return const Center(child: Text('No notifications yet', style: TextStyle(color: AppTheme.textSecondary)));
              }
              return ListView.builder(
                itemCount: notifs.length,
                itemBuilder: (context, index) {
                  final n = notifs[index];
                  return ListTile(
                    title: Text(n.title, style: const TextStyle(fontSize: 14)),
                    subtitle: Text(n.body, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    trailing: n.read ? null : const CircleAvatar(radius: 4, backgroundColor: AppTheme.primaryGreen),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
