import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/memo.dart';

final notionServiceProvider = Provider.family<NotionService, String>(
  (ref, apiToken) => NotionService(apiToken: apiToken),
);

/// Notion API との通信を担当
class NotionService {
  static const _baseUrl = 'https://api.notion.com/v1';
  static const _notionVersion = '2022-06-28';

  final Dio _dio;

  NotionService({required String apiToken})
      : _dio = Dio(
          BaseOptions(
            baseUrl: _baseUrl,
            headers: {
              'Authorization': 'Bearer $apiToken',
              'Notion-Version': _notionVersion,
              'Content-Type': 'application/json',
            },
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
          ),
        );

  /// API トークンが有効か確認（接続テスト）
  Future<bool> validateToken() async {
    try {
      await _dio.get('/users/me');
      return true;
    } on DioException {
      return false;
    }
  }

  /// データベース一覧を取得（オンボーディング用）
  Future<List<Map<String, dynamic>>> listDatabases() async {
    final response = await _dio.post(
      '/search',
      data: {
        'filter': {'value': 'database', 'property': 'object'},
        'sort': {'direction': 'descending', 'timestamp': 'last_edited_time'},
      },
    );
    final results = response.data['results'] as List<dynamic>;
    return results.map((e) {
      final titleProp = e['title'] as List<dynamic>;
      final title = titleProp.isNotEmpty
          ? titleProp.first['plain_text'] as String
          : '（タイトルなし）';
      return {'id': e['id'] as String, 'title': title};
    }).toList();
  }

  /// メモを Notion データベースに保存
  Future<void> saveMemo(Memo memo) async {
    final titleKey = await _getTitlePropertyName(memo.targetDatabaseId);

    await _dio.post(
      '/pages',
      data: {
        'parent': {'database_id': memo.targetDatabaseId},
        'properties': {
          titleKey: {
            'title': [
              {
                'text': {'content': _buildTitle(memo)},
              }
            ],
          },
        },
        'children': _buildContentBlocks(memo.content),
      },
    );
  }

  /// データベースのタイトルプロパティ名を取得（スキーマから動的に特定）
  Future<String> _getTitlePropertyName(String databaseId) async {
    try {
      final response = await _dio.get('/databases/$databaseId');
      final props = response.data['properties'] as Map<String, dynamic>;
      for (final entry in props.entries) {
        final prop = entry.value as Map<String, dynamic>;
        if (prop['type'] == 'title') return entry.key;
      }
    } on DioException {
      // フォールバック
    }
    return 'Name';
  }

  /// Notion のリッチテキストブロック上限(2000文字)を超えないよう分割
  List<Map<String, dynamic>> _buildContentBlocks(String content) {
    const maxLen = 2000;
    final blocks = <Map<String, dynamic>>[];
    var offset = 0;
    while (offset < content.length) {
      final chunk = content.substring(
        offset,
        (offset + maxLen).clamp(0, content.length),
      );
      blocks.add({
        'object': 'block',
        'type': 'paragraph',
        'paragraph': {
          'rich_text': [
            {
              'type': 'text',
              'text': {'content': chunk},
            }
          ],
        },
      });
      offset += maxLen;
    }
    return blocks.isEmpty
        ? [
            {
              'object': 'block',
              'type': 'paragraph',
              'paragraph': {'rich_text': []},
            }
          ]
        : blocks;
  }

  String _buildTitle(Memo memo) {
    final prefix = memo.type == MemoType.voice ? '🎙 ' : '📝 ';
    final content = memo.content.replaceAll('\n', ' ').trim();
    final body = content.length > 97 ? '${content.substring(0, 97)}...' : content;
    return '$prefix$body';
  }
}
