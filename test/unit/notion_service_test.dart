import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memo_app/core/models/memo.dart';
import 'package:memo_app/core/services/notion_service.dart';

/// HTTP レスポンスをモックする Dio を生成するヘルパー
///
/// [handler] に RequestOptions を渡すと Map を返す。
/// 例外をスローするとステータス 401 の DioException に変換される。
Dio _makeDio(
  Map<String, dynamic> Function(RequestOptions options) handler, {
  int statusCode = 200,
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.notion.com/v1'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, h) {
        try {
          final data = handler(options);
          h.resolve(
            Response(
              requestOptions: options,
              data: data,
              statusCode: statusCode,
            ),
          );
        } on DioException catch (e) {
          h.reject(e);
        } catch (_) {
          h.reject(
            DioException(
              requestOptions: options,
              response: Response(
                requestOptions: options,
                statusCode: 401,
                data: {'message': 'Unauthorized'},
              ),
              type: DioExceptionType.badResponse,
            ),
          );
        }
      },
    ),
  );
  return dio;
}

/// saveMemo テスト用: DB スキーマ取得と page 作成の両方をモック
Dio _makeSaveMemoDio({
  Map<String, dynamic>? dbSchema,
  required List<Map<String, dynamic>> capturedRequests,
}) {
  final schema = dbSchema ??
      {
        'properties': {
          'Name': {'type': 'title'},
        },
      };

  final dio = Dio(BaseOptions(baseUrl: 'https://api.notion.com/v1'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, h) {
        if (options.path.contains('/databases/')) {
          h.resolve(
            Response(requestOptions: options, data: schema, statusCode: 200),
          );
        } else {
          capturedRequests.add(options.data as Map<String, dynamic>);
          h.resolve(
            Response(
              requestOptions: options,
              data: {'id': 'page-created'},
              statusCode: 200,
            ),
          );
        }
      },
    ),
  );
  return dio;
}

