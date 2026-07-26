import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';

class ProfileModel {
  final String id;
  final String userId;
  final String? phone;
  final String? momo;
  final String? referralCode;
  final String? userCode;
  final String? avatarUrl;
  final String languagePref;
  final bool soundEnabled;
  final String speakerGender;
  final double speechRate;
  final double speechPitch;

  ProfileModel({
    required this.id,
    required this.userId,
    this.phone,
    this.momo,
    this.referralCode,
    this.userCode,
    this.avatarUrl,
    this.languagePref = 'both',
    this.soundEnabled = true,
    this.speakerGender = 'female',
    this.speechRate = 1.0,
    this.speechPitch = 1.0,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      phone: json['phone'],
      momo: json['momo'],
      referralCode: json['referral_code'],
      userCode: json['user_code'],
      avatarUrl: json['avatar_url'],
      languagePref: json['language_pref'] ?? 'both',
      soundEnabled: json['sound_enabled'] ?? true,
      speakerGender: json['speaker_gender'] ?? 'female',
      speechRate: (json['speech_rate'] ?? 1.0).toDouble(),
      speechPitch: (json['speech_pitch'] ?? 1.0).toDouble(),
    );
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, AsyncValue<ProfileModel?>>((ref) {
  return ProfileNotifier();
});

class ProfileNotifier extends StateNotifier<AsyncValue<ProfileModel?>> {
  ProfileNotifier() : super(const AsyncValue.loading()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final response = await ApiClient.instance.get(ApiEndpoints.profile);
      state = AsyncValue.data(ProfileModel.fromJson(response));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateProfile({
    String? phone,
    String? momo,
    String? name,
    String? referralCode,
  }) async {
    try {
      final response = await ApiClient.instance.put(
        ApiEndpoints.profile,
        body: {
          if (phone != null) 'phone': phone,
          if (momo != null) 'momo': momo,
          if (name != null) 'name': name,
          if (referralCode != null) 'referral_code': referralCode,
        },
      );
      state = AsyncValue.data(ProfileModel.fromJson(response));
    } catch (_) {}
  }

  Future<void> updateSound({
    bool? soundEnabled,
    String? speakerGender,
    double? speechRate,
    double? speechPitch,
  }) async {
    try {
      final response = await ApiClient.instance.put(
        ApiEndpoints.profileSound,
        body: {
          if (soundEnabled != null) 'sound_enabled': soundEnabled,
          if (speakerGender != null) 'speaker_gender': speakerGender,
          if (speechRate != null) 'speech_rate': speechRate,
          if (speechPitch != null) 'speech_pitch': speechPitch,
        },
      );
      state = AsyncValue.data(ProfileModel.fromJson(response));
    } catch (_) {}
  }
}
