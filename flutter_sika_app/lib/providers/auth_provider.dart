import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../core/auth/auth_storage.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<Map<String, dynamic>?>>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>?>> {
  AuthNotifier() : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() async {
    try {
      final hasToken = await AuthStorage.hasToken();
      if (hasToken) {
        final data = await ApiClient.instance.get(ApiEndpoints.me);
        state = AsyncValue.data(data);
      } else {
        state = const AsyncValue.data(null);
      }
    } catch (e) {
      state = const AsyncValue.data(null);
    }
  }

  Map<String, dynamic>? get user => state.valueOrNull;
  String? get userId => user?['id'];
  bool get isAuthenticated => user != null;

  Future<String?> signUpPhone(String digits, {String? referralCode}) async {
    state = const AsyncValue.loading();
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.signup,
        body: {
          'phone': digits,
          if (referralCode != null) 'referral_code': referralCode,
        },
      );

      await AuthStorage.saveAuth(
        token: response['access_token'],
        refreshToken: response['refresh_token'],
        userId: response['user']['id'],
      );

      state = AsyncValue.data(response['user']);
      return null;
    } catch (e) {
      state = const AsyncValue.data(null);
      return e.toString();
    }
  }

  Future<String?> signInPhone(String digits, {String? referralCode}) async {
    state = const AsyncValue.loading();
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.signin,
        body: {'phone': digits, 'password': digits},
      );

      await AuthStorage.saveAuth(
        token: response['access_token'],
        refreshToken: response['refresh_token'],
        userId: response['user']['id'],
      );

      state = AsyncValue.data(response['user']);
      return null;
    } catch (e) {
      state = const AsyncValue.data(null);
      return e.toString();
    }
  }

  Future<void> refresh() async {
    try {
      final response = await ApiClient.instance.post(ApiEndpoints.refresh);
      await AuthStorage.saveToken(response['access_token']);
      await AuthStorage.saveRefreshToken(response['refresh_token']);
    } catch (e) {
      await signOut();
    }
  }

  Future<void> signOut() async {
    try {
      await ApiClient.instance.post(ApiEndpoints.logout);
    } catch (_) {}
    await AuthStorage.clear();
    state = const AsyncValue.data(null);
  }

  Future<void> loadMe() async {
    try {
      final data = await ApiClient.instance.get(ApiEndpoints.me);
      state = AsyncValue.data(data);
    } catch (e) {
      state = const AsyncValue.data(null);
    }
  }
}
