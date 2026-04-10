import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/memo.dart';
import '../../core/theme/app_theme.dart';
import '../home/home_providers.dart';
import 'recording_providers.dart';

class RecordingScreen extends ConsumerStatefulWidget {
  const RecordingScreen({super.key});

  @override
  ConsumerState<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends ConsumerState<RecordingScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(recordingProvider.notifier).start();
  }

  Future<void> _stopRecording() async {
    final text = await ref.read(recordingProvider.notifier).stop();

    final autoSave = ref.read(autoSaveProvider).asData?.value ?? false;
    final activeTab = ref.read(activeTabProvider);

    if (activeTab == null) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('保存先タブが設定されていません。設定画面で追加してください。')),
        );
      }
      return;
    }

    Future<bool> doSave() async {
      try {
        await ref.read(memoSaveProvider.notifier).save(
              content: text,
              type: MemoType.voice,
              targetTab: activeTab,
            );
        return true;
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('保存に失敗しました: $e'),
              backgroundColor: AppColors.primaryLight,
            ),
          );
        }
        return false;
      }
    }

    if (autoSave) {
      final ok = await doSave();
      if (mounted) {
        Navigator.of(context).pop();
        if (ok) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${activeTab.label} に保存しました')),
          );
        }
      }
    } else {
      if (mounted) {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('メモを保存しますか？'),
            content: Text(text, maxLines: 5, overflow: TextOverflow.ellipsis),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('キャンセル'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('保存'),
              ),
            ],
          ),
        );
        bool saved = false;
        if (confirm == true) saved = await doSave();
        if (mounted) {
          Navigator.of(context).pop();
          if (saved) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${activeTab.label} に保存しました')),
            );
          }
        }
      }
    }

    ref.read(recordingProvider.notifier).reset();
  }

  Future<void> _cancel() async {
    await ref.read(recordingProvider.notifier).cancel();
    if (mounted) Navigator.of(context).pop();
  }

  String _formatElapsed(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final recording = ref.watch(recordingProvider);

    if (recording.status == RecordingStatus.error) {
      return Container(
        color: const Color(0xFF0F0F0F),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'マイクを使用できませんでした',
                  style: AppTextStyles.bodyLarge.copyWith(color: Colors.white),
                ),
                const SizedBox(height: AppSpacing.s16),
                TextButton(
                  onPressed: _cancel,
                  child: Text(
                    '閉じる',
                    style: TextStyle(color: AppColors.primaryLight),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      color: const Color(0xFF0F0F0F),
      child: SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Column(
            children: [
              // ── ヘッダー ──
              Padding(
                padding: const EdgeInsets.all(AppSpacing.s16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _cancel,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1C1C1E),
                          borderRadius:
                              BorderRadius.circular(AppRadius.full),
                        ),
                        child: const Center(
                          child: Text(
                            '×',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── タイマー ──
              Text(
                _formatElapsed(recording.elapsed),
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.primaryLight,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: AppSpacing.s24),

              // ── 波形 ──
              SizedBox(
                height: 80,
                child: _WaveformWidget(
                  isListening:
                      recording.status == RecordingStatus.listening,
                  soundLevel: recording.soundLevel,
                ),
              ),
              const SizedBox(height: AppSpacing.s32),

              // ── リアルタイム文字起こし ──
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.s20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C1C1E),
                      borderRadius:
                          BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '文字起こし中...',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.secondaryTextDark,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s12),
                        Text(
                          recording.transcript.isEmpty
                              ? '（話してください）'
                              : recording.transcript,
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: Colors.white.withValues(alpha:0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s32),

              // ── 停止ボタン ──
              GestureDetector(
                onTap: recording.status == RecordingStatus.processing
                    ? null
                    : _stopRecording,
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryLight.withValues(alpha:0.4),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Center(
                    child: recording.status == RecordingStatus.processing
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.xs + 2),
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(
                'タップして停止',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.secondaryTextDark,
                ),
              ),
              const SizedBox(height: AppSpacing.s32),

              // ── 保存先 ──
              Consumer(builder: (_, ref, _) {
                final tab = ref.watch(activeTabProvider);
                return Text(
                  tab != null ? '保存先: ${tab.label}' : '保存先未設定',
                  style: AppTextStyles.caption.copyWith(
                    color: const Color(0xFF6B7280),
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.s24),
            ],
          ),
        ),
      ),
    );
  }
}

/// 波形アニメーション（シンプル実装）
class _WaveformWidget extends StatefulWidget {
  final bool isListening;
  final double soundLevel;
  const _WaveformWidget({required this.isListening, required this.soundLevel});

  @override
  State<_WaveformWidget> createState() => _WaveformWidgetState();
}

class _WaveformWidgetState extends State<_WaveformWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barCount = 25;
    final heights = [20.0, 35, 55, 40, 65, 50, 70, 45, 60, 30, 50, 40,
        68, 35, 55, 42, 70, 48, 62, 30, 55, 45, 68, 38, 52];

    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(barCount, (i) {
            final baseH = heights[i % heights.length];
            final h = widget.isListening
                ? baseH * (0.3 + 0.7 * ((0.5 + 0.5 * _controller.value) * (0.3 + 0.7 * widget.soundLevel)))
                : baseH * 0.2;
            return Container(
              width: 4,
              height: h,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha:
                  widget.isListening ? 0.85 : 0.3,
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        );
      },
    );
  }
}
