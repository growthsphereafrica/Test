class ProfileModel {
  final String id;
  final String userId;
  final String userCode;
  final String? phone;
  final String? momo;
  final String? referralCode;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProfileModel({
    required this.id,
    required this.userId,
    required this.userCode,
    this.phone,
    this.momo,
    this.referralCode,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      userCode: json['user_code'] as String? ?? '1001',
      phone: json['phone'] as String?,
      momo: json['momo'] as String?,
      referralCode: json['referral_code'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

class SubscriptionModel {
  final String id;
  final String userId;
  final String plan; // 'free' or 'paid'
  final String billingCycle; // 'monthly' or 'yearly'
  final DateTime trialStartedAt;
  final DateTime? paidAt;
  final double priceMonthly;
  final double priceYearly;

  SubscriptionModel({
    required this.id,
    required this.userId,
    required this.plan,
    required this.billingCycle,
    required this.trialStartedAt,
    this.paidAt,
    this.priceMonthly = 200,
    this.priceYearly = 2000,
  });

  bool get isPaid => plan == 'paid';

  bool get isInTrial {
    final diffMs = DateTime.now().difference(trialStartedAt).inMilliseconds;
    final diffMonths = diffMs / (30.44 * 24 * 60 * 60 * 1000);
    return diffMonths < 3;
  }

  bool get trialExpired {
    final diffMs = DateTime.now().difference(trialStartedAt).inMilliseconds;
    final diffMonths = diffMs / (30.44 * 24 * 60 * 60 * 1000);
    return diffMonths >= 3;
  }

  int get trialDaysRemaining {
    final trialEnd = DateTime(trialStartedAt.year, trialStartedAt.month + 3, trialStartedAt.day);
    final remaining = trialEnd.difference(DateTime.now()).inDays;
    return remaining > 0 ? remaining : 0;
  }

  bool get shouldShowWarning {
    final diffMs = DateTime.now().difference(trialStartedAt).inMilliseconds;
    final diffMonths = diffMs / (30.44 * 24 * 60 * 60 * 1000);
    return diffMonths >= 2;
  }

  double get currentPrice => billingCycle == 'yearly' ? priceYearly : priceMonthly;

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      plan: json['plan'] as String? ?? 'free',
      billingCycle: json['billing_cycle'] as String? ?? 'monthly',
      trialStartedAt: DateTime.parse(json['trial_started_at'] as String),
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at'] as String) : null,
      priceMonthly: (json['price_monthly'] as num?)?.toDouble() ?? 200,
      priceYearly: (json['price_yearly'] as num?)?.toDouble() ?? 2000,
    );
  }
}

class PensionContributionModel {
  final String id;
  final String userId;
  final String monthYear;
  final double amount;
  final DateTime createdAt;

  PensionContributionModel({
    required this.id,
    required this.userId,
    required this.monthYear,
    required this.amount,
    required this.createdAt,
  });

  factory PensionContributionModel.fromJson(Map<String, dynamic> json) {
    return PensionContributionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      monthYear: json['month_year'] as String,
      amount: (json['amount'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class AppNotificationModel {
  final String id;
  final String title;
  final String body;
  final String type; // 'info', 'warning', 'payment', 'reminder'
  final bool read;
  final DateTime createdAt;

  AppNotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.read,
    required this.createdAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      type: json['type'] as String? ?? 'info',
      read: json['read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
