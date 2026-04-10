import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/record_button.dart';
import '../../shared/widgets/tab_bar_widget.dart';
import '../../shared/widgets/text_input_button.dart';
import '../recording/recording_screen.dart';
import '../text_input/text_input_modal.dart';
import 'home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabsAsync = ref.watch(tabsProvider);
    final activeIndex = ref.watch(activeTabIndexProvider);
    final activeTab = ref.watch(activeTabProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── タブバー ──
            tabsAsync.when(
              data: (tabs) => AppTabBar(
                tabs: tabs,
                activeIndex: activeIndex,
                onTabSelected: (i) =>
                    ref.read(activeTabIndexProvider.notifier).setIndex(i),
                onSettingsTap: () => context.push('/settings'),
              ),
              loading: () => const SizedBox(height: 48),
              error: (_, _) => const SizedBox(height: 48),
            ),

            // ── 中央コンテンツ ──
            Expanded(
              child: Center(
                child: tabsAsync.maybeWhen(
                  data: (tabs) => tabs.isEmpty
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.settings_outlined,
                              size: 48,
                              color: AppColors.secondaryTextLight,
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            Text(
                              '保存先が設定されていません',
                              style: AppTextStyles.bodyRegular.copyWith(
                                color: AppColors.secondaryTextLight,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s8),
                            TextButton(
                              onPressed: () => context.push('/settings'),
                              child: const Text('設定を開く'),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'ボタンを押して録音を開始してください',
                              style: AppTextStyles.bodyRegular.copyWith(
                                color: AppColors.secondaryTextLight,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s32),
                            RecordButton(
                              onTap: () => _startRecording(context, ref),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            Text(
                              'タップして録音',
                              style: AppTextStyles.labelMedium.copyWith(
                                color: AppColors.secondaryTextLight,
                              ),
                            ),
                          ],
                        ),
                  orElse: () => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'ボタンを押して録音を開始してください',
                        style: AppTextStyles.bodyRegular.copyWith(
                          color: AppColors.secondaryTextLight,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s32),
                      RecordButton(
                        onTap: () => _startRecording(context, ref),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      Text(
                        'タップして録音',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.secondaryTextLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── 下部エリア（保存先 + テキストボタン）──
            if (activeTab != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s24,
                  0,
                  AppSpacing.s24,
                  AppSpacing.s24,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '保存先: ${activeTab.label}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.secondaryTextLight,
                      ),
                    ),
                    TextInputButton(
                      onTap: () => _showTextInput(context, ref),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _startRecording(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const RecordingScreen(),
    );
  }

  void _showTextInput(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const TextInputModal(),
    );
  }
}
