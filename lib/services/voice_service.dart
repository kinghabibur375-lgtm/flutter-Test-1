import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceService extends ChangeNotifier {
  late stt.SpeechToText _speech;
  late FlutterTts _tts;

  bool _isListening = false;
  bool _isAvailable = false;
  bool _isSpeaking = false;
  String _lastWords = '';
  String _currentLocale = 'en_US';
  double _confidence = 0.0;

  VoiceService() {
    _speech = stt.SpeechToText();
    _tts = FlutterTts();
    _initializeTts();
  }

  bool get isListening => _isListening;
  bool get isAvailable => _isAvailable;
  bool get isSpeaking => _isSpeaking;
  String get lastWords => _lastWords;
  double get confidence => _confidence;

  Future<void> _initializeTts() async {
    try {
      await _tts.setLanguage("en-US");
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(0.8);
      await _tts.setPitch(1.0);

      _tts.setStartHandler(() {
        _isSpeaking = true;
        notifyListeners();
      });

      _tts.setCompletionHandler(() {
        _isSpeaking = false;
        notifyListeners();
      });

      _tts.setErrorHandler((msg) {
        print('TTS Error: \$msg');
        _isSpeaking = false;
        notifyListeners();
      });
    } catch (e) {
      print('Error initializing TTS: \$e');
    }
  }

  Future<bool> initialize() async {
    try {
      PermissionStatus permissionStatus = await Permission.microphone.request();

      if (permissionStatus != PermissionStatus.granted) {
        print('Microphone permission denied');
        return false;
      }

      _isAvailable = await _speech.initialize(
        onStatus: (status) {
          print('Speech recognition status: \$status');
          if (status == 'done' || status == 'notListening') {
            _isListening = false;
            notifyListeners();
          }
        },
        onError: (error) {
          print('Speech recognition error: \$error');
          _isListening = false;
          notifyListeners();
        },
        debugLogging: kDebugMode,
      );

      notifyListeners();
      return _isAvailable;
    } catch (e) {
      print('Error initializing speech recognition: \$e');
      return false;
    }
  }

  Future<void> startListening({
    Function(String)? onResult,
    Function(String)? onPartialResult,
    Duration? listenFor,
    Duration? pauseFor,
  }) async {
    if (!_isAvailable || _isListening) return;

    try {
      _lastWords = '';
      _confidence = 0.0;
      _isListening = true;
      notifyListeners();

      await _speech.listen(
        onResult: (result) {
          _lastWords = result.recognizedWords;
          _confidence = result.confidence;

          if (onPartialResult != null && !result.finalResult) {
            onPartialResult(_lastWords);
          }

          if (result.finalResult) {
            _isListening = false;
            if (onResult != null) {
              onResult(_lastWords);
            }
          }

          notifyListeners();
        },
        listenFor: listenFor ?? Duration(seconds: 30),
        pauseFor: pauseFor ?? Duration(seconds: 3),
        partialResults: true,
        cancelOnError: true,
        listenMode: stt.ListenMode.confirmation,
        localeId: _currentLocale,
      );
    } catch (e) {
      print('Error starting speech recognition: \$e');
      _isListening = false;
      notifyListeners();
    }
  }

  Future<void> stopListening() async {
    if (_isListening) {
      await _speech.stop();
      _isListening = false;
      notifyListeners();
    }
  }

  Future<void> speak(String text) async {
    try {
      if (_isSpeaking) {
        await _tts.stop();
      }

      String cleanText = _cleanTextForSpeech(text);
      await _tts.speak(cleanText);
    } catch (e) {
      print('Error speaking: \$e');
      _isSpeaking = false;
      notifyListeners();
    }
  }

  String _cleanTextForSpeech(String text) {
    String cleaned = text
        .replaceAll(RegExp(r'\*\*(.*?)\*\*'), r'\$1')
        .replaceAll(RegExp(r'\*(.*?)\*'), r'\$1')
        .replaceAll(RegExp(r'`(.*?)`'), r'\$1')
        .replaceAll(RegExp(r'#{1,6}\s+'), '')
        .replaceAll('Crown', 'crown')
        .replaceAll(RegExp(r'\n+'), ' ')
        .trim();

    if (cleaned.length > 500) {
      cleaned = cleaned.substring(0, 497) + '...';
    }

    return cleaned;
  }
}
