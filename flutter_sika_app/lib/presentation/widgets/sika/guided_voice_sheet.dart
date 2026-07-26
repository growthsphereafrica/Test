import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/speech_service.dart';
import '../../../core/utils/text_parser.dart';
import '../../../providers/inventory_provider.dart';

enum GuidedMode { stock, cost, sale }

class GuidedResult {
  final GuidedMode mode;
  final String? itemName;
  final String? itemId;
  final int? qty;
  final double? costPerUnit;
  final double? amount;
  final String? description;

  const GuidedResult({
    required this.mode,
    this.itemName,
    this.itemId,
    this.qty,
    this.costPerUnit,
    this.amount,
    this.description,
  });

  GuidedResult copyWith({
    String? itemName,
    String? itemId,
    int? qty,
    double? costPerUnit,
    double? amount,
    String? description,
  }) {
    return GuidedResult(
      mode: mode,
      itemName: itemName ?? this.itemName,
      itemId: itemId ?? this.itemId,
      qty: qty ?? this.qty,
      costPerUnit: costPerUnit ?? this.costPerUnit,
      amount: amount ?? this.amount,
      description: description ?? this.description,
    );
  }
}

class _StepDef {
  final String key;
  final String kind; // "text", "number", "inventory-pick"
  final String label;
  final String twiPrompt;
  final String placeholder;

  const _StepDef({
    required this.key,
    required this.kind,
    required this.label,
    required this.twiPrompt,
    required this.placeholder,
  });
}

const Map<GuidedMode, List<_StepDef>> _steps = {
  GuidedMode.stock: [
    _StepDef(
      key: 'itemName',
      kind: 'text',
      label: 'Item / Ade\u025b',
      twiPrompt: 'B\u0254 ade\u025b no din.',
      placeholder: 'e.g. Rice',
    ),
    _StepDef(
      key: 'qty',
      kind: 'number',
      label: 'Quantity / Dodo\u0254',
      twiPrompt: 'B\u0254 dodo\u0254.',
      placeholder: 'e.g. 20',
    ),
    _StepDef(
      key: 'costPerUnit',
      kind: 'number',
      label: 'Cost per unit / Bo\u0254',
      twiPrompt: 'B\u0254 bo\u0254 baako.',
      placeholder: 'e.g. 50',
    ),
  ],
  GuidedMode.cost: [
    _StepDef(
      key: 'description',
      kind: 'text',
      label: 'Description / As\u025bm',
      twiPrompt: 'Ka de\u025b wotuaa ho ka.',
      placeholder: 'e.g. Transport',
    ),
    _StepDef(
      key: 'amount',
      kind: 'number',
      label: 'Amount / Sika',
      twiPrompt: 'B\u0254 sika dodo\u0254.',
      placeholder: 'e.g. 20',
    ),
  ],
  GuidedMode.sale: [
    _StepDef(
      key: 'itemName',
      kind: 'inventory-pick',
      label: 'Item / Ade\u025b',
      twiPrompt: 'B\u0254 ade\u025b a woat\u0254n no din.',
      placeholder: 'e.g. Rice',
    ),
    _StepDef(
      key: 'qty',
      kind: 'number',
      label: 'Quantity / Dodo\u0254',
      twiPrompt: 'B\u0254 dodo\u0254 a woat\u0254n.',
      placeholder: 'e.g. 5',
    ),
  ],
};

const Map<GuidedMode, String> _titles = {
  GuidedMode.stock: 'Fa stock ka ho / Add Stock (Voice)',
  GuidedMode.cost: 'Twer\u025b ka (Kasa) / Record Cost (Voice)',
  GuidedMode.sale: 'Twer\u025b t\u0254n (Kasa) / Record Sale (Voice)',
};

class GuidedVoiceSheet extends ConsumerStatefulWidget {
  final GuidedMode mode;
  final bool open;
  final ValueChanged<bool> onOpenChange;
  final ValueChanged<GuidedResult> onComplete;

  const GuidedVoiceSheet({
    super.key,
    required this.mode,
    required this.open,
    required this.onOpenChange,
    required this.onComplete,
  });

  @override
  ConsumerState<GuidedVoiceSheet> createState() => _GuidedVoiceSheetState();
}

class _GuidedVoiceSheetState extends ConsumerState<GuidedVoiceSheet> {
  int _stepIdx = 0;
  bool _reviewing = false;
  String _editText = '';
  bool _micBusy = false;

  // Parsed values
  String? _itemName;
  String? _itemId;
  int? _qty;
  double? _costPerUnit;
  double? _amount;
  String? _description;

  @override
  void initState() {
    super.initState();
    _checkSupport();
  }

