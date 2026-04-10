import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/tab_config.dart';
import '../../core/services/storage_service.dart';

final settingsProvider =
    AsyncNotifierProvider<SettingsNotifier, void>(SettingsNotifier.new);

class SettingsNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> addTab({
    required String label,
    required String databaseId,
  }) async {
    final storage = ref.read(storageServiceProvider);
    final current = await storage.getTabs();
    final newTab = TabConfig(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      label: label,
      notionDatabaseId: databaseId,
      order: current.length,
    );
    await storage.saveTabs([...current, newTab]);
  }

  Future<void> removeTab(String tabId) async {
    final storage = ref.read(storageServiceProvider);
    final current = await storage.getTabs();
    final updated = current.where((t) => t.id != tabId).toList();
    await storage.saveTabs(updated);
  }

  Future<void> reorderTabs(
      List<TabConfig> tabs, int oldIndex, int newIndex) async {
    final storage = ref.read(storageServiceProvider);
    final list = List<TabConfig>.from(tabs);
    if (newIndex > oldIndex) newIndex--;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    final reordered = list.indexed
        .map((e) => e.$2.copyWith(order: e.$1))
        .toList();
    await storage.saveTabs(reordered);
  }
}
