import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:memo_app/core/models/tab_config.dart';
import 'package:memo_app/features/home/home_providers.dart';
import 'package:memo_app/features/home/home_screen.dart';

// テスト用の最小 GoRouter
GoRouter _testRouter(Widget home) => GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => home),
        GoRoute(path: '/settings', builder: (_, __) => const Scaffold()),
      ],
    );

Widget _buildUnderTest({
  required List<TabConfig> tabs,
}) {
  return ProviderScope(
    overrides: [
      tabsProvider.overrideWith((_) async => tabs),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(const HomeScreen()),
    ),
  );
}

void main() {
  group('HomeScreen', () {
    testWidgets('タブなし: 空状態UIが表示される', (tester) async {
      await tester.pumpWidget(_buildUnderTest(tabs: []));
      await tester.pumpAndSettle();

      expect(find.text('保存先が設定されていません'), findsOneWidget);
      expect(find.text('設定を開く'), findsOneWidget);
    });

    testWidgets('タブあり: 録音ボタンと案内テキストが表示される', (tester) async {
      const tab = TabConfig(
        id: 't1',
        label: '日記',
        notionDatabaseId: 'db-1',
      );
      await tester.pumpWidget(_buildUnderTest(tabs: [tab]));
      await tester.pumpAndSettle();

      expect(find.text('ボタンを押して録音を開始してください'), findsOneWidget);
      expect(find.text('タップして録音'), findsOneWidget);
    });

    testWidgets('タブあり: 保存先ラベルが下部に表示される', (tester) async {
      const tab = TabConfig(
        id: 't1',
        label: '日記',
        notionDatabaseId: 'db-1',
      );
      await tester.pumpWidget(_buildUnderTest(tabs: [tab]));
      await tester.pumpAndSettle();

      expect(find.text('保存先: 日記'), findsOneWidget);
    });

    testWidgets('ローディング中: 録音エリアが表示される', (tester) async {
      // FutureProvider が解決前（loading）の状態では orElse ブランチが使われる
      final completer = Completer<List<TabConfig>>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tabsProvider.overrideWith((_) => completer.future),
          ],
          child: MaterialApp.router(
            routerConfig: _testRouter(const HomeScreen()),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('ボタンを押して録音を開始してください'), findsOneWidget);

      // Completer を完了させてペンディングタイマーを解消
      completer.complete([]);
      await tester.pumpAndSettle();
    });
  });
}
