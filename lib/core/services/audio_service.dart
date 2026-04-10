import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final audioServiceProvider = Provider<AudioService>((ref) {
  return AudioService();
});

/// 音声認識を担当（speech_to_text ラッパー）
class AudioService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;

  /// 初期化（マイク権限を要求）
  Future<bool> initialize() async {
    _isInitialized = await _speechToText.initialize(
      onError: (error) {
        // エラーは呼び出し元で処理
      },
      onStatus: (status) {
        // ステータス変化は呼び出し元で処理
      },
    );
    return _isInitialized;
  }

  double _soundLevel = 0.0;
  double get soundLevel => _soundLevel;

  /// 録音開始
  /// [onResult] リアルタイムで文字起こし結果を受け取るコールバック
  /// [onSoundLevel] 音声レベル (0.0〜1.0) を受け取るコールバック
  Future<void> startListening({
    required void Function(String text, bool isFinal) onResult,
    void Function(double level)? onSoundLevel,
    String localeId = 'ja_JP',
  }) async {
    if (!_isInitialized) {
      final ok = await initialize();
      if (!ok) return;
    }

    await _speechToText.listen(
      onResult: (result) {
        onResult(result.recognizedWords, result.finalResult);
      },
      onSoundLevelChange: (level) {
        // speech_to_text は dBFS (-160〜0)。0〜1 に正規化
        _soundLevel = ((level + 160) / 160).clamp(0.0, 1.0);
        onSoundLevel?.call(_soundLevel);
      },
      localeId: localeId,
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: false,
        listenMode: ListenMode.dictation,
      ),
    );
  }

  /// 録音停止（テキストを確定して返す）
  Future<String> stopListening() async {
    await _speechToText.stop();
    return _speechToText.lastRecognizedWords;
  }

  /// 録音キャンセル
  Future<void> cancel() async {
    await _speechToText.cancel();
  }

  bool get isListening => _speechToText.isListening;
  bool get isAvailable => _speechToText.isAvailable;
}
