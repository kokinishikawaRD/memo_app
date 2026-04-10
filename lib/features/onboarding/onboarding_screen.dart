import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/tab_config.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/app_theme.dart';
import 'onboarding_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _apiTokenController = TextEditingController();
  int _currentPage = 0;
  bool _isValidating = false;
  String? _errorMessage;

  @override
  void dispose() {
    _pageController.dispose();
    _apiTokenController.dispose();
    super.dispose();
  }

  Future<void> _validateToken() async {
    setState(() {
      _isValidating = true;
      _errorMessage = null;
    });

    final notifier = ref.read(onboardingProvider.notifier);
    final ok = await notifier.validateAndSaveToken(_apiTokenController.text.trim());

    setState(() => _isValidating = false);

    if (ok) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      setState(() => _errorMessage = 'トークンが無効です。再確認してください。');
    }
  }

  Future<void> _complete() async {
    await ref.read(onboardingProvider.notifier).complete();
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ステップインジケーター
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(2, (i) {
                  final isActive = i == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isActive
                          ? Theme.of(context).colorScheme.primary
                          : AppColors.borderLight,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  );
                }),
              ),
            ),

            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _ApiKeyPage(
                    controller: _apiTokenController,
                    isValidating: _isValidating,
                    errorMessage: _errorMessage,
                    onNext: _validateToken,
                  ),
                  _TabSetupPage(onComplete: _complete),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── ページ1: API キー入力 ──
class _ApiKeyPage extends StatelessWidget {
  final TextEditingController controller;
  final bool isValidating;
  final String? errorMessage;
  final VoidCallback onNext;

  const _ApiKeyPage({
    required this.controller,
    required this.isValidating,
    required this.errorMessage,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: AppSpacing.s40),
          // アプリアイコン
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: const Center(
              child: Text('🎙', style: TextStyle(fontSize: 36)),
            ),
          ),
          const SizedBox(height: AppSpacing.s20),
          Text('MemoApp', style: AppTextStyles.titleLarge),
          const SizedBox(height: AppSpacing.s8),
          Text(
            'Notion に声とテキストでメモを保存',
            style: AppTextStyles.bodyRegular.copyWith(
              color: AppColors.secondaryTextLight,
            ),
          ),
          const SizedBox(height: AppSpacing.s48),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Notion に接続する', style: AppTextStyles.titleSmall),
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            'Notion の Integration Token を入力してください。\n設定 > インテグレーションから作成できます。',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.secondaryTextLight,
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          TextField(
            controller: controller,
            obscureText: true,
            decoration: InputDecoration(
              prefixIcon: const Text(
                '🔑',
                style: TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              hintText: 'secret_...',
              errorText: errorMessage,
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: isValidating ? null : onNext,
            child: isValidating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('接続する'),
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            'API キーはデバイスに安全に保存されます',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.secondaryTextLight,
            ),
          ),
          const SizedBox(height: AppSpacing.s32),
        ],
      ),
    );
  }
}

// ── ページ2: タブ設定（Notion DB 選択） ──
class _TabSetupPage extends ConsumerStatefulWidget {
  final VoidCallback onComplete;
  const _TabSetupPage({required this.onComplete});

  @override
  ConsumerState<_TabSetupPage> createState() => _TabSetupPageState();
}

class _TabSetupPageState extends ConsumerState<_TabSetupPage> {
  List<Map<String, dynamic>> _databases = [];
  bool _isLoading = true;
  String? _errorMessage;

  // 追加済みタブの DB ID セット
  final Set<String> _addedIds = {};

  @override
  void initState() {
    super.initState();
    _loadDatabases();
  }

  Future<void> _loadDatabases() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final databases =
          await ref.read(onboardingProvider.notifier).listDatabases();
      if (mounted) {
        setState(() {
          _databases = databases;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'データベースの取得に失敗しました';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addTab(Map<String, dynamic> db) async {
    final storage = ref.read(storageServiceProvider);
    final current = await storage.getTabs();
    final newTab = TabConfig(
      id: db['id'] as String,
      label: db['title'] as String,
      notionDatabaseId: db['id'] as String,
      order: current.length,
    );
    await storage.saveTabs([...current, newTab]);
    setState(() => _addedIds.add(db['id'] as String));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.s32),
          Center(
            child: Text('タブを設定する', style: AppTextStyles.titleMedium),
          ),
          const SizedBox(height: AppSpacing.s8),
          Center(
            child: Text(
              '保存先の Notion データベースを選択してください',
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.secondaryTextLight),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.s24),

          // DB リスト
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_errorMessage!,
                                style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.primaryLight)),
                            const SizedBox(height: AppSpacing.s12),
                            TextButton(
                              onPressed: _loadDatabases,
                              child: const Text('再試行'),
                            ),
                          ],
                        ),
                      )
                    : _databases.isEmpty
                        ? Center(
                            child: Text(
                              'Notion にデータベースが見つかりませんでした\n設定画面から手動で追加できます',
                              style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.secondaryTextLight),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.separated(
                            itemCount: _databases.length,
                            separatorBuilder: (_, _) => const Divider(
                                height: 1),
                            itemBuilder: (_, i) {
                              final db = _databases[i];
                              final id = db['id'] as String;
                              final isAdded = _addedIds.contains(id);
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(db['title'] as String,
                                    style: AppTextStyles.bodyLarge),
                                subtitle: Text(
                                  id,
                                  style: AppTextStyles.caption.copyWith(
                                      color: AppColors.secondaryTextLight),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: isAdded
                                    ? const Icon(Icons.check_circle,
                                        color: Color(0xFF10B981))
                                    : TextButton(
                                        onPressed: () => _addTab(db),
                                        child: const Text('追加'),
                                      ),
                              );
                            },
                          ),
          ),

          ElevatedButton(
            onPressed: widget.onComplete,
            child: const Text('はじめる'),
          ),
          const SizedBox(height: AppSpacing.s12),
          if (_addedIds.isEmpty)
            Center(
              child: Text(
                'タブは設定画面からでも追加できます',
                style: AppTextStyles.caption
                    .copyWith(color: AppColors.secondaryTextLight),
              ),
            ),
          const SizedBox(height: AppSpacing.s32),
        ],
      ),
    );
  }
}