  Future<void> _checkSupport() async {
    await SpeechService.instance.initialize();
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant GuidedVoiceSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open && !oldWidget.open) {
      _reset();
    }
  }

  void _reset() {
    _stepIdx = 0;
    _reviewing = false;
    _editText = '';
    _micBusy = false;
    _itemName = null;
    _itemId = null;
    _qty = null;
    _costPerUnit = null;
    _amount = null;
    _description = null;
    SpeechService.instance.stopListening();
  }

  _StepDef get _currentStep => _steps[widget.mode]![_stepIdx];
  List<_StepDef> get _allSteps => _steps[widget.mode]!;

  bool get _supported => SpeechService.instance.state != SpeechState.error;

  bool get _canConfirm {
    final step = _currentStep;
    final txt = _editText.trim();
    if (txt.isEmpty) return false;
    if (step.kind == 'number') {
      final n = Formatters.parseNumber(txt);
      return n != null && n > 0;
    }
    if (step.kind == 'inventory-pick') {
      return txt.isNotEmpty;
    }
    return txt.isNotEmpty;
  }

  void _startListening() async {
    await SpeechService.instance.stopListening();
    setState(() {
      _editText = '';
      _micBusy = true;
    });
    await SpeechService.instance.startListening(
      onResult: (text) {
        if (!mounted) return;
        setState(() {
          _editText = text;
          _micBusy = false;
        });
      },
    );
  }

  void _stopListening() async {
    await SpeechService.instance.stopListening();
    setState(() => _micBusy = false);
  }

  void _confirm() {
    if (!_canConfirm) return;
    final step = _currentStep;
    final txt = _editText.trim();
    switch (step.key) {
      case 'itemName':
        final match = _matchInventory(txt);
        if (match != null) {
          _itemName = match['name'] as String;
          _itemId = match['id'] as String;
          _costPerUnit = (match['cost'] as num).toDouble();
        } else {
          _itemName = txt;
        }
        break;
      case 'qty':
        _qty = Formatters.parseNumber(txt)?.toInt() ?? 0;
        break;
      case 'costPerUnit':
        _costPerUnit = Formatters.parseNumber(txt);
        break;
      case 'amount':
        _amount = Formatters.parseNumber(txt);
        break;
      case 'description':
        _description = txt;
        break;
    }
    _editText = '';
    SpeechService.instance.stopListening();
    if (_stepIdx + 1 < _allSteps.length) {
      setState(() => _stepIdx++);
    } else {
      setState(() => _reviewing = true);
    }
  }

  Map<String, dynamic>? _matchInventory(String text) {
    final inventory = ref.read(inventoryProvider).valueOrNull ?? [];
    final lower = text.toLowerCase();
    for (final item in inventory) {
      if (item.name.toLowerCase() == lower) {
        return {'id': item.id, 'name': item.name, 'cost': item.costPerUnit};
      }
    }
    for (final item in inventory) {
      if (item.name.toLowerCase().contains(lower) || lower.contains(item.name.toLowerCase())) {
        return {'id': item.id, 'name': item.name, 'cost': item.costPerUnit};
      }
    }
    return null;
  }

  void _back() {
    if (_reviewing) {
      setState(() => _reviewing = false);
      return;
    }
    if (_stepIdx > 0) {
      setState(() => _stepIdx--);
    }
  }

  void _redo() {
    SpeechService.instance.stopListening();
    setState(() {
      _editText = '';
    });
  }

  void _save() {
    double? computedAmount;
    if (widget.mode == GuidedMode.sale && _qty != null && _costPerUnit != null) {
      computedAmount = _qty! * _costPerUnit!;
    }
    final result = GuidedResult(
      mode: widget.mode,
      itemName: _itemName,
      itemId: _itemId,
      qty: _qty,
      costPerUnit: _costPerUnit,
      amount: computedAmount ?? _amount,
      description: _description,
    );
    widget.onComplete(result);
    widget.onOpenChange(false);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.open) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final step = _currentStep;

    return Stack(
      children: [
        GestureDetector(
          onTap: () => widget.onOpenChange(false),
          child: Container(color: Colors.black54),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Material(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: !_supported
                      ? _buildUnsupported(theme)
                      : _reviewing
                          ? _buildReview(theme)
                          : _buildSteps(theme, step),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnsupported(ThemeData theme) {
    return Column(
      children: [
        Center(
          child: Text(
            _titles[widget.mode]!,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            'Voice not supported on this device.',
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }

  Widget _buildSteps(ThemeData theme, _StepDef step) {
    final parsedPreview = _getParsedPreview();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            _titles[widget.mode]!,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Stepper
        Row(
          children: List.generate(_allSteps.length, (i) {
            final fraction = i < _stepIdx
                ? 1.0
                : i == _stepIdx
                    ? 0.6
                    : 0.0;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  color: theme.colorScheme.primary,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        Text(
          'STEP ${_stepIdx + 1} / ${_allSteps.length}',
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          step.label,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          step.twiPrompt,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        // Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SYSTEM HEARD',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: TextEditingController(text: _editText)
                        ..selection = TextSelection.fromPosition(
                          TextPosition(offset: (_editText).length),
                        ),
                      onChanged: (v) => setState(() => _editText = v),
                      decoration: InputDecoration(
                        hintText: _micBusy ? '\ud83c\udfa4 Listening\u2026' : step.placeholder,
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                      ),
                      keyboardType: step.kind == 'number'
                          ? const TextInputType.numberWithOptions(decimal: true)
                          : TextInputType.text,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.edit,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              if (_micBusy) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Listening\u2026 speak now',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
              if (parsedPreview != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Will save as: ',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          parsedPreview,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (step.kind == 'inventory-pick') ...[
                const SizedBox(height: 12),
                Text(
                  'OR TAP',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                _buildInventorySuggestions(theme),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Mic button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: _micBusy
              ? ElevatedButton.icon(
                  onPressed: _stopListening,
                  icon: const Icon(Icons.stop),
                  label: const Text('Gyae / Stop'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    foregroundColor: theme.colorScheme.onSecondaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                )
              : ElevatedButton.icon(
                  onPressed: _startListening,
                  icon: const Icon(Icons.mic),
                  label: Text(
                    _editText.trim().isEmpty
                        ? 'Ka / Tap to speak'
                        : 'Y\u025b bio / Speak again',
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 12),
        // Confirm + Redo
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _micBusy ? null : _redo,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Redo'),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: (_canConfirm && !_micBusy)
                      ? () => _confirm()
                      : null,
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(
                    _stepIdx + 1 == _allSteps.length ? 'Review' : 'Next',
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Back
        SizedBox(
          width: double.infinity,
          height: 40,
          child: TextButton.icon(
            onPressed: _stepIdx == 0 ? null : _back,
            icon: const Icon(Icons.arrow_back, size: 14),
            label: const Text('San k\u0254 akyi / Back'),
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReview(ThemeData theme) {
    final computedAmount = widget.mode == GuidedMode.sale && _qty != null && _costPerUnit != null
        ? _qty! * _costPerUnit!
        : _amount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            _titles[widget.mode]!,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Hw\u025b na s\u025b \u025b\u025b a, sie. / Review and save.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (_itemName != null)
          _reviewField(theme, 'Item / Ade\u025b', _itemName!, (v) => _itemName = v),
        if (_description != null)
          _reviewField(theme, 'Description / As\u025bm', _description!, (v) => _description = v),
        if (_qty != null)
          _reviewField(theme, 'Qty / Dodo\u0254', _qty!.toString(), (v) => _qty = int.tryParse(v)),
        if (_costPerUnit != null)
          _reviewField(theme, 'Cost / Bo\u0254', _costPerUnit!.toStringAsFixed(0), (v) => _costPerUnit = double.tryParse(v)),
        if (widget.mode == GuidedMode.cost && _amount != null)
          _reviewField(theme, 'Amount / Sika', _amount!.toStringAsFixed(0), (v) => _amount = double.tryParse(v)),
        if (widget.mode == GuidedMode.sale && computedAmount != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text(
                  'Total / Nyinaa: ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  'GHS ${computedAmount.toStringAsFixed(2)}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: const Text('Sie / Save'),
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: _back,
            icon: const Icon(Icons.arrow_back),
            label: const Text('San k\u0254 akyi / Back'),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _reviewField(ThemeData theme, String label, String value, ValueChanged<String> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: TextEditingController(text: value)
              ..selection = TextSelection.fromPosition(
                TextPosition(offset: value.length),
              ),
            onChanged: onChanged,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventorySuggestions(ThemeData theme) {
    final inventory = ref.watch(inventoryProvider).valueOrNull ?? [];
    if (inventory.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: inventory.take(8).map((item) {
        return ActionChip(
          label: Text(
            item.name,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          onPressed: () => setState(() => _editText = item.name),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: theme.colorScheme.outline),
          ),
        );
      }).toList(),
    );
  }

  String? _getParsedPreview() {
    final txt = _editText.trim();
    if (txt.isEmpty) return null;
    final step = _currentStep;
    if (step.kind == 'number') {
      final n = Formatters.parseNumber(txt);
      return n != null ? n.toStringAsFixed(0) : '\u26a0 no number detected';
    }
    if (step.kind == 'inventory-pick') {
      final match = _matchInventory(txt);
      if (match != null) return '${match['name']} (matched)';
      return txt;
    }
    return txt;
  }
}
