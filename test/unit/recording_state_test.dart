import 'package:flutter_test/flutter_test.dart';
import 'package:memo_app/features/recording/recording_providers.dart';

void main() {
  group('RecordingState', () {
    test('has correct defaults', () {
      const state = RecordingState();
      expect(state.status, RecordingStatus.idle);
      expect(state.transcript, '');
      expect(state.finalText, '');
      expect(state.elapsed, Duration.zero);
      expect(state.soundLevel, 0.0);
    });

    test('copyWith updates individual fields', () {
      const state = RecordingState();
      final updated = state.copyWith(
        status: RecordingStatus.listening,
        transcript: '今日は天気が良い',
        soundLevel: 0.75,
      );
      expect(updated.status, RecordingStatus.listening);
      expect(updated.transcript, '今日は天気が良い');
      expect(updated.soundLevel, 0.75);
      // 変更していないフィールドは元のまま
      expect(updated.finalText, '');
      expect(updated.elapsed, Duration.zero);
    });

    test('copyWith does not mutate original', () {
      const original = RecordingState();
      original.copyWith(status: RecordingStatus.processing);
      expect(original.status, RecordingStatus.idle);
    });

    test('elapsed accumulates correctly via copyWith', () {
      const state = RecordingState();
      final after1s = state.copyWith(elapsed: const Duration(seconds: 1));
      final after2s = after1s.copyWith(
        elapsed: after1s.elapsed + const Duration(seconds: 1),
      );
      expect(after2s.elapsed.inSeconds, 2);
    });

    test('soundLevel clamps are respected in state', () {
      const state = RecordingState();
      // soundLevel は AudioService 側で clamp 済みで渡ってくる想定だが、
      // state 自体は値をそのまま保持する
      final updated = state.copyWith(soundLevel: 1.0);
      expect(updated.soundLevel, 1.0);
    });

    test('all statuses are distinct', () {
      final statuses = RecordingStatus.values;
      expect(statuses.toSet().length, statuses.length);
    });
  });
}
