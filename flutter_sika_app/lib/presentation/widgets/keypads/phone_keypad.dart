import 'package:flutter/material.dart';
import '../../../config/theme.dart';

class PhoneKeypad extends StatelessWidget {
  final Function(String digit) onDigitTap;
  final VoidCallback onDeleteTap;
  final VoidCallback onClearTap;
  final VoidCallback onSubmitTap;
  final String submitLabel;

  const PhoneKeypad({
    super.key,
    required this.onDigitTap,
    required this.onDeleteTap,
    required this.onClearTap,
    required this.onSubmitTap,
    this.submitLabel = 'SAVE',
  });

  Widget _buildKey(String label, {VoidCallback? onTap, Color? color, Color? textColor}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Material(
          color: color ?? AppTheme.cardDark,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap ?? () => onDigitTap(label),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.cardBorderDark),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textColor ?? AppTheme.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _buildKey('1'),
            _buildKey('2'),
            _buildKey('3'),
          ],
        ),
        Row(
          children: [
            _buildKey('4'),
            _buildKey('5'),
            _buildKey('6'),
          ],
        ),
        Row(
          children: [
            _buildKey('7'),
            _buildKey('8'),
            _buildKey('9'),
          ],
        ),
        Row(
          children: [
            _buildKey('.', onTap: () => onDigitTap('.')),
            _buildKey('0'),
            _buildKey(
              '⌫',
              onTap: onDeleteTap,
              color: Colors.red.withValues(alpha: 0.2),
              textColor: Colors.redAccent,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6.0),
                child: ElevatedButton(
                  onPressed: onSubmitTap,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppTheme.primaryGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    submitLabel,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
