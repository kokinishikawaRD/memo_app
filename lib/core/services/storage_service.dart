import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import '../models/tab_config.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

/// API キー・設定の永続化（flutter_secure_storage）
class StorageService {
  final FlutterSecureStorage _storage;

  StorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _keyApiToken = 'notion_api_token';
  static const _keyTabs = 'tab_configs';
  static const _keySaveMode = 'auto_save_enabled';
  static const _keyOnboarded = 'is_onboarded';

  // ── Notion API トークン ──

  Future<void> saveApiToken(String token) async {
    await _storage.write(key: _keyApiToken, value: token);
  }

  Future<String?> getApiToken() async {
    return _storage.read(key: _keyApiToken);
  }

  Future<void> deleteApiToken() async {
    await _storage.delete(key: _keyApiToken);
  }

  // ── タブ設定 ──

  Future<void> saveTabs(List<TabConfig> tabs) async {
    final json = jsonEncode(tabs.map((t) => t.toJson()).toList());
    await _storage.write(key: _keyTabs, value: json);
  }

  Future<List<TabConfig>> getTabs() async {
    final raw = await _storage.read(key: _keyTabs);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => TabConfig.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ── 自動保存モード ──

  Future<void> setSaveMode({required bool autoSave}) async {
    await _storage.write(key: _keySaveMode, value: autoSave.toString());
  }

  Future<bool> getAutoSave() async {
    final val = await _storage.read(key: _keySaveMode);
    return val == 'true';
  }

  // ── オンボーディング完了フラグ ──

  Future<void> setOnboarded() async {
    await _storage.write(key: _keyOnboarded, value: 'true');
  }

  Future<bool> isOnboarded() async {
    final val = await _storage.read(key: _keyOnboarded);
    return val == 'true';
  }
}
