import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import 'post_market_details_screen.dart';

class PostMarketMediaScreen extends StatefulWidget {
  const PostMarketMediaScreen({super.key});

  @override
  State<PostMarketMediaScreen> createState() => _PostMarketMediaScreenState();
}

class _PostMarketMediaScreenState extends State<PostMarketMediaScreen> {
  void _navigateToDetails(String type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PostMarketDetailsScreen(
          mediaType: type,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppTheme.primaryGreen,
        title: const Text(
          'Fa Adeɛ Ba / Add Stock',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Step 1/2: Hwɛ fa Mfonini anaa Video',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 24),
            _MediaOptionCard(
              number: '1',
              title: 'Twa Mfonini / Take Photo',
              subtitle: 'Use camera to snap a photo',
              icon: Icons.camera_alt_outlined,
              onTap: () => _navigateToDetails('photo'),
            ),
            const SizedBox(height: 16),
            _MediaOptionCard(
              number: '2',
              title: 'Gallery',
              subtitle: 'Pick a photo from your gallery',
              icon: Icons.photo_library_outlined,
              onTap: () => _navigateToDetails('photo'),
            ),
            const SizedBox(height: 16),
            _MediaOptionCard(
              number: '3',
              title: 'Twa Video / Record Reel',
              subtitle: 'Record a video clip for reels',
              icon: Icons.videocam_outlined,
              onTap: () => _navigateToDetails('video'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaOptionCard extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _MediaOptionCard({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppTheme.primaryGreen, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          number,
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFCBD5E1)),
          ],
        ),
      ),
    );
  }
}
