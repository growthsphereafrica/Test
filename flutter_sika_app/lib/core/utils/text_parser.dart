import 'package:intl/intl.dart';

class ParsedTransaction {
  final double amount;
  final String description;
  final String category;
  final String rawText;

  ParsedTransaction({
    required this.amount,
    required this.description,
    required this.category,
    required this.rawText,
  });
}

class TextParser {
  static const Map<String, int> enNum = {
    'zero': 0, 'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5,
    'six': 6, 'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10,
    'eleven': 11, 'twelve': 12, 'thirteen': 13, 'fourteen': 14,
    'fifteen': 15, 'sixteen': 16, 'seventeen': 17, 'eighteen': 18,
    'nineteen': 19, 'twenty': 20, 'thirty': 30, 'forty': 40,
    'fifty': 50, 'sixty': 60, 'seventy': 70, 'eighty': 80,
    'ninety': 90, 'hundred': 100, 'thousand': 1000,
  };

  static const Map<String, int> twiNum = {
    'hwee': 0, 'baako': 1, 'mmienu': 2, 'mmenum': 2, 'mmiensa': 3,
    'enan': 4, 'enum': 5, 'nsia': 6, 'nson': 7, 'nwotwe': 8,
    'nkron': 9, 'edu': 10, 'du': 10, 'aduonu': 20, 'aduasa': 30,
    'aduanan': 40, 'aduonum': 50, 'aduosia': 60, 'aduonson': 70,
    'aduonwotwe': 80, 'aduonkron': 90, 'oha': 100,
  };

  static String normalize(String text) {
    return text.toLowerCase().trim();
  }

  static double? extractFirstNumber(String text) {
    final RegExp regExp = RegExp(r'(\d{1,3}(?:,\d{3})+|\d+)(?:\.(\d+))?');
    final match = regExp.firstMatch(text);
    if (match == null) return null;
    final intPart = (match.group(1) ?? '').replaceAll(',', '');
    final decPart = match.group(2);
    final val = double.tryParse(decPart != null ? '$intPart.$decPart' : intPart);
    return val;
  }

  static double? extractEnglishNumberWords(String text) {
    final tokens = normalize(text).split(RegExp(r'\s+'));
    double total = 0;
    double current = 0;
    bool found = false;

    for (final t in tokens) {
      if (enNum.containsKey(t)) {
        found = true;
        final val = enNum[t]!.toDouble();
        if (val == 1000) {
          current = current == 0 ? 1000 : current * 1000;
          total += current;
          current = 0;
        } else if (val == 100) {
          current = current == 0 ? 100 : current * 100;
        } else {
          current += val;
        }
      }
    }
    total += current;
    return found ? total : null;
  }

  static double? extractTwiNumber(String text) {
    final tokens = normalize(text).split(RegExp(r'\s+'));
    final List<int> vals = [];
    for (final t in tokens) {
      if (twiNum.containsKey(t)) {
        vals.add(twiNum[t]!);
      }
    }
    if (vals.isEmpty) return null;
    if (vals.length >= 2) {
      final tens = vals.firstWhere((v) => v >= 20 && v % 10 == 0 && v <= 90, orElse: () => 0);
      final unit = vals.firstWhere((v) => v >= 1 && v <= 9, orElse: () => 0);
      if (tens > 0 && unit > 0) return (tens + unit).toDouble();
    }
    return vals.first.toDouble();
  }

  static String detectCategory(String text) {
    final t = normalize(text);
    if (t.contains('aduane') || t.contains('rice') || t.contains('fufu') || t.contains('banku') || t.contains('food') || t.contains('meat') || t.contains('water')) {
      return 'Food & Drinks';
    }
    if (t.contains('trotro') || t.contains('taxi') || t.contains('transport') || t.contains('fuel') || t.contains('petrol')) {
      return 'Transport';
    }
    if (t.contains('rent') || t.contains('fie') || t.contains('shop') || t.contains('stall')) {
      return 'Rent & Upkeep';
    }
    if (t.contains('light') || t.contains('ecg') || t.contains('electric') || t.contains('water bill') || t.contains('airtime') || t.contains('data')) {
      return 'Utilities';
    }
    if (t.contains('stock') || t.contains('inventory') || t.contains('goods') || t.contains('wholesale')) {
      return 'Inventory';
    }
    return 'Sales';
  }

  static ParsedTransaction parse({required String text, required String type}) {
    final rawText = text.trim();
    final extractedNum = extractFirstNumber(rawText) ?? extractEnglishNumberWords(rawText) ?? extractTwiNumber(rawText) ?? 0.0;
    final category = detectCategory(rawText);

    // Clean description
    String cleanDesc = rawText
        .replaceAll(RegExp(r'\b(sale|sales|sold|cost|costs|paid|bought|buy|expense)\b', caseSensitive: false), '')
        .replaceAll(RegExp(r'(\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?'), '')
        .replaceAll(RegExp(r'\b(cedis?|ghana|ghc|ghs)\b', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (cleanDesc.isEmpty) {
      cleanDesc = type == 'income' ? 'Ton / Sale' : 'Ka / Cost';
    }

    return ParsedTransaction(
      amount: extractedNum.clamp(0.0, 1000000.0),
      description: cleanDesc,
      category: category,
      rawText: rawText,
    );
  }
}

class Formatters {
  static final NumberFormat currencyFormat = NumberFormat.currency(
    symbol: 'GH₵ ',
    decimalDigits: 2,
  );

  static double? parseNumber(String text) {
    return TextParser.extractFirstNumber(text) ??
        TextParser.extractEnglishNumberWords(text) ??
        TextParser.extractTwiNumber(text);
  }

  static String formatMoney(double amount) {
    return currencyFormat.format(amount);
  }

  static String formatDate(DateTime dt) {
    return DateFormat('MMM dd, yyyy').format(dt);
  }

  static String formatTime(DateTime dt) {
    return DateFormat('hh:mm a').format(dt);
  }
}
