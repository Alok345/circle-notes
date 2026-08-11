import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/foundation.dart';

enum TtsState { playing, stopped, paused, continued }

class TtsService extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();

  TtsState _state = TtsState.stopped;
  String? _currentText;
  double _speechRate = 0.5;  // 0.0 to 1.0
  double _pitch = 1.0;
  double _volume = 1.0;

  TtsState get state => _state;
  bool get isPlaying => _state == TtsState.playing;
  bool get isPaused => _state == TtsState.paused;
  String? get currentText => _currentText;
  double get speechRate => _speechRate;
  double get pitch => _pitch;

  TtsService() {
    _init();
  }

  Future<void> _init() async {
    // Set Hindi language
    await _tts.setLanguage('hi-IN');
    await _tts.setSpeechRate(_speechRate);
    await _tts.setVolume(_volume);
    await _tts.setPitch(_pitch);

    // Android engine settings
    await _tts.setSharedInstance(true);

    // Callbacks
    _tts.setStartHandler(() {
      _state = TtsState.playing;
      notifyListeners();
    });

    _tts.setCompletionHandler(() {
      _state = TtsState.stopped;
      _currentText = null;
      notifyListeners();
    });

    _tts.setCancelHandler(() {
      _state = TtsState.stopped;
      _currentText = null;
      notifyListeners();
    });

    _tts.setPauseHandler(() {
      _state = TtsState.paused;
      notifyListeners();
    });

    _tts.setContinueHandler(() {
      _state = TtsState.playing;
      notifyListeners();
    });

    _tts.setErrorHandler((msg) {
      _state = TtsState.stopped;
      _currentText = null;
      notifyListeners();
      debugPrint('TTS Error: $msg');
    });
  }

  /// Speak the given text in Hindi
  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;

    // If already playing same text → pause/resume toggle
    if (_state == TtsState.playing && _currentText == text) {
      await pause();
      return;
    }

    // If paused on same text → resume
    if (_state == TtsState.paused && _currentText == text) {
      await resume();
      return;
    }

    // Stop any current speech first
    await stop();

    _currentText = text;
    await _tts.setLanguage('hi-IN');
    await _tts.speak(text);
  }

  Future<void> pause() async {
    await _tts.pause();
  }

  Future<void> resume() async {
    await _tts.speak(_currentText ?? '');
  }

  Future<void> stop() async {
    await _tts.stop();
    _state = TtsState.stopped;
    _currentText = null;
    notifyListeners();
  }

  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate.clamp(0.1, 1.0);
    await _tts.setSpeechRate(_speechRate);
    notifyListeners();
  }

  Future<void> setPitch(double pitch) async {
    _pitch = pitch.clamp(0.5, 2.0);
    await _tts.setPitch(_pitch);
    notifyListeners();
  }

  Future<List<dynamic>> getAvailableLanguages() async {
    return await _tts.getLanguages;
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}
