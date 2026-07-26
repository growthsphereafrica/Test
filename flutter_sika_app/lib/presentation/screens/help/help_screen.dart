import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../core/services/sound_service.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mboa / Help'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Play Help Button
          Card(
            child: ListTile(
              leading: const Icon(Icons.play_circle_fill, color: AppTheme.primaryGreen, size: 36),
              title: const Text('PLAY HELP', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Twi nnɛ / Listen to Twi guide'),
              onTap: () {
                SoundService.instance.playCustomAudio('assets/audio/help.ogg');
              },
            ),
          ),
          const SizedBox(height: 20),

          // Tutorial Cards (matching web)
          const Text('VIDEO TUTORIALS',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2, color: AppTheme.textSecondary)),
          const SizedBox(height: 12),

          const _TutorialCard(
            n: '1',
            title: 'Dashboard',
            description: 'Hwɛ wo sika ne nneɛma woatɔn. / View your money and sales.',
            icon: Icons.dashboard,
            audio: 'assets/audio/dashboard.ogg',
          ),
          const _TutorialCard(
            n: '2',
            title: 'Stock / Inventory',
            description: 'Fa nneɛma bra ma wo shop. / Add stock to your shop.',
            icon: Icons.inventory_2,
            audio: 'assets/audio/stock.ogg',
          ),
          const _TutorialCard(
            n: '3',
            title: 'Record Cost',
            description: 'Twerɛ ka a wobo so. / Log your expenses.',
            icon: Icons.trending_down,
            audio: 'assets/audio/cost.ogg',
          ),
          const _TutorialCard(
            n: '4',
            title: 'Record Sales',
            description: 'Twerɛ nneɛma a woatɔn. / Log your sales.',
            icon: Icons.trending_up,
            audio: 'assets/audio/sales.ogg',
          ),
          const _TutorialCard(
            n: '5',
            title: 'Receipt',
            description: 'Yɛ wo risit. / Generate your receipt.',
            icon: Icons.receipt_long,
            audio: 'assets/audio/receipt.ogg',
          ),
          const _TutorialCard(
            n: '6',
            title: 'Referral',
            description: 'Frɛ wo nnamfoɔ bra. / Refer friends to join.',
            icon: Icons.people,
            audio: 'assets/audio/referral.ogg',
          ),
          const _TutorialCard(
            n: '7',
            title: 'Settings',
            description: 'Sɛt wo ho. / Customize your app.',
            icon: Icons.settings,
            audio: 'assets/audio/settings.ogg',
          ),
          const SizedBox(height: 20),

          // FAQs
          const Text('FREQUENTLY ASKED QUESTIONS',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2, color: AppTheme.textSecondary)),
          const SizedBox(height: 12),
          const ExpansionTile(
            title: Text('How do I record a sale by voice?', style: TextStyle(fontSize: 14)),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Tap the big green microphone button on the bottom navigation bar. Say something like "Sold 50 Ghana cedi Kente print". The app will automatically capture 50 GH₵ and categorise it as Sales!',
                    style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
          const ExpansionTile(
            title: Text('Can I use the app without internet?', style: TextStyle(fontSize: 14)),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Yes! All keypad entries and calculations work offline. When you reconnect to internet, your data will sync to the server automatically.',
                    style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
          const ExpansionTile(
            title: Text('How do I generate a customer receipt?', style: TextStyle(fontSize: 14)),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Go to Receipt tab, and you will see today\'s auto-generated receipt. Tap Share to send it as an image to your customer on WhatsApp!',
                    style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Go Home
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.home, size: 18),
              label: const Text('KƆ FIE / GO HOME'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TutorialCard extends StatelessWidget {
  final String n;
  final String title;
  final String description;
  final IconData icon;
  final String audio;

  const _TutorialCard({
    required this.n,
    required this.title,
    required this.description,
    required this.icon,
    required this.audio,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.15),
          child: Text(n, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryGreen)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(description, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        trailing: IconButton(
          icon: const Icon(Icons.play_circle_outline, color: AppTheme.primaryGreen, size: 28),
          onPressed: () => SoundService.instance.playCustomAudio(audio),
        ),
      ),
    );
  }
}
