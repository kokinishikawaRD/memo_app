// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tab_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TabConfig {

 String get id; String get label;// 表示名（例: "日記"）
 String get notionDatabaseId;// Notion DB の ID
 int get order;
/// Create a copy of TabConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TabConfigCopyWith<TabConfig> get copyWith => _$TabConfigCopyWithImpl<TabConfig>(this as TabConfig, _$identity);

  /// Serializes this TabConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TabConfig&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.notionDatabaseId, notionDatabaseId) || other.notionDatabaseId == notionDatabaseId)&&(identical(other.order, order) || other.order == order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,label,notionDatabaseId,order);

@override
String toString() {
  return 'TabConfig(id: $id, label: $label, notionDatabaseId: $notionDatabaseId, order: $order)';
}


}

/// @nodoc
abstract mixin class $TabConfigCopyWith<$Res>  {
  factory $TabConfigCopyWith(TabConfig value, $Res Function(TabConfig) _then) = _$TabConfigCopyWithImpl;
@useResult
$Res call({
 String id, String label, String notionDatabaseId, int order
});




}
/// @nodoc
class _$TabConfigCopyWithImpl<$Res>
    implements $TabConfigCopyWith<$Res> {
  _$TabConfigCopyWithImpl(this._self, this._then);

  final TabConfig _self;
  final $Res Function(TabConfig) _then;

/// Create a copy of TabConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,Object? notionDatabaseId = null,Object? order = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,notionDatabaseId: null == notionDatabaseId ? _self.notionDatabaseId : notionDatabaseId // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TabConfig].
extension TabConfigPatterns on TabConfig {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TabConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TabConfig() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TabConfig value)  $default,){
final _that = this;
switch (_that) {
case _TabConfig():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TabConfig value)?  $default,){
final _that = this;
switch (_that) {
case _TabConfig() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String label,  String notionDatabaseId,  int order)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TabConfig() when $default != null:
return $default(_that.id,_that.label,_that.notionDatabaseId,_that.order);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String label,  String notionDatabaseId,  int order)  $default,) {final _that = this;
switch (_that) {
case _TabConfig():
return $default(_that.id,_that.label,_that.notionDatabaseId,_that.order);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String label,  String notionDatabaseId,  int order)?  $default,) {final _that = this;
switch (_that) {
case _TabConfig() when $default != null:
return $default(_that.id,_that.label,_that.notionDatabaseId,_that.order);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TabConfig implements TabConfig {
  const _TabConfig({required this.id, required this.label, required this.notionDatabaseId, this.order = 0});
  factory _TabConfig.fromJson(Map<String, dynamic> json) => _$TabConfigFromJson(json);

@override final  String id;
@override final  String label;
// 表示名（例: "日記"）
@override final  String notionDatabaseId;
// Notion DB の ID
@override@JsonKey() final  int order;

/// Create a copy of TabConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TabConfigCopyWith<_TabConfig> get copyWith => __$TabConfigCopyWithImpl<_TabConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TabConfigToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TabConfig&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.notionDatabaseId, notionDatabaseId) || other.notionDatabaseId == notionDatabaseId)&&(identical(other.order, order) || other.order == order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,label,notionDatabaseId,order);

@override
String toString() {
  return 'TabConfig(id: $id, label: $label, notionDatabaseId: $notionDatabaseId, order: $order)';
}


}

/// @nodoc
abstract mixin class _$TabConfigCopyWith<$Res> implements $TabConfigCopyWith<$Res> {
  factory _$TabConfigCopyWith(_TabConfig value, $Res Function(_TabConfig) _then) = __$TabConfigCopyWithImpl;
@override @useResult
$Res call({
 String id, String label, String notionDatabaseId, int order
});




}
/// @nodoc
class __$TabConfigCopyWithImpl<$Res>
    implements _$TabConfigCopyWith<$Res> {
  __$TabConfigCopyWithImpl(this._self, this._then);

  final _TabConfig _self;
  final $Res Function(_TabConfig) _then;

/// Create a copy of TabConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,Object? notionDatabaseId = null,Object? order = null,}) {
  return _then(_TabConfig(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,notionDatabaseId: null == notionDatabaseId ? _self.notionDatabaseId : notionDatabaseId // ignore: cast_nullable_to_non_nullable
as String,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
