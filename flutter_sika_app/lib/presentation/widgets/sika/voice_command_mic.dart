import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../core/services/speech_service.dart';

class VoiceCommandMic extends ConsumerStatefulWidget {
  final void Function(int tabIndex, {String? route, Object? arguments}) onNavigate;

  const VoiceCommandMic({super.key, required this.onNavigate});

  @override
  ConsumerState<VoiceCommandMic> createState() => _VoiceCommandMicState();
}

class _VoiceCommandMicState extends ConsumerState<VoiceCommandMic> {
  bool _isListening = false;
  String _transcript = '';
  final List<String> _history = [];

  static const Map<String, int> _twiNumberMap = {
    'baako': 0, 'baa': 0, 'mia': 0, 'hwee': 0,
    'mmienu': 1, 'enu': 1, 'mienu': 1,
    'mmiensa': 2, 'ensa': 2, 'miensa': 2,
    'enan': 3, 'ena': 3, 'mienan': 3,
    'enum': 4, 'num': 4, 'mienum': 4,
    'nsia': 5, 'sia': 5, 'miensia': 5,
    'nson': 6, 'son': 6, 'mienson': 6,
    'nwotwe': 7, 'wotwe': 7, 'mienwotwe': 7,
    'nwɔtwe': 7, 'mienwɔtwe': 7,
  };

  static const Map<String, int> _englishNumberMap = {
    'zero': 0, 'one': 1, 'two': 2, 'three': 3,
    'four': 4, 'five': 5, 'six': 6, 'seven': 7, 'eight': 8, 'nine': 9,
  };

  static const Map<String, int> _digitMap = {
    '0': 0, '1': 1, '2': 2, '3': 3, '4': 4,
    '5': 5, '6': 6, '7': 7, '8': 8, '9': 9,
  };

  static const Map<int, int> _tabIndexMap = {
    0: 0,
    1: 1,
    2: 2,
    3: 3,
  };

  void _startListening() async {
    setState(() {
      _isListening = true;
      _transcript = '';
    });
    await SpeechService.instance.startListening(
      onResult: (text) {
        setState(() => _transcript = text);
        _processCommand(text);
      },
      localeId: 'en_GH',
    );
  }

  void _stopListening() async {
    await SpeechService.instance.stopListening();
    setState(() => _isListening = false);
  }

  int? _parseCommand(String text) {
    final lower = text.toLowerCase().trim();

    if (lower.contains('home') || lower.contains('fie')) return 0;
    if (lower.contains('history') || lower.contains('nsɛm')) return 1;
    if (lower.contains('dashboard') || lower.contains('nsɛm') && lower.contains('adwuma')) return 2;
    if (lower.contains('inventory') || lower.contains('stock') || lower.contains('agya')) return 3;
    if (lower.contains('settings') || lower.contains('nhyehyɛe')) return 4;
    if (lower.contains('back') || lower.contains('san')) return -1;

    for (final entry in _twiNumberMap.entries) {
      if (lower.contains(entry.key)) {
        return entry.value;
      }
    }

    for (final entry in _englishNumberMap.entries) {
      if (lower.contains(entry.key)) {
        return entry.value;
      }
    }

    for (final entry in _digitMap.entries) {
      if (RegExp(r'\b' + entry.key + r'\b').hasMatch(lower)) {
        return entry.value;
      }
    }

    return null;
  }

  void _processCommand(String text) {
    final tab = _parseCommand(text);
    if (tab == null) return;

    _stopListening();

    if (tab == -1) {
      Navigator.of(context).maybePop();
      _history.add('$text → Back');
      return;
    }

    final tabIndex = _tabIndexMap[tab];
    if (tabIndex != null) {
      widget.onNavigate(tabIndex);
      _history.add('$text → Tab $tabIndex');
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: const Text('Voice Commands', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Twi / English', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentGold)),
              SizedBox(height: 8),
              Text('"Mia" + number → Navigate to menu item', style: TextStyle(color: AppTheme.textSecondary)),
              Text('"Fie" or "Home" → Go to Home', style: TextStyle(color: AppTheme.textSecondary)),
              Text('"Nsɛm" or "History" → Go to History', style: TextStyle(color: AppTheme.textSecondary)),
              Text('"San" or "Back" → Go back', style: TextStyle(color: AppTheme.textSecondary)),
              SizedBox(height: 8),
              Text('Twi Numbers:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentGold)),
              Text('1: Mia / Baako\n2: Mmienu\n3: Mmiensa\n4: Enan\n5: Enum\n6: Nsia\n7: Nson\n8: Nwotwe\n0: Hwee', style: TextStyle(color: AppTheme.textSecondary)),
              SizedBox(height: 8),
              Text('Menu Numbers:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentGold)),
              Text('0: Home\n1: History\n2: Dashboard\n3: Stock', style: TextStyle(color: AppTheme.textSecondary)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Command history chips
        if (_history.isNotEmpty)
          Container(
            height: 36,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _history.length.clamp(0, 5),
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (ctx, i) {
                final idx = _history.length - 1 - i;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(_history[idx],
                      style: const TextStyle(fontSize: 11, color: AppTheme.primaryGreen)),
                );
              },
            ),
          ),

        // Transcript display
        if (_transcript.isNotEmpty)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.cardBorderDark),
            ),
            child: Row(
              children: [
                const Icon(Icons.mic, size: 16, color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_transcript,
                      style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary)),
                ),
              ],
            ),
          ),

        // Mic button row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.help_outline, size: 20, color: AppTheme.textSecondary),
              onPressed: _showHelp,
              tooltip: 'Help',
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _isListening ? _stopListening : _startListening,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isListening ? AppTheme.expenseRed : AppTheme.primaryGreen,
                  boxShadow: _isListening
                      ? [
                          BoxShadow(
                            color: AppTheme.expenseRed.withValues(alpha: 0.4),
                            blurRadius: 20,
                            spreadRadius: 4,
                          ),
                        ]
                      : [],
                ),
                child: Icon(
                  _isListening ? Icons.stop : Icons.mic,
                  size: 28,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              icon: const Icon(Icons.close, size: 20, color: AppTheme.textSecondary),
              onPressed: () => Navigator.pop(context),
              tooltip: 'Close',
            ),
          ],
        ),
      ],
    );
  }
}
