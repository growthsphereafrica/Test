import 'package:flutter/material.dart';
import '../../../config/theme.dart';

class NumberBadge extends StatelessWidget {
  final String n;
  final bool highlight;
  final double size;

  const NumberBadge({
    super.key,
    required this.n,
    this.highlight = false,
    this.size = 28,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: highlight
            ? Colors.white.withValues(alpha: 0.25)
            : AppTheme.primaryGreen.withValues(alpha: 0.15),
      ),
      child: Center(
        child: Text(
          n,
          style: TextStyle(
            fontSize: size * 0.4,
            fontWeight: FontWeight.bold,
            color: highlight ? Colors.white : AppTheme.primaryGreen,
          ),
        ),
      ),
    );
  }
}