void main() {
  group('NotionService.validateToken', () {
    test('returns true when API responds with 200', () async {
      final dio = _makeDio((_) => {'object': 'user', 'id': 'user-1'});
      final svc = NotionService(apiToken: 'valid-token', dio: dio);
      expect(await svc.validateToken(), isTrue);
    });

    test('returns false when API throws DioException', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://api.notion.com/v1'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, h) => h.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response(
                requestOptions: options,
                statusCode: 401,
                data: {'message': 'Unauthorized'},
              ),
            ),
          ),
        ),
      );
      final svc = NotionService(apiToken: 'bad-token', dio: dio);
      expect(await svc.validateToken(), isFalse);
    });
  });

  group('NotionService.listDatabases', () {
    test('parses database list from search results', () async {
      final dio = _makeDio(
        (_) => {
          'results': [
            {
              'id': 'db-1',
              'title': [
                {'plain_text': 'My Notes', 'type': 'text'}
              ],
            },
            {
              'id': 'db-2',
              'title': [
                {'plain_text': '日記', 'type': 'text'}
              ],
            },
          ],
          'has_more': false,
          'next_cursor': null,
        },
      );
      final svc = NotionService(apiToken: 'token', dio: dio);
      final dbs = await svc.listDatabases();

      expect(dbs.length, 2);
      expect(dbs[0], {'id': 'db-1', 'title': 'My Notes'});
      expect(dbs[1], {'id': 'db-2', 'title': '日記'});
    });

    test('uses fallback label for database with no title', () async {
      final dio = _makeDio(
        (_) => {
          'results': [
            {'id': 'db-empty', 'title': <dynamic>[]},
          ],
          'has_more': false,
          'next_cursor': null,
        },
      );
      final svc = NotionService(apiToken: 'token', dio: dio);
      final dbs = await svc.listDatabases();

      expect(dbs[0]['title'], '（タイトルなし）');
    });

    test('paginates when has_more is true', () async {
      int callCount = 0;
      final dio = _makeDio((_) {
        callCount++;
        if (callCount == 1) {
          return {
            'results': [
              {
                'id': 'db-page1',
                'title': [
                  {'plain_text': 'First', 'type': 'text'}
                ],
              }
            ],
            'has_more': true,
            'next_cursor': 'cursor-abc',
          };
        }
        return {
          'results': [
            {
              'id': 'db-page2',
              'title': [
                {'plain_text': 'Second', 'type': 'text'}
              ],
            }
          ],
          'has_more': false,
          'next_cursor': null,
        };
      });

      final svc = NotionService(apiToken: 'token', dio: dio);
      final dbs = await svc.listDatabases();

      expect(dbs.length, 2);
      expect(callCount, 2);
      expect(dbs[0]['id'], 'db-page1');
      expect(dbs[1]['id'], 'db-page2');
    });
  });

  group('NotionService.saveMemo — content blocks', () {
    test('produces multiple blocks for content > 2000 chars', () async {
      final captured = <Map<String, dynamic>>[];
      final dio = _makeSaveMemoDio(capturedRequests: captured);
      final svc = NotionService(apiToken: 'token', dio: dio);

      final memo = Memo(
        content: 'a' * 4500,
        type: MemoType.text,
        targetDatabaseId: 'db-1',
        createdAt: DateTime(2026, 4, 10),
      );

      await svc.saveMemo(memo);

      final children = captured.first['children'] as List<dynamic>;
      expect(children.length, 3); // 2000 + 2000 + 500

      final firstChunk = (children[0] as Map<String, dynamic>)['paragraph']
          ['rich_text'][0]['text']['content'] as String;
      expect(firstChunk.length, 2000);
    });

    test('produces a single empty paragraph for empty content', () async {
      final captured = <Map<String, dynamic>>[];
      final dio = _makeSaveMemoDio(capturedRequests: captured);
      final svc = NotionService(apiToken: 'token', dio: dio);

      final memo = Memo(
        content: '',
        type: MemoType.text,
        targetDatabaseId: 'db-1',
        createdAt: DateTime(2026, 4, 10),
      );

      await svc.saveMemo(memo);

      final children = captured.first['children'] as List<dynamic>;
      expect(children.length, 1);
      final richText = (children[0] as Map<String, dynamic>)['paragraph']
          ['rich_text'] as List<dynamic>;
      expect(richText, isEmpty);
    });
  });

  group('NotionService.saveMemo — title', () {
    test('voice memo title starts with microphone emoji', () async {
      final captured = <Map<String, dynamic>>[];
      final dio = _makeSaveMemoDio(capturedRequests: captured);
      final svc = NotionService(apiToken: 'token', dio: dio);

      await svc.saveMemo(
        Memo(
          content: '音声テスト',
          type: MemoType.voice,
          targetDatabaseId: 'db-1',
          createdAt: DateTime(2026, 4, 10),
        ),
      );

      final title = _extractTitle(captured.first);
      expect(title, startsWith('🎙'));
    });

    test('text memo title starts with memo emoji', () async {
      final captured = <Map<String, dynamic>>[];
      final dio = _makeSaveMemoDio(capturedRequests: captured);
      final svc = NotionService(apiToken: 'token', dio: dio);

      await svc.saveMemo(
        Memo(
          content: 'テキストメモ',
          type: MemoType.text,
          targetDatabaseId: 'db-1',
          createdAt: DateTime(2026, 4, 10),
        ),
      );

      final title = _extractTitle(captured.first);
      expect(title, startsWith('📝'));
    });

    test('long content is truncated with ellipsis in title', () async {
      final captured = <Map<String, dynamic>>[];
      final dio = _makeSaveMemoDio(capturedRequests: captured);
      final svc = NotionService(apiToken: 'token', dio: dio);

      await svc.saveMemo(
        Memo(
          content: 'あ' * 200,
          type: MemoType.text,
          targetDatabaseId: 'db-1',
          createdAt: DateTime(2026, 4, 10),
        ),
      );

      final title = _extractTitle(captured.first);
      expect(title, endsWith('...'));
    });

    test('uses dynamic title property name from DB schema', () async {
      final captured = <Map<String, dynamic>>[];
      final dio = _makeSaveMemoDio(
        dbSchema: {
          'properties': {
            'タイトル': {'type': 'title'},
          },
        },
        capturedRequests: captured,
      );
      final svc = NotionService(apiToken: 'token', dio: dio);

      await svc.saveMemo(
        Memo(
          content: 'テスト',
          type: MemoType.text,
          targetDatabaseId: 'db-1',
          createdAt: DateTime(2026, 4, 10),
        ),
      );

      final props = captured.first['properties'] as Map<String, dynamic>;
      expect(props.containsKey('タイトル'), isTrue);
      expect(props.containsKey('Name'), isFalse);
    });
  });
}

String _extractTitle(Map<String, dynamic> body) {
  final props = body['properties'] as Map<String, dynamic>;
  final titlePropValue = props.values.first as Map<String, dynamic>;
  return (titlePropValue['title'] as List<dynamic>)[0]['text']['content']
      as String;
}
