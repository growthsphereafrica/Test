import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../core/services/speech_service.dart';
import '../../../core/services/sound_service.dart';
import '../../../core/utils/text_parser.dart';
import '../../../providers/transaction_provider.dart';

class LiveScreen extends ConsumerStatefulWidget {
  const LiveScreen({super.key});

  @override
  ConsumerState<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends ConsumerState<LiveScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _isListening = false;
  bool _isMuted = false;
  String _statusText = 'Mia mic no na kasa / Tap mic to speak';
  String _lastTranscript = '';
  Timer? _autoStopTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _autoStopTimer?.cancel();
    SpeechService.instance.stopListening();
    super.dispose();
  }

  void _toggleListening() {
    if (_isListening) {
      _stopListening();
    } else {
      _startListening();
    }
  }

  void _startListening() async {
    setState(() {
      _isListening = true;
      _statusText = 'Kasa... / Listening...';
      _lastTranscript = '';
    });

    await SpeechService.instance.startListening(
      onResult: (text) {
        setState(() {
          _lastTranscript = text;
          _processCommand(text);
        });
      },
    );

    // Auto-stop after 30 seconds
    _autoStopTimer?.cancel();
    _autoStopTimer = Timer(const Duration(seconds: 30), () {
      if (_isListening) _stopListening();
    });
  }

  void _stopListening() async {
    await SpeechService.instance.stopListening();
    _autoStopTimer?.cancel();
    setState(() {
      _isListening = false;
      if (_lastTranscript.isEmpty) {
        _statusText = 'Mia mic no na kasa / Tap mic to speak';
      }
    });
  }

  void _processCommand(String text) {
    final lower = text.toLowerCase().trim();

    // Voice commands matching web version
    if (lower.contains('kasa') || lower.contains('mute')) {
      setState(() => _isMuted = !_isMuted);
      SoundService.instance.isEnabled = !_isMuted;
      return;
    }

    // Parse as transaction
    final parsed = TextParser.parse(text: text, type: 'income');
    if (parsed.amount > 0) {
      setState(() => _statusText = 'Nhyehyɛe: GHS ${parsed.amount.toStringAsFixed(2)} — ${parsed.description}');
      ref.read(transactionProvider.notifier).addTransaction(
        type: 'income',
        amount: parsed.amount,
        description: parsed.description.isNotEmpty ? parsed.description : 'Voice Sale',
        category: parsed.category,
        source: 'voice',
        rawText: text,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ Sale saved: GHS ${parsed.amount.toStringAsFixed(2)}'),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
    } else {
      setState(() => _statusText = 'Ndaase: $text');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live / Voice Assistant'),
        actions: [
          IconButton(
            icon: Icon(_isMuted ? Icons.volume_off : Icons.volume_up,
                color: _isMuted ? AppTheme.expenseRed : AppTheme.primaryGreen),
            onPressed: () {
              setState(() => _isMuted = !_isMuted);
              SoundService.instance.isEnabled = !_isMuted;
            },
            tooltip: _isMuted ? 'Unmute' : 'Mute',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Status text
              Text(_statusText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
              const SizedBox(height: 40),

              // Mic button with pulse
              GestureDetector(
                onTap: _toggleListening,
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    return Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isListening ? AppTheme.expenseRed : AppTheme.primaryGreen,
                        boxShadow: _isListening
                            ? [
                                BoxShadow(
                                  color: AppTheme.expenseRed.withValues(alpha: 0.3 + (_pulseController.value * 0.4)),
                                  blurRadius: 30 + (_pulseController.value * 20),
                                  spreadRadius: 8 + (_pulseController.value * 10),
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: AppTheme.primaryGreen.withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  spreadRadius: 4,
                                ),
                              ],
                      ),
                      child: Icon(
                        _isListening ? Icons.mic : Icons.mic_none,
                        size: 56,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 40),

              // Transcript display
              if (_lastTranscript.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.cardBorderDark),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('DEɛ WOKAE / WHAT YOU SAID',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2, color: AppTheme.textSecondary)),
                      const SizedBox(height: 8),
                      Text(_lastTranscript,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // Quick hints
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Voice Commands / Nea wobɛtumi ka:',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      _hintRow('"Sale 50 rice" — Record a sale'),
                      _hintRow('"Cost 20 transport" — Record a cost'),
                      _hintRow('"KASA" / "MUTE" — Toggle sound'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hintRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          const Icon(Icons.mic, size: 14, color: AppTheme.primaryGreen),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary))),
        ],
      ),
    );
  }
}
