import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memo_app/core/models/tab_config.dart';
import 'package:memo_app/core/services/storage_service.dart';

void main() {
  late StorageService svc;

  setUp(() {
    // flutter_secure_storage が提供するインメモリ実装をテストに使用
    FlutterSecureStorage.setMockInitialValues({});
    svc = StorageService();
  });

  group('StorageService — API token', () {
    test('returns null when no token is saved', () async {
      expect(await svc.getApiToken(), isNull);
    });

    test('saves and retrieves token', () async {
      await svc.saveApiToken('secret-token-123');
      expect(await svc.getApiToken(), 'secret-token-123');
    });

    test('overwrites token on second save', () async {
      await svc.saveApiToken('old');
      await svc.saveApiToken('new');
      expect(await svc.getApiToken(), 'new');
    });

    test('returns null after deletion', () async {
      await svc.saveApiToken('token');
      await svc.deleteApiToken();
      expect(await svc.getApiToken(), isNull);
    });
  });

  group('StorageService — tabs', () {
    test('returns empty list when no tabs are saved', () async {
      final tabs = await svc.getTabs();
      expect(tabs, isEmpty);
    });

    test('saves and retrieves tab list', () async {
      final tabs = [
        const TabConfig(id: 'tab-1', label: '日記', notionDatabaseId: 'db-1'),
        const TabConfig(
          id: 'tab-2',
          label: 'メモ',
          notionDatabaseId: 'db-2',
          order: 1,
        ),
      ];
      await svc.saveTabs(tabs);
      final loaded = await svc.getTabs();

      expect(loaded.length, 2);
      expect(loaded[0].id, 'tab-1');
      expect(loaded[0].label, '日記');
      expect(loaded[1].order, 1);
    });

    test('overwrites previous tabs on second save', () async {
      await svc.saveTabs([
        const TabConfig(id: 'old', label: 'Old', notionDatabaseId: 'db-old'),
      ]);
      await svc.saveTabs([
        const TabConfig(id: 'new', label: 'New', notionDatabaseId: 'db-new'),
      ]);
      final loaded = await svc.getTabs();

      expect(loaded.length, 1);
      expect(loaded[0].id, 'new');
    });

    test('saves and retrieves empty tab list', () async {
      await svc.saveTabs([]);
      final loaded = await svc.getTabs();
      expect(loaded, isEmpty);
    });
  });

  group('StorageService — auto save mode', () {
    test('returns false by default', () async {
      expect(await svc.getAutoSave(), isFalse);
    });

    test('returns true after enabling auto save', () async {
      await svc.setSaveMode(autoSave: true);
      expect(await svc.getAutoSave(), isTrue);
    });

    test('returns false after disabling auto save', () async {
      await svc.setSaveMode(autoSave: true);
      await svc.setSaveMode(autoSave: false);
      expect(await svc.getAutoSave(), isFalse);
    });
  });

  group('StorageService — onboarding', () {
    test('returns false before onboarding', () async {
      expect(await svc.isOnboarded(), isFalse);
    });

    test('returns true after setOnboarded', () async {
      await svc.setOnboarded();
      expect(await svc.isOnboarded(), isTrue);
    });
  });
}
