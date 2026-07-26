import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../config/theme.dart';
import '../../../providers/profile_provider.dart';

const _lsReferralKey = 'sika_kasa_referral_v1';

class ReferralScreen extends ConsumerStatefulWidget {
  const ReferralScreen({super.key});

  @override
  ConsumerState<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends ConsumerState<ReferralScreen> {
  bool _copied = false;
  String? _persistedCode;

  @override
  void initState() {
    super.initState();
    _loadPersistedCode();
  }

  Future<void> _loadPersistedCode() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_lsReferralKey);
    if (saved != null && mounted) {
      setState(() => _persistedCode = saved);
    }
  }

  String _generateCode(String? phone) {
    final digits = (phone ?? '0000').replaceAll(RegExp(r'[^0-9]'), '');
    final last4 = digits.length >= 4 ? digits.substring(digits.length - 4) : digits.padRight(4, '0');
    final rand = DateTime.now().millisecondsSinceEpoch.toRadixString(36).substring(2, 5).toUpperCase();
    return 'BP-$last4$rand';
  }

  Future<String> _getCode(String? phone) async {
    if (_persistedCode != null) return _persistedCode!;
    final code = _generateCode(phone);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lsReferralKey, code);
    if (mounted) setState(() => _persistedCode = code);
    return code;
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).valueOrNull;

    return FutureBuilder<String>(
      future: _getCode(profile?.phone),
      builder: (context, snapshot) {
        final code = snapshot.data ?? _persistedCode ?? 'BP-0000';

        final signupLink = 'https://businesspadi.app/login?ref=$code';
        final shareText = '🟢 Try *Business Padi* — the easiest way to track your sales & costs!\n\n'
            'Sign up free with my link:\n👉 $signupLink\n\n'
            'Referral code: *$code*\n\n'
            '📱 Works on any phone. Voice commands in Twi! 🇬🇭';

        // Save referral code to profile
        if (profile?.referralCode != code) {
          Future.microtask(() => ref.read(profileProvider.notifier).updateProfile(referralCode: code));
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Frɛfrɛ / Referral'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Center(
                child: Text(
                  'FRƐFRƐ / REFERRAL',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
              ),
              const Center(
                child: Text(
                  'KYƐ NA NYA / SHARE & EARN',
                  style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, letterSpacing: 2),
                ),
              ),
              const SizedBox(height: 20),

              // QR Code Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.download, size: 36, color: AppTheme.primaryGreen),
                      const SizedBox(height: 12),
                      const Text('Download Business Padi',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 4),
                      const Text('Scan wo QR code no na wo download app no.',
                          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: QrImageView(
                          data: signupLink,
                          size: 150,
                          backgroundColor: Colors.white,
                          eyeStyle: const QrEyeStyle(
                            eyeShape: QrEyeShape.square,
                            color: Colors.black,
                          ),
                          dataModuleStyle: const QrDataModuleStyle(
                            dataModuleShape: QrDataModuleShape.square,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Store badges
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _StoreBadge(
                            label: '▶ Google Play',
                            onTap: () => _launchUrl('https://play.google.com/store/apps/details?id=com.businesspadi.app'),
                          ),
                          const SizedBox(width: 12),
                          _StoreBadge(
                            label: ' App Store',
                            onTap: () => _launchUrl('https://apps.apple.com/app/business-padi/id123456789'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Referral Code Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AppTheme.primaryGreen,
                        radius: 24,
                        child: Icon(Icons.people, color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      const Text('Wo Referral Code / Your Code',
                          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.4), width: 2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(code,
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold,
                                    letterSpacing: 2, color: AppTheme.primaryGreen)),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: Icon(_copied ? Icons.check : Icons.copy, size: 18),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: code));
                                setState(() => _copied = true);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Ayi adi! / Copied!'), backgroundColor: AppTheme.primaryGreen),
                                );
                                Future.delayed(const Duration(seconds: 2), () => setState(() => _copied = false));
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Share Buttons
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Kyɛ ma wo nnamfoɔ / Share with friends',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 4),
                      const Text('Frɛ wo nnamfoɔ na wɔn nso bedi Business Padi ho dwuma.',
                          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final url = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(shareText)}');
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url, mode: LaunchMode.externalApplication);
                            }
                          },
                          icon: const Icon(Icons.chat, size: 18),
                          label: const Text('WhatsApp'),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () => Share.share(shareText),
                          icon: const Icon(Icons.share),
                          label: const Text('Kyɛ / Share'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: shareText));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Nkra ayi adi! / Message copied!'), backgroundColor: AppTheme.primaryGreen),
                            );
                          },
                          icon: const Icon(Icons.copy),
                          label: const Text('Yi nkra adi / Copy Message'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Preview
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Deɛ wɔbɛhwɛ / Preview',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.backgroundDark,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(shareText,
                            style: const TextStyle(fontSize: 12, height: 1.5, color: AppTheme.textPrimary)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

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
      },
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _StoreBadge extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _StoreBadge({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.textPrimary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1, color: AppTheme.backgroundDark)),
      ),
    );
  }
}
