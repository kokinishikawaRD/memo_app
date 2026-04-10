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
    await _dio.post(
      '/pages',
      data: {
        'parent': {'database_id': memo.targetDatabaseId},
        'properties': {
          'Name': {
            'title': [
              {
                'text': {
                  'content': _buildTitle(memo),
                },
              }
            ],
          },
        },
        'children': [
          {
            'object': 'block',
            'type': 'paragraph',
            'paragraph': {
              'rich_text': [
                {
                  'type': 'text',
                  'text': {'content': memo.content},
                }
              ],
            },
          }
        ],
      },
    );
  }

  String _buildTitle(Memo memo) {
    final date = memo.createdAt;
    final prefix = memo.type == MemoType.voice ? '🎙' : '📝';
    return '$prefix ${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
  }
}
