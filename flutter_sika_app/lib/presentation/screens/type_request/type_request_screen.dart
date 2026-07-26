import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../core/utils/text_parser.dart';
import '../../../providers/transaction_provider.dart';

enum Intent { sale, cost, stock }

class TypeRequestScreen extends ConsumerStatefulWidget {
  const TypeRequestScreen({super.key});

  @override
  ConsumerState<TypeRequestScreen> createState() => _TypeRequestScreenState();
}

class _TypeRequestScreenState extends ConsumerState<TypeRequestScreen> {
  final _controller = TextEditingController();
  String? _error;
  Intent _intent = Intent.sale;
  ParsedTransaction? _parsed;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _normalize(String text) {
    return text.toLowerCase().replaceAll(RegExp(r'[\u0300-\u036f]'), '').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Intent _detectIntent(String text) {
    final t = _normalize(text);
    if (RegExp(r'\b(stock|inventory|gu so|fa gu so|nneema|nneɛma)\b').hasMatch(t)) return Intent.stock;
    if (RegExp(r'\b(cost|expense|ka|tua ka|ka ho)\b').hasMatch(t)) return Intent.cost;
    if (RegExp(r'\b(sale|sell|ton|tɔn|tɔn sika)\b').hasMatch(t)) return Intent.sale;
    return Intent.sale;
  }

  void _setIntentPrefix(Intent next) {
    final trimmed = _controller.text.trimLeft();
    final rest = trimmed.replaceFirst(RegExp(r'^(sale|cost|stock)\b\s*', caseSensitive: false), '');
    final prefix = next == Intent.sale ? 'sale ' : next == Intent.cost ? 'cost ' : 'stock ';
    _controller.text = '$prefix$rest';
    _controller.selection = TextSelection.fromPosition(TextPosition(offset: _controller.text.length));
    setState(() => _intent = next);
  }

  void _onTextChanged(String text) {
    final detected = _detectIntent(text);
    final parsed = text.trim().isNotEmpty
        ? TextParser.parse(text: text.trim(), type: detected == Intent.stock ? 'sale' : detected == Intent.cost ? 'expense' : 'income')
        : null;
    setState(() {
      _intent = detected;
      _error = text.trim().isEmpty ? null : (text.trim().length > 500 ? 'Too long (max 500)' : null);
      _parsed = parsed;
    });
  }

  void _onConfirm() {
    final text = _controller.text.trim();
    if (text.isEmpty || text.length > 500) return;

    final currentIntent = _detectIntent(text);

    if (currentIntent == Intent.stock) {
      Navigator.pop(context, {'type': 'stock', 'text': text});
      return;
    }

    final parsed = TextParser.parse(text: text, type: currentIntent == Intent.cost ? 'expense' : 'income');
    if (parsed.amount <= 0) return;

    ref.read(transactionProvider.notifier).addTransaction(
      type: currentIntent == Intent.cost ? 'expense' : 'income',
      amount: parsed.amount,
      description: parsed.description,
      category: parsed.category,
      source: 'manual',
      rawText: parsed.rawText,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(currentIntent == Intent.sale ? '✓ Sale saved / Tɔn ayi ama wo' : '✓ Cost saved / Ka ayi ama wo'),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
    _controller.clear();
    setState(() {
      _parsed = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isValid = _controller.text.trim().isNotEmpty && _controller.text.length <= 500 && _parsed != null && _parsed!.amount > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kyerɛw / Type'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(30),
          child: Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('TYPE',
                style: TextStyle(fontSize: 10, letterSpacing: 3, color: AppTheme.textSecondary)),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Input Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Type what you want to do (Sales, Cost, or Stock).',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text('Kyerɛw wo asɛm (Twi/English). Yɛbɛhyɛ mu na wo asi so.',
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _controller,
                    onChanged: _onTextChanged,
                    maxLength: 500,
                    maxLines: 4,
                    minLines: 3,
                    decoration: InputDecoration(
                      hintText: 'sale 50 rice • cost 20 transport • stock rice 5 pcs cost 12',
                      hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: AppTheme.backgroundDark,
                      counterText: '',
                    ),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(color: AppTheme.expenseRed, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                  const SizedBox(height: 8),
                  Text.rich(TextSpan(children: [
                    const TextSpan(text: 'Detected: ', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    TextSpan(
                      text: _intent.name.toUpperCase(),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppTheme.primaryGreen),
                    ),
                  ])),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Preview
          if (_parsed != null && _parsed!.amount > 0)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PREVIEW',
                        style: TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w900, color: AppTheme.textSecondary)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Amount:', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                              Text(_parsed!.amount.toStringAsFixed(0),
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Category:', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                              Text(_parsed!.category,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text('Desc:', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    Text(_parsed!.description, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),

          // Intent Buttons (1-3)
          Row(
            children: [
              Expanded(
                child: _IntentButton(
                  label: '1',
                  subtitle: 'Nneɛma Wotɔn',
                  active: _intent == Intent.sale,
                  onTap: () => _setIntentPrefix(Intent.sale),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _IntentButton(
                  label: '2',
                  subtitle: 'Ka Wobo',
                  active: _intent == Intent.cost,
                  onTap: () => _setIntentPrefix(Intent.cost),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _IntentButton(
                  label: '3',
                  subtitle: 'Nneɛma',
                  active: _intent == Intent.stock,
                  onTap: () => _setIntentPrefix(Intent.stock),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _controller.clear();
                    setState(() {
                      _parsed = null;
                      _error = null;
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: isValid ? _onConfirm : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Confirm / Save'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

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
  }
}

class _IntentButton extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool active;
  final VoidCallback onTap;

  const _IntentButton({
    required this.label,
    required this.subtitle,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? AppTheme.primaryGreen : AppTheme.backgroundDark,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? AppTheme.primaryGreen : AppTheme.cardBorderDark,
          ),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: active ? Colors.white : AppTheme.primaryGreen,
              child: Text(label,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: active ? AppTheme.primaryGreen : Colors.white)),
            ),
            const SizedBox(height: 4),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}
