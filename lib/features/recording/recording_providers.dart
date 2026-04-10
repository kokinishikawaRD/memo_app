import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/audio_service.dart';

enum RecordingStatus { idle, listening, processing, done, error }

class RecordingState {
  final RecordingStatus status;
  final String transcript;      // リアルタイム文字起こし
  final String finalText;       // 確定テキスト
  final Duration elapsed;       // 録音経過時間
  final double soundLevel;      // 音声レベル 0.0〜1.0

  const RecordingState({
    this.status = RecordingStatus.idle,
    this.transcript = '',
    this.finalText = '',
    this.elapsed = Duration.zero,
    this.soundLevel = 0.0,
  });

  RecordingState copyWith({
    RecordingStatus? status,
    String? transcript,
    String? finalText,
    Duration? elapsed,
    double? soundLevel,
  }) => RecordingState(
    status: status ?? this.status,
    transcript: transcript ?? this.transcript,
    finalText: finalText ?? this.finalText,
    elapsed: elapsed ?? this.elapsed,
    soundLevel: soundLevel ?? this.soundLevel,
  );
}

class RecordingNotifier extends Notifier<RecordingState> {
  Timer? _timer;

  @override
  RecordingState build() {
    ref.onDispose(() => _timer?.cancel());
    return const RecordingState();
  }

  Future<void> start() async {
    final audioService = ref.read(audioServiceProvider);
    state = state.copyWith(
      status: RecordingStatus.listening,
      transcript: '',
      elapsed: Duration.zero,
    );

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(
        elapsed: state.elapsed + const Duration(seconds: 1),
      );
    });

    try {
      await audioService.startListening(
        onResult: (text, isFinal) {
          state = state.copyWith(
            transcript: text,
            finalText: isFinal ? text : state.finalText,
          );
        },
        onSoundLevel: (level) {
          state = state.copyWith(soundLevel: level);
        },
      );
    } catch (_) {
      _timer?.cancel();
      _timer = null;
      state = state.copyWith(status: RecordingStatus.error);
    }
  }

  /// 録音停止 → 確定テキストを返す
  Future<String> stop() async {
    _timer?.cancel();
    _timer = null;
    final audioService = ref.read(audioServiceProvider);
    state = state.copyWith(status: RecordingStatus.processing);
    final text = await audioService.stopListening();
    state = state.copyWith(
      status: RecordingStatus.done,
      finalText: text,
    );
    return text;
  }

  Future<void> cancel() async {
    _timer?.cancel();
    _timer = null;
    final audioService = ref.read(audioServiceProvider);
    await audioService.cancel();
    state = const RecordingState();
  }

  void reset() {
    _timer?.cancel();
    _timer = null;
    state = const RecordingState();
  }
}

final recordingProvider =
    NotifierProvider<RecordingNotifier, RecordingState>(RecordingNotifier.new);
