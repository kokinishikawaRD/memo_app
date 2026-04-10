import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/tab_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/notion_service.dart';
import '../home/home_providers.dart';
import 'settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabsAsync = ref.watch(tabsProvider);
    final autoSaveAsync = ref.watch(autoSaveProvider);

    return Scaffold(
      appBar: AppBar(
        leading: TextButton(
          onPressed: () => context.pop(),
          child: Text(
            '← 戻る',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 17,
            ),
          ),
        ),
        leadingWidth: 90,
        title: const Text('設定'),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text(
              '完了',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          // ── Notion 接続セクション ──
          _SectionHeader(label: 'Notion 接続'),
          _ApiKeyTile(),
          _ConnectionStatusTile(),
          const Divider(),

          // ── タブ管理セクション ──
          _SectionHeader(label: 'タブ管理'),
          tabsAsync.when(
            data: (tabs) => _TabManagementSection(tabs: tabs),
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                const ListTile(title: Text('読み込みエラー')),
          ),
          const Divider(),

          // ── 保存設定セクション ──
          _SectionHeader(label: '保存設定'),
          autoSaveAsync.when(
            data: (autoSave) => SwitchListTile(
              title: const Text('自動保存', style: AppTextStyles.bodyLarge),
              subtitle: Text(
                autoSave
                    ? '録音・入力後すぐに Notion へ保存します'
                    : '保存前に確認ダイアログを表示します',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.secondaryTextLight,
                ),
              ),
              value: autoSave,
              activeThumbColor: AppColors.success,
              onChanged: (val) async {
                final storage = ref.read(storageServiceProvider);
                await storage.setSaveMode(autoSave: val);
                ref.invalidate(autoSaveProvider);
              },
            ),
            loading: () => const SizedBox(height: 52),
            error: (_, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

// ── セクションヘッダー ──
class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20, AppSpacing.s20, AppSpacing.s20, AppSpacing.s8),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.secondaryTextLight,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ── 設定行（汎用）──
class _SettingsRow extends StatelessWidget {
  final String label;
  final Widget? trailing;

  const _SettingsRow({required this.label, this.trailing});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label, style: AppTextStyles.bodyLarge),
      trailing: trailing,
    );
  }
}

// ── 接続ステータスタイル ──
class _ConnectionStatusTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<String?>(
      future: ref.read(storageServiceProvider).getApiToken(),
      builder: (context, snapshot) {
        final hasToken =
            snapshot.hasData && (snapshot.data?.isNotEmpty ?? false);
        return _SettingsRow(
          label: '接続ステータス',
          trailing: Text(
            hasToken ? '✓ 接続済み' : '未設定',
            style: TextStyle(
              color: hasToken
                  ? const Color(0xFF10B981)
                  : AppColors.secondaryTextLight,
            ),
          ),
        );
      },
    );
  }
}

// ── API キー入力タイル ──
class _ApiKeyTile extends ConsumerStatefulWidget {
  @override
  ConsumerState<_ApiKeyTile> createState() => _ApiKeyTileState();
}

class _ApiKeyTileState extends ConsumerState<_ApiKeyTile> {
  final _controller = TextEditingController();
  bool _obscure = true;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final storage = ref.read(storageServiceProvider);
    final token = await storage.getApiToken();
    if (token != null && mounted) {
      setState(() => _controller.text = token);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s20, vertical: AppSpacing.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
        controller: _controller,
        obscureText: _obscure,
        decoration: InputDecoration(
          prefixIcon:
              const Icon(Icons.key_outlined, size: 20),
          hintText: 'secret_...',
          suffixIcon: IconButton(
            icon: Icon(_obscure
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
        onSubmitted: (val) async {
          final messenger = ScaffoldMessenger.of(context);
          final storage = ref.read(storageServiceProvider);
          await storage.saveApiToken(val.trim());
          if (mounted) {
            messenger.showSnackBar(
              const SnackBar(content: Text('API トークンを保存しました')),
            );
          }
        },
      ),
          const SizedBox(height: AppSpacing.s8),
          OutlinedButton(
            onPressed: _isTesting ? null : _testConnection,
            child: _isTesting
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('接続テスト'),
          ),
        ],
      ),
    );
  }

  Future<void> _testConnection() async {
    final token = _controller.text.trim();
    if (token.isEmpty) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isTesting = true);

    final storage = ref.read(storageServiceProvider);
    await storage.saveApiToken(token);

    final ok = await NotionService(apiToken: token).validateToken();
    if (mounted) {
      setState(() => _isTesting = false);
      messenger.showSnackBar(SnackBar(
        content: Text(ok ? '接続成功しました' : 'トークンが無効です。再確認してください。'),
        backgroundColor: ok ? AppColors.success : AppColors.primaryLight,
      ));
    }
  }
}

// ── タブ管理セクション ──
class _TabManagementSection extends ConsumerWidget {
  final List<TabConfig> tabs;
  const _TabManagementSection({required this.tabs});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tabs.length,
          onReorder: (oldIndex, newIndex) async {
            await ref
                .read(settingsProvider.notifier)
                .reorderTabs(tabs, oldIndex, newIndex);
            ref.invalidate(tabsProvider);
          },
          itemBuilder: (_, i) => ListTile(
            key: ValueKey(tabs[i].id),
            leading: const Icon(Icons.drag_handle),
            title: Text(tabs[i].label, style: AppTextStyles.bodyLarge),
            trailing: IconButton(
              icon: const Icon(Icons.remove_circle_outline,
                  color: AppColors.primaryLight),
              onPressed: () async {
                await ref
                    .read(settingsProvider.notifier)
                    .removeTab(tabs[i].id);
                ref.invalidate(tabsProvider);
              },
            ),
          ),
        ),
        ListTile(
          leading: Icon(Icons.add,
              color: Theme.of(context).colorScheme.primary),
          title: Text(
            'タブを追加',
            style: AppTextStyles.bodyLarge.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          onTap: () => _showAddTabDialog(context, ref),
        ),
      ],
    );
  }

  Future<void> _showAddTabDialog(BuildContext context, WidgetRef ref) async {
    final labelCtrl = TextEditingController();
    final dbIdCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('タブを追加'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: labelCtrl,
              decoration: const InputDecoration(hintText: 'タブ名（例: 日記）'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: dbIdCtrl,
              decoration:
                  const InputDecoration(hintText: 'Notion DB ID'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () async {
              final label = labelCtrl.text.trim();
              final dbId = dbIdCtrl.text.trim();
              if (label.isEmpty || dbId.isEmpty) return;
              await ref.read(settingsProvider.notifier).addTab(
                    label: label,
                    databaseId: dbId,
                  );
              ref.invalidate(tabsProvider);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('追加'),
          ),
        ],
      ),
    );
  }
}
