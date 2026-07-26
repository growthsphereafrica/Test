import 'package:audioplayers/audioplayers.dart';
import '../../config/constants.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';

class SoundService {
  static final SoundService instance = SoundService._internal();
  SoundService._internal();

  final AudioPlayer _player = AudioPlayer();
  bool isEnabled = true;
  bool _quotaExhausted = false;
  final Map<String, String> _cache = {};

  Future<void> playRouteAudio(String routePath) async {
    if (!isEnabled) return;
    final audioAsset = AppConstants.routeAudio[routePath];
    if (audioAsset != null) {
      try {
        await _player.stop();
        await _player.play(AssetSource(audioAsset.replaceFirst('assets/', '')));
      } catch (e) {
        // Fallback: try TTS if audio file fails
        await speak(_getRoutePromptText(routePath));
      }
    }
  }

  Future<void> speak(String text, {String? speakerId}) async {
    if (!isEnabled || _quotaExhausted || text.isEmpty) return;

    if (_cache.containsKey(text)) {
      await _playCachedAudio(text);
      return;
    }

    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.nlpTts,
        body: {
          'text': text,
          'language': 'tw',
          if (speakerId != null) 'speaker_id': speakerId,
        },
      );

      if (response.containsKey('fallback')) {
        _quotaExhausted = true;
        return;
      }

      // If we get audio data, cache and play it
      // The actual audio bytes come from the streamed response
      // For now, we use the URL approach
      final ttsUrl = '${ApiClient.instance.baseUrl}${ApiEndpoints.nlpTts}';
      await _playUrl(ttsUrl, cacheKey: text);
    } catch (e) {
      // TTS failed silently
    }
  }

  Future<void> _playUrl(String url, {String? cacheKey}) async {
    try {
      await _player.stop();
      await _player.play(UrlSource(url));
      if (cacheKey != null) {
        _cache[cacheKey] = url;
      }
    } catch (e) {
      // Audio playback failed
    }
  }

  Future<void> _playCachedAudio(String text) async {
    final cachedUrl = _cache[text];
    if (cachedUrl != null) {
      await _playUrl(cachedUrl);
    }
  }

  Future<void> playCustomAudio(String assetPath) async {
    if (!isEnabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource(assetPath.replaceFirst('assets/', '')));
    } catch (e) {
      // Audio playback fallback
    }
  }

  Future<void> stop() async {
    await _player.stop();
  }

  String _getRoutePromptText(String routePath) {
    const prompts = {
      '/': 'Akwaaba. Mia deɛ wopɛ.',
      '/dashboard': 'Adwuma ho nsɛm. Dashboard.',
      '/inventory': 'Stock ne inventory.',
      '/record/cost': 'Twerɛ wo ka a wobo.',
      '/record/sale': 'Twerɛ neɛma a wotɔn.',
      '/receipt': 'Wo risit.',
      '/referral': 'Nkamfo ne share.',
      '/help': 'Mboa.',
      '/settings': 'Nhyehyɛe.',
      '/history': 'Nsɛm a atwam.',
      '/login': 'Bra mu. Fa wo nɔma.',
      '/type': 'Kyerɛw wo asɛm.',
    };
    return prompts[routePath] ?? '';
  }

  void dispose() {
    _player.dispose();
  }
}
