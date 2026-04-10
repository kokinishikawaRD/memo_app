import 'package:freezed_annotation/freezed_annotation.dart';

part 'tab_config.freezed.dart';
part 'tab_config.g.dart';

/// Notion データベースと紐づくタブ設定
@freezed
abstract class TabConfig with _$TabConfig {
  const factory TabConfig({
    required String id,
    required String label,           // 表示名（例: "日記"）
    required String notionDatabaseId, // Notion DB の ID
    @Default(0) int order,           // タブの表示順
  }) = _TabConfig;

  factory TabConfig.fromJson(Map<String, dynamic> json) =>
      _$TabConfigFromJson(json);
}
