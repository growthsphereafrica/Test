import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../core/services/speech_service.dart';
import '../../../core/utils/text_parser.dart';
import '../../../providers/transaction_provider.dart';

enum _Step { type, amount, description, confirm }

class RecordVoiceSheet extends ConsumerStatefulWidget {
  final String transactionType;
  final void Function(Map<String, dynamic> result)? onComplete;

  const RecordVoiceSheet({super.key, required this.transactionType, this.onComplete});

  @override
  ConsumerState<RecordVoiceSheet> createState() => _RecordVoiceSheetState();
}

class _RecordVoiceSheetState extends ConsumerState<RecordVoiceSheet> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  _Step _step = _Step.type;
  String _txType = 'income';
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  final _focusAmount = FocusNode();
  final _focusDesc = FocusNode();
  bool _isListening = false;
  String _spokenText = '';

  @override
  void initState() {
    super.initState();
    _txType = widget.transactionType;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _amountController.dispose();
    _descController.dispose();
    _focusAmount.dispose();
    _focusDesc.dispose();
    SpeechService.instance.stopListening();
    super.dispose();
  }

  void _startVoice() async {
    setState(() {
      _isListening = true;
      _spokenText = '';
    });
    await SpeechService.instance.startListening(
      onResult: (text) {
        setState(() {
          _spokenText = text;
          // Try to extract amount from spoken text
          final parsed = TextParser.parse(text: text, type: _txType);
          if (parsed.amount > 0) {
            _amountController.text = parsed.amount.toStringAsFixed(0);
          }
          if (parsed.description.isNotEmpty && parsed.description != 'Ton / Sale' && parsed.description != 'Ka / Cost') {
            _descController.text = parsed.description;
          }
        });
      },
    );
  }

  void _stopVoice() async {
    await SpeechService.instance.stopListening();
    setState(() => _isListening = false);
  }

  void _nextStep() {
    switch (_step) {
      case _Step.type:
        setState(() => _step = _Step.amount);
        _focusAmount.requestFocus();
      case _Step.amount:
        if (_amountController.text.isNotEmpty) {
          setState(() => _step = _Step.description);
          _focusDesc.requestFocus();
        }
      case _Step.description:
        setState(() => _step = _Step.confirm);
      case _Step.confirm:
        _save();
    }
  }

  void _prevStep() {
    switch (_step) {
      case _Step.amount:
        setState(() => _step = _Step.type);
      case _Step.description:
        setState(() => _step = _Step.amount);
      case _Step.confirm:
        setState(() => _step = _Step.description);
      default:
        break;
    }
  }

  void _save() {
    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) return;

    final desc = _descController.text.trim();
    final category = TextParser.detectCategory(desc);

    if (widget.onComplete != null) {
      widget.onComplete!({
        'amount': amount,
        'description': desc,
        'category': category,
        'itemName': desc,
        'qty': 1.0,
        'type': _txType,
      });
    } else {
      ref.read(transactionProvider.notifier).addTransaction(
        type: _txType,
        amount: amount,
        description: desc.isNotEmpty ? desc : (_txType == 'income' ? 'Ton / Sale' : 'Ka / Cost'),
        category: category,
        source: 'voice',
        rawText: _spokenText.isNotEmpty ? _spokenText : _descController.text,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_txType == 'income' ? '✓ Sale saved!' : '✓ Cost saved!'),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(_amountController.text) ?? 0;
    final canProceed = switch (_step) {
      _Step.type => true,
      _Step.amount => amount > 0,
      _Step.description => true,
      _Step.confirm => amount > 0,
    };

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.cardBorderDark,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Step Indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (i) {
              final currentIdx = _step.index;
              final isActive = i == currentIdx;
              final isDone = i < currentIdx;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 28 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isDone
                      ? AppTheme.primaryGreen
                      : isActive
                          ? AppTheme.accentGold
                          : AppTheme.cardBorderDark,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Text(
            ['Type', 'Amount', 'Description', 'Confirm'][_step.index],
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 2, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 20),

          // Step Content
          Expanded(
            child: SingleChildScrollView(
              child: switch (_step) {
                _Step.type => _buildTypeStep(),
                _Step.amount => _buildAmountStep(),
                _Step.description => _buildDescStep(),
                _Step.confirm => _buildConfirmStep(),
              },
            ),
          ),

          // Voice Mic (always visible)
          GestureDetector(
            onTap: _isListening ? _stopVoice : _startVoice,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _txType == 'income' ? AppTheme.primaryGreen : AppTheme.accentGold,
                    boxShadow: _isListening
                        ? [
                            BoxShadow(
                              color: (_txType == 'income' ? AppTheme.primaryGreen : AppTheme.accentGold)
                                  .withValues(alpha: 0.4 + (_pulseController.value * 0.4)),
                              blurRadius: 20 + (_pulseController.value * 15),
                              spreadRadius: 4 + (_pulseController.value * 6),
                            ),
                          ]
                        : [],
                  ),
                  child: Icon(_isListening ? Icons.mic : Icons.mic_none, size: 30, color: Colors.white),
                );
              },
            ),
          ),
          if (_spokenText.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.backgroundDark,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(_spokenText, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary), textAlign: TextAlign.center),
            ),
          ],
          const SizedBox(height: 16),

          // Navigation Buttons
          Row(
            children: [
              if (_step != _Step.type)
                OutlinedButton(
                  onPressed: _prevStep,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(60, 44),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Icon(Icons.arrow_back, size: 18),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: canProceed ? _nextStep : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(_step == _Step.confirm ? 'Save' : 'Next'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('What are you recording?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Wo re-twerɛ dɛn?',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        const SizedBox(height: 16),
        _TypeOption(
          label: 'Tɔn / Sale',
          sublabel: 'Woatɔn biribi',
          icon: Icons.trending_up,
          color: AppTheme.primaryGreen,
          active: _txType == 'income',
          onTap: () => setState(() => _txType = 'income'),
        ),
        const SizedBox(height: 8),
        _TypeOption(
          label: 'Ka / Cost',
          sublabel: 'Woka biribi ho sika',
          icon: Icons.trending_down,
          color: AppTheme.accentGold,
          active: _txType == 'expense',
          onTap: () => setState(() => _txType = 'expense'),
        ),
      ],
    );
  }

  Widget _buildAmountStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('How much?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Yɛ sɛn?',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        const SizedBox(height: 16),
        TextField(
          controller: _amountController,
          focusNode: _focusAmount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          decoration: InputDecoration(
            prefixText: 'GH₵ ',
            prefixStyle: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.primaryGreen),
            hintText: '0.00',
            hintStyle: const TextStyle(color: AppTheme.textSecondary),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            filled: true,
            fillColor: AppTheme.backgroundDark,
          ),
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildDescStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('What is it for?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Ɛyɛ dɛn nti?',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        const SizedBox(height: 16),
        TextField(
          controller: _descController,
          focusNode: _focusDesc,
          maxLines: 3,
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: 'e.g. Rice, Transport, Kenkey',
            hintStyle: const TextStyle(color: AppTheme.textSecondary),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            filled: true,
            fillColor: AppTheme.backgroundDark,
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmStep() {
    final amt = double.tryParse(_amountController.text) ?? 0;
    final category = TextParser.detectCategory(_descController.text);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PREVIEW', style: TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w900, color: AppTheme.textSecondary)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_txType == 'income' ? 'Sale / Tɔn' : 'Cost / Ka',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                Text(Formatters.formatMoney(amt),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.primaryGreen)),
              ],
            ),
            const SizedBox(height: 8),
            if (_descController.text.isNotEmpty)
              Text(_descController.text,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            Text('Category: $category',
                style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _TypeOption extends StatelessWidget {
  final String label;
  final String sublabel;
  final IconData icon;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  const _TypeOption({
    required this.label,
    required this.sublabel,
    required this.icon,
    required this.color,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.1) : AppTheme.backgroundDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? color : AppTheme.cardBorderDark,
            width: active ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: active ? color : AppTheme.textSecondary),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: active ? color : AppTheme.textPrimary)),
                Text(sublabel, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              ],
            ),
            const Spacer(),
            if (active) Icon(Icons.check_circle, color: color),
          ],
        ),
      ),
    );
  }
}
