import 'package:flutter_test/flutter_test.dart';
import 'package:memo_app/core/models/memo.dart';
import 'package:memo_app/core/models/tab_config.dart';

void main() {
  group('Memo', () {
    test('creates with required fields', () {
      final now = DateTime(2026, 4, 10);
      final memo = Memo(
        content: 'テスト内容',
        type: MemoType.voice,
        targetDatabaseId: 'db-id-123',
        createdAt: now,
      );

      expect(memo.content, 'テスト内容');
      expect(memo.type, MemoType.voice);
      expect(memo.targetDatabaseId, 'db-id-123');
      expect(memo.createdAt, now);
    });

    test('equality is value-based', () {
      final now = DateTime(2026, 4, 10);
      final a = Memo(
        content: 'hello',
        type: MemoType.text,
        targetDatabaseId: 'db-1',
        createdAt: now,
      );
      final b = Memo(
        content: 'hello',
        type: MemoType.text,
        targetDatabaseId: 'db-1',
        createdAt: now,
      );
      expect(a, equals(b));
    });

    test('copyWith replaces individual fields', () {
      final now = DateTime(2026, 4, 10);
      final original = Memo(
        content: '元の内容',
        type: MemoType.voice,
        targetDatabaseId: 'db-1',
        createdAt: now,
      );
      final updated = original.copyWith(content: '更新後');
      expect(updated.content, '更新後');
      expect(updated.type, MemoType.voice);
      expect(updated.targetDatabaseId, 'db-1');
    });

    test('toJson / fromJson round-trip', () {
      final now = DateTime.utc(2026, 4, 10, 8, 0, 0);
      final memo = Memo(
        content: 'JSON テスト',
        type: MemoType.text,
        targetDatabaseId: 'db-json',
        createdAt: now,
      );
      final json = memo.toJson();
      final restored = Memo.fromJson(json);
      expect(restored, equals(memo));
    });
  });

  group('TabConfig', () {
    test('creates with required fields and default order', () {
      const tab = TabConfig(
        id: 'tab-1',
        label: '日記',
        notionDatabaseId: 'notion-db-1',
      );
      expect(tab.id, 'tab-1');
      expect(tab.label, '日記');
      expect(tab.notionDatabaseId, 'notion-db-1');
      expect(tab.order, 0);
    });

    test('equality is value-based', () {
      const a = TabConfig(id: 't', label: 'A', notionDatabaseId: 'd');
      const b = TabConfig(id: 't', label: 'A', notionDatabaseId: 'd');
      expect(a, equals(b));
    });

    test('copyWith updates order', () {
      const tab = TabConfig(id: 't', label: 'A', notionDatabaseId: 'd');
      final moved = tab.copyWith(order: 3);
      expect(moved.order, 3);
      expect(moved.label, 'A');
    });

    test('toJson / fromJson round-trip', () {
      const tab = TabConfig(
        id: 'tab-2',
        label: 'メモ',
        notionDatabaseId: 'notion-db-2',
        order: 1,
      );
      final json = tab.toJson();
      final restored = TabConfig.fromJson(json);
      expect(restored, equals(tab));
    });
  });
}
