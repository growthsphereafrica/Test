import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';

class PensionSummary {
  final double totalContributed;
  final int monthsCount;
  final double monthlyAmount;
  final double yearTotal;
  final String? currentMonth;

  int get monthCount => monthsCount;

  PensionSummary({
    required this.totalContributed,
    required this.monthsCount,
    required this.monthlyAmount,
    required this.yearTotal,
    this.currentMonth,
  });

  factory PensionSummary.fromJson(Map<String, dynamic> json) {
    return PensionSummary(
      totalContributed: (json['total_contributed'] ?? 0).toDouble(),
      monthsCount: json['months_count'] ?? 0,
      monthlyAmount: (json['monthly_amount'] ?? 0).toDouble(),
      yearTotal: (json['year_total'] ?? 0).toDouble(),
      currentMonth: json['current_month'],
    );
  }
}

final pensionProvider = StateNotifierProvider<PensionNotifier, AsyncValue<PensionSummary?>>((ref) {
  return PensionNotifier();
});

class PensionNotifier extends StateNotifier<AsyncValue<PensionSummary?>> {
  PensionNotifier() : super(const AsyncValue.loading()) {
    loadPension();
  }

  Future<void> loadPension() async {
    try {
      final response = await ApiClient.instance.get(ApiEndpoints.pension);
      state = AsyncValue.data(PensionSummary.fromJson(response));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> ensureCurrentMonth() async {
    try {
      await ApiClient.instance.post(ApiEndpoints.pensionEnsureMonth);
      await loadPension();
    } catch (_) {}
  }
}
