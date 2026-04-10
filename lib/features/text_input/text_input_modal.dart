import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/memo.dart';
import '../../core/theme/app_theme.dart';
import '../home/home_providers.dart';

class TextInputModal extends ConsumerStatefulWidget {
  const TextInputModal({super.key});

  @override
  ConsumerState<TextInputModal> createState() => _TextInputModalState();
}

class _TextInputModalState extends ConsumerState<TextInputModal> {
  final _textController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final activeTab = ref.read(activeTabProvider);
    if (activeTab == null) return;

    final autoSave = ref.read(autoSaveProvider).asData?.value ?? false;

    if (!autoSave) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('メモを保存しますか？'),
          content: Text(text, maxLines: 3, overflow: TextOverflow.ellipsis),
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
      if (confirm != true) return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(memoSaveProvider.notifier).save(
            content: text,
            type: MemoType.text,
            targetTab: activeTab,
          );
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${activeTab.label} に保存しました')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存に失敗しました: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = ref.watch(tabsProvider).asData?.value ?? [];
    final activeIndex = ref.watch(activeTabIndexProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      padding: EdgeInsets.fromLTRB(0, 0, 0, bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ドラッグハンドル
          const SizedBox(height: AppSpacing.s12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),

          // ヘッダー
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('テキストメモ', style: AppTextStyles.titleSmall),
                ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(68, 36),
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s16),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child:
                              CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('保存'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s12),

          // タブ選択チップ
          if (tabs.isNotEmpty)
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16),
                itemCount: tabs.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.s8),
                itemBuilder: (_, i) {
                  final isActive = i == activeIndex;
                  return GestureDetector(
                    onTap: () => ref
                        .read(activeTabIndexProvider.notifier)
                        .setIndex(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s16, vertical: AppSpacing.s8),
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.onSurfaceLight
                            : AppColors.surface2Light,
                        borderRadius:
                            BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        tabs[i].label,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: isActive
                              ? Colors.white
                              : AppColors.secondaryTextLight,
                          fontWeight: isActive
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: AppSpacing.s12),

          // テキストエリア
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s20),
            child: TextField(
              controller: _textController,
              maxLines: 8,
              maxLength: 2000,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'ここに入力...',
                counterStyle: AppTextStyles.caption,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
        ],
      ),
    );
  }
}
