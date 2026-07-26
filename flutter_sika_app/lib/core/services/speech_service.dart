import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:speech_to_text/speech_recognition_result.dart';

enum SpeechState { idle, listening, processing, error }

class SpeechService {
  static final SpeechService instance = SpeechService._internal();
  SpeechService._internal();

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isInitialized = false;
  SpeechState _state = SpeechState.idle;
  double _confidence = 0.0;
  String _lastError = '';
  Function(String text)? _onResultCallback;

  SpeechState get state => _state;
  double get confidence => _confidence;
  bool get isListening => _state == SpeechState.listening;
  String get lastError => _lastError;

  Future<bool> initialize() async {
    if (!_isInitialized) {
      _isInitialized = await _speech.initialize(
        onStatus: _onStatus,
        onError: (error) {
          _state = SpeechState.error;
          _lastError = error.toString();
        },
      );
    }
    return _isInitialized;
  }

  void _onStatus(String status) {
    switch (status) {
      case 'listening':
        _state = SpeechState.listening;
      case 'notListening':
      case 'done':
        _state = SpeechState.idle;
      case 'error':
        _state = SpeechState.error;
    }
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (result.confidence >= 0.5 && result.recognizedWords.isNotEmpty) {
      _confidence = result.confidence;
      _onResultCallback?.call(result.recognizedWords);
    }
  }

  Future<void> startListening({
    required Function(String text) onResult,
    String localeId = 'en_GH',
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    final available = await initialize();
    if (!available) {
      _state = SpeechState.error;
      _lastError = 'Speech recognition not available';
      return;
    }

    _state = SpeechState.processing;
    _onResultCallback = onResult;
    _lastError = '';

    try {
      await _speech.listen(
        onResult: _onSpeechResult,
        listenOptions: stt.SpeechListenOptions(
          localeId: localeId,
          listenFor: listenFor,
          pauseFor: pauseFor,
          partialResults: true,
          cancelOnError: false,
        ),
      );
    } catch (e) {
      _state = SpeechState.error;
      _lastError = e.toString();
    }
  }

  Future<void> stopListening() async {
    await _speech.stop();
    _state = SpeechState.idle;
    _onResultCallback = null;
  }

  void resetError() {
    _lastError = '';
    _state = SpeechState.idle;
  }
}
