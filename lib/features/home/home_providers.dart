import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/tab_config.dart';
import '../../core/models/memo.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/notion_service.dart';

/// タブ一覧
final tabsProvider = FutureProvider<List<TabConfig>>((ref) async {
  final storage = ref.read(storageServiceProvider);
  return storage.getTabs();
});

/// 現在選択中のタブインデックス
class ActiveTabIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) => state = index;
}

final activeTabIndexProvider =
    NotifierProvider<ActiveTabIndexNotifier, int>(ActiveTabIndexNotifier.new);

/// 現在選択中のタブ
final activeTabProvider = Provider<TabConfig?>((ref) {
  final tabs = ref.watch(tabsProvider).asData?.value ?? [];
  final index = ref.watch(activeTabIndexProvider);
  if (tabs.isEmpty || index >= tabs.length) return null;
  return tabs[index];
});

/// 自動保存モード
final autoSaveProvider = FutureProvider<bool>((ref) async {
  final storage = ref.read(storageServiceProvider);
  return storage.getAutoSave();
});

/// メモ保存（録音 or テキスト）
final memoSaveProvider =
    AsyncNotifierProvider<MemoSaveNotifier, void>(MemoSaveNotifier.new);

class MemoSaveNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> save({
    required String content,
    required MemoType type,
    required TabConfig targetTab,
  }) async {
    state = const AsyncLoading();

    final storage = ref.read(storageServiceProvider);
    final apiToken = await storage.getApiToken();
    if (apiToken == null) {
      state = AsyncError('API トークンが設定されていません', StackTrace.current);
      return;
    }

    final memo = Memo(
      content: content,
      type: type,
      targetDatabaseId: targetTab.notionDatabaseId,
      createdAt: DateTime.now(),
    );

    final notionService = NotionService(apiToken: apiToken);
    try {
      await notionService.saveMemo(memo);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}
