import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../core/utils/text_parser.dart';
import '../../../providers/transaction_provider.dart';

class TypedTransactionSheet extends ConsumerStatefulWidget {
  final String type;
  final String? title;
  final String? initialText;
  final bool isOpen;

  const TypedTransactionSheet({
    super.key,
    required this.type,
    this.title,
    this.initialText,
    this.isOpen = false,
  });

  @override
  ConsumerState<TypedTransactionSheet> createState() => _TypedTransactionSheetState();
}

class _TypedTransactionSheetState extends ConsumerState<TypedTransactionSheet> {
  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _textController.text = widget.initialText ?? '';
  }

  @override
  void didUpdateWidget(covariant TypedTransactionSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen && !oldWidget.isOpen) {
      _textController.text = widget.initialText ?? '';
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isOpen) return const SizedBox.shrink();

    final text = _textController.text.trim();
    final parsed = text.isNotEmpty
        ? TextParser.parse(text: text, type: widget.type == 'income' ? 'income' : 'expense')
        : null;

    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        color: Colors.black54,
        child: GestureDetector(
          onTap: () {},
          child: DraggableScrollableSheet(
            initialChildSize: 0.75,
            minChildSize: 0.5,
            maxChildSize: 0.9,
            expand: false,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.cardBorderDark,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.title ?? (widget.type == 'income'
                          ? 'Kyerɛw Tɔn / Record Sales (Type)'
                          : 'Kyerɛw Ka / Record Cost (Type)'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: scrollController,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('TYPE REQUEST',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2, color: AppTheme.textSecondary)),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _textController,
                              maxLines: 4,
                              maxLength: 500,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: widget.type == 'income'
                                    ? 'e.g. sale 50 rice'
                                    : 'e.g. cost 20 transport',
                                hintStyle: const TextStyle(color: AppTheme.textSecondary),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                                filled: true,
                                fillColor: AppTheme.backgroundDark,
                              ),
                            ),
                            const SizedBox(height: 16),

                            const Text('PREVIEW',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2, color: AppTheme.textSecondary)),
                            const SizedBox(height: 8),
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text('Amount',
                                                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                              const SizedBox(height: 4),
                                              Text(
                                                parsed != null && parsed.amount > 0
                                                    ? Formatters.formatMoney(parsed.amount)
                                                    : '—',
                                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text('Category',
                                                  style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                              const SizedBox(height: 4),
                                              Text(
                                                parsed?.category ?? '—',
                                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Description: ',
                                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                        Expanded(
                                          child: Text(
                                            parsed?.description ?? '—',
                                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: text.isEmpty ? null : () => _save(text),
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text('SIE / SAVE', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: OutlinedButton(
                                onPressed: () => setState(() => _textController.clear()),
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text('CLEAR'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _save(String text) {
    final parsed = TextParser.parse(text: text, type: widget.type);
    if (parsed.amount <= 0) return;

    ref.read(transactionProvider.notifier).addTransaction(
      type: widget.type,
      amount: parsed.amount,
      description: parsed.description.isNotEmpty ? parsed.description : (widget.type == 'income' ? 'Sale' : 'Cost'),
      category: parsed.category,
      source: 'typed',
      rawText: text,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.type == 'income' ? '✓ Sale saved!' : '✓ Cost saved!'),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
    Navigator.pop(context);
  }
}
