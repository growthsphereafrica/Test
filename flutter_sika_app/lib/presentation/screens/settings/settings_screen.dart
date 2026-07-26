import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../config/theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/services/sound_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/subscription_provider.dart';
import '../../../providers/pension_provider.dart';
import '../../../providers/profile_provider.dart';
import '../referral/referral_screen.dart';
import '../help/help_screen.dart';
import '../admin/admin_export_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _soundEnabled = true;
  String _langPref = 'both'; // 'twi', 'en', 'both'
  final _phoneController = TextEditingController();
  final _momoController = TextEditingController();
  bool _loadedProfile = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _langPref = prefs.getString('langPref') ?? 'both';
      _soundEnabled = prefs.getBool('soundEnabled') ?? true;
      SoundService.instance.isEnabled = _soundEnabled;
    });
  }

  Future<void> _saveLangPref(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('langPref', value);
  }

  Future<void> _saveSoundPref(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('soundEnabled', value);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _momoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subState = ref.watch(subscriptionProvider);
    final pensionState = ref.watch(pensionProvider);
    final profileState = ref.watch(profileProvider);
    final sub = subState.valueOrNull;
    final pension = pensionState.valueOrNull;
    final profile = profileState.valueOrNull;

    // Load profile values once
    if (profile != null && !_loadedProfile) {
      _loadedProfile = true;
      _phoneController.text = profile.phone ?? '';
      _momoController.text = profile.momo ?? '';
    }

    final isPaid = sub?.isPaid ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.settings, color: AppTheme.primaryGreen),
            SizedBox(width: 8),
            Text('Nhyehyɛeɛ / Settings'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // --- Subscription Card ---
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: isPaid
                            ? AppTheme.primaryGreen.withValues(alpha: 0.15)
                            : AppTheme.cardBorderDark,
                        child: Icon(
                          isPaid ? Icons.star : Icons.shield,
                          color: isPaid ? AppTheme.primaryGreen : AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Tua Ka / Subscription',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 2),
                            Text(
                              isPaid
                                  ? 'Wɔatua ka — Pension ne Insurance wɔ mu. / Paid.'
                                  : 'Kwan a ɛyɛ kwa. / Free plan.',
                              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // Trial info
                  if (!isPaid && sub != null && sub.isInTrial) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.accentGold.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        'Nna ${sub.trialDaysRemaining} ka wo trial. / ${sub.trialDaysRemaining} days left.',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                  if (!isPaid && sub != null && sub.trialExpired) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.expenseRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Wo trial no awie! / Trial expired!',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.expenseRed),
                      ),
                    ),
                  ],
                  // Billing cycle
                  const SizedBox(height: 12),
                  const Text('Bɛre a wɔtua ka / Billing cycle',
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => ref.read(subscriptionProvider.notifier).updateBillingCycle('monthly'),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: (sub?.billingCycle ?? 'monthly') == 'monthly'
                                  ? AppTheme.primaryGreen
                                  : AppTheme.cardDark,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: (sub?.billingCycle ?? 'monthly') == 'monthly'
                                    ? AppTheme.primaryGreen
                                    : AppTheme.cardBorderDark,
                              ),
                            ),
                            child: Column(
                              children: [
                                const Text('Bosome / Monthly',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                Text(Formatters.formatMoney(sub?.priceMonthly ?? 200),
                                    style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => ref.read(subscriptionProvider.notifier).updateBillingCycle('yearly'),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: (sub?.billingCycle ?? 'monthly') == 'yearly'
                                  ? AppTheme.primaryGreen
                                  : AppTheme.cardDark,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: (sub?.billingCycle ?? 'yearly') == 'yearly'
                                    ? AppTheme.primaryGreen
                                    : AppTheme.cardBorderDark,
                              ),
                            ),
                            child: Column(
                              children: [
                                const Text('Afe / Yearly',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                Text(Formatters.formatMoney(sub?.priceYearly ?? 2000),
                                    style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: isPaid
                              ? AppTheme.primaryGreen.withValues(alpha: 0.15)
                              : AppTheme.cardBorderDark,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isPaid ? 'PAID / WƆATUA KA' : 'FREE / KWA',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isPaid ? AppTheme.primaryGreen : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          if (isPaid) {
                            ref.read(subscriptionProvider.notifier).downgrade();
                          } else {
                            ref.read(subscriptionProvider.notifier).upgrade();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPaid ? AppTheme.cardBorderDark : AppTheme.primaryGreen,
                        ),
                        child: Text(isPaid ? 'Sakra / Downgrade' : 'Tua ka / Upgrade'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // --- Pension Card (paid only) ---
          if (isPaid)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pension ne Insurance',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(
                      'Monthly contribution: GHS ${pension?.monthlyAmount ?? 50}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.cardDark,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                const Text('Sika Nyinaa / Total',
                                    style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                const SizedBox(height: 4),
                                Text(
                                  Formatters.formatMoney(pension?.totalContributed ?? 0),
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.cardDark,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                const Text('Abosome / Months',
                                    style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                const SizedBox(height: 4),
                                Text(
                                  '${pension?.monthCount ?? 0}',
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

          // --- Language Preference ---
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kasa / Language',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 4),
                  const Text('Paw kasa a wopɛ. / Choose your language preference.',
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _langButton('Twi', 'twi'),
                      const SizedBox(width: 8),
                      _langButton('English', 'en'),
                      const SizedBox(width: 8),
                      _langButton('Twi + Eng', 'both'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // --- Sound Toggle ---
          Card(
            child: SwitchListTile(
              title: const Text('Nne / Sound (KASA)',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Sɔ anaa dum voice narration. / Toggle voice prompts.',
                  style: TextStyle(fontSize: 12)),
              value: _soundEnabled,
              activeThumbColor: AppTheme.primaryGreen,
              onChanged: (val) {
                setState(() {
                  _soundEnabled = val;
                  SoundService.instance.isEnabled = val;
                });
                _saveSoundPref(val);
              },
            ),
          ),
          const SizedBox(height: 12),

          // --- Phone & MoMo ---
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Telefon ne MoMo / Phone & MoMo',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 4),
                  const Text('Sesa wo nɔma. / Update your numbers.',
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Telefon Nɔma / Phone Number',
                      hintText: '024 000 0000',
                      prefixIcon: Icon(Icons.phone),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _momoController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'MoMo Nɔma / MoMo Number',
                      hintText: '024 000 0000',
                      prefixIcon: Icon(Icons.account_balance_wallet),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // --- Email ---
          Card(
            child: ListTile(
              title: const Text('Email',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(ref.read(authProvider).valueOrNull?['email'] ?? '—',
                  style: const TextStyle(fontSize: 12)),
            ),
          ),
          const SizedBox(height: 12),

          // --- Quick Links ---
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.card_giftcard, color: AppTheme.primaryGreen),
                  title: const Text('Referral Program & Code'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ReferralScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.help_outline, color: AppTheme.primaryGreen),
                  title: const Text('Help & Voice Guides'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const HelpScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.file_download, color: AppTheme.accentGold),
                  title: const Text('Admin Export (Excel / CSV)'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AdminExportScreen())),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // --- Save Button ---
          ElevatedButton(
            onPressed: () async {
              await ref.read(profileProvider.notifier).updateProfile(
                phone: _phoneController.text.trim(),
                momo: _momoController.text.trim(),
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('✓ Asie / Saved'),
                  backgroundColor: AppTheme.primaryGreen,
                ));
              }
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            child: const Text('SIE / SAVE'),
          ),
          const SizedBox(height: 12),

          // --- Logout ---
          ElevatedButton.icon(
            onPressed: () {
              ref.read(authProvider.notifier).signOut();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout Account'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.expenseRed,
              minimumSize: const Size.fromHeight(50),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _langButton(String label, String value) {
    final selected = _langPref == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _langPref = value);
          _saveLangPref(value);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primaryGreen : AppTheme.cardDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: selected ? Colors.white : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
