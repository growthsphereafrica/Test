import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../config/constants.dart';

class SubscriptionModel {
  final String id;
  final String userId;
  final String plan;
  final String billingCycle;
  final DateTime? trialStartedAt;
  final DateTime? paidAt;
  final double priceMonthly;
  final double priceYearly;
  final double currentPrice;
  final int daysRemainingInTrial;
  final bool isPaid;
  final bool isTrialExpired;

  SubscriptionModel({
    required this.id,
    required this.userId,
    required this.plan,
    required this.billingCycle,
    this.trialStartedAt,
    this.paidAt,
    required this.priceMonthly,
    required this.priceYearly,
    required this.currentPrice,
    required this.daysRemainingInTrial,
    required this.isPaid,
    required this.isTrialExpired,
  });

  bool get isInTrial => !isPaid && trialStartedAt != null && !isTrialExpired;
  int get trialDaysRemaining => daysRemainingInTrial;
  bool get trialExpired => isTrialExpired;

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      plan: json['plan'] ?? 'free',
      billingCycle: json['billing_cycle'] ?? 'monthly',
      trialStartedAt: json['trial_started_at'] != null ? DateTime.parse(json['trial_started_at']) : null,
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at']) : null,
      priceMonthly: (json['price_monthly'] ?? 0).toDouble(),
      priceYearly: (json['price_yearly'] ?? 0).toDouble(),
      currentPrice: (json['current_price'] ?? 0).toDouble(),
      daysRemainingInTrial: json['days_remaining_in_trial'] ?? 0,
      isPaid: json['is_paid'] ?? false,
      isTrialExpired: json['is_trial_expired'] ?? false,
    );
  }
}

final subscriptionProvider = StateNotifierProvider<SubscriptionNotifier, AsyncValue<SubscriptionModel?>>((ref) {
  return SubscriptionNotifier();
});

class SubscriptionNotifier extends StateNotifier<AsyncValue<SubscriptionModel?>> {
  Timer? _pollTimer;

  SubscriptionNotifier() : super(const AsyncValue.loading()) {
    loadSubscription();
    _startPolling();
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(AppConstants.pollingIntervalSlow, (_) => loadSubscription());
  }

  Future<void> loadSubscription() async {
    try {
      final response = await ApiClient.instance.get(ApiEndpoints.subscription);
      state = AsyncValue.data(SubscriptionModel.fromJson(response));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updatePlan(String plan) async {
    try {
      await ApiClient.instance.put(
        ApiEndpoints.subscriptionPlan,
        body: {'plan': plan},
      );
      await loadSubscription();
    } catch (_) {}
  }

  Future<void> updateBillingCycle(String cycle) async {
    try {
      await ApiClient.instance.put(
        ApiEndpoints.subscriptionBilling,
        body: {'billing_cycle': cycle},
      );
      await loadSubscription();
    } catch (_) {}
  }

  Future<void> upgrade() async {
    await updatePlan('pro');
  }

  Future<void> downgrade() async {
    await updatePlan('free');
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
