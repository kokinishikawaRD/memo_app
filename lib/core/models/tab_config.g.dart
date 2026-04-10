// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tab_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TabConfig _$TabConfigFromJson(Map<String, dynamic> json) => _TabConfig(
  id: json['id'] as String,
  label: json['label'] as String,
  notionDatabaseId: json['notionDatabaseId'] as String,
  order: (json['order'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$TabConfigToJson(_TabConfig instance) =>
    <String, dynamic>{
      'id': instance.id,
      'label': instance.label,
      'notionDatabaseId': instance.notionDatabaseId,
      'order': instance.order,
    };
