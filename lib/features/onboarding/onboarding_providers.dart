import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/notion_service.dart';

/// オンボーディング完了済みかどうか
final isOnboardedProvider = FutureProvider<bool>((ref) async {
  final storage = ref.read(storageServiceProvider);
  return storage.isOnboarded();
});

/// オンボーディング操作
class OnboardingNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  /// API トークンを検証して保存
  Future<bool> validateAndSaveToken(String token) async {
    final notionService = NotionService(apiToken: token);
    final isValid = await notionService.validateToken();
    if (!isValid) return false;

    final storage = ref.read(storageServiceProvider);
    await storage.saveApiToken(token);
    return true;
  }

  /// Notion データベース一覧を取得（タブ設定用）
  Future<List<Map<String, dynamic>>> listDatabases() async {
    final storage = ref.read(storageServiceProvider);
    final token = await storage.getApiToken();
    if (token == null) return [];
    final notionService = NotionService(apiToken: token);
    return notionService.listDatabases();
  }

  /// オンボーディング完了
  Future<void> complete() async {
    final storage = ref.read(storageServiceProvider);
    await storage.setOnboarded();
    ref.invalidate(isOnboardedProvider);
  }
}

final onboardingProvider =
    AsyncNotifierProvider<OnboardingNotifier, void>(OnboardingNotifier.new);
