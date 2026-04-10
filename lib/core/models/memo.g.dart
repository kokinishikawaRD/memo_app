// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memo.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Memo _$MemoFromJson(Map<String, dynamic> json) => _Memo(
  content: json['content'] as String,
  type: $enumDecode(_$MemoTypeEnumMap, json['type']),
  targetDatabaseId: json['targetDatabaseId'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$MemoToJson(_Memo instance) => <String, dynamic>{
  'content': instance.content,
  'type': _$MemoTypeEnumMap[instance.type]!,
  'targetDatabaseId': instance.targetDatabaseId,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$MemoTypeEnumMap = {MemoType.voice: 'voice', MemoType.text: 'text'};
