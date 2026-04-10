import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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

// ── ページ2: タブ設定 ──
class _TabSetupPage extends StatelessWidget {
  final VoidCallback onComplete;
  const _TabSetupPage({required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.s40),
          const Text('🗂', style: TextStyle(fontSize: 48)),
          const SizedBox(height: AppSpacing.s20),
          Text('タブを設定する', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.s12),
          Text(
            'Notion のデータベースをタブとして追加してください',
            style: AppTextStyles.bodyRegular.copyWith(
              color: AppColors.secondaryTextLight,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s32),
          // TODO: タブ追加 UI（設定画面と共通化）
          Text(
            '設定画面からタブを追加できます',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.secondaryTextLight,
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: onComplete,
            child: const Text('はじめる'),
          ),
          const SizedBox(height: AppSpacing.s32),
        ],
      ),
    );
  }
}
