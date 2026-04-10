import 'package:freezed_annotation/freezed_annotation.dart';

part 'memo.freezed.dart';
part 'memo.g.dart';

enum MemoType { voice, text }

/// 送信前のメモデータ
@freezed
abstract class Memo with _$Memo {
  const factory Memo({
    required String content,
    required MemoType type,
    required String targetDatabaseId, // 保存先 Notion DB ID
    required DateTime createdAt,
  }) = _Memo;

  factory Memo.fromJson(Map<String, dynamic> json) => _$MemoFromJson(json);
}
