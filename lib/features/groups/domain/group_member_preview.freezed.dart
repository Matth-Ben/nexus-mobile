// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_member_preview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupMemberPreview {

 String get membershipId; String? get characterId; String? get portraitUrl; bool get isGameMaster;
/// Create a copy of GroupMemberPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupMemberPreviewCopyWith<GroupMemberPreview> get copyWith => _$GroupMemberPreviewCopyWithImpl<GroupMemberPreview>(this as GroupMemberPreview, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupMemberPreview&&(identical(other.membershipId, membershipId) || other.membershipId == membershipId)&&(identical(other.characterId, characterId) || other.characterId == characterId)&&(identical(other.portraitUrl, portraitUrl) || other.portraitUrl == portraitUrl)&&(identical(other.isGameMaster, isGameMaster) || other.isGameMaster == isGameMaster));
}


@override
int get hashCode => Object.hash(runtimeType,membershipId,characterId,portraitUrl,isGameMaster);

@override
String toString() {
  return 'GroupMemberPreview(membershipId: $membershipId, characterId: $characterId, portraitUrl: $portraitUrl, isGameMaster: $isGameMaster)';
}


}

/// @nodoc
abstract mixin class $GroupMemberPreviewCopyWith<$Res>  {
  factory $GroupMemberPreviewCopyWith(GroupMemberPreview value, $Res Function(GroupMemberPreview) _then) = _$GroupMemberPreviewCopyWithImpl;
@useResult
$Res call({
 String membershipId, String? characterId, String? portraitUrl, bool isGameMaster
});




}
/// @nodoc
class _$GroupMemberPreviewCopyWithImpl<$Res>
    implements $GroupMemberPreviewCopyWith<$Res> {
  _$GroupMemberPreviewCopyWithImpl(this._self, this._then);

  final GroupMemberPreview _self;
  final $Res Function(GroupMemberPreview) _then;

/// Create a copy of GroupMemberPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? membershipId = null,Object? characterId = freezed,Object? portraitUrl = freezed,Object? isGameMaster = null,}) {
  return _then(GroupMemberPreview(
membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,characterId: freezed == characterId ? _self.characterId : characterId // ignore: cast_nullable_to_non_nullable
as String?,portraitUrl: freezed == portraitUrl ? _self.portraitUrl : portraitUrl // ignore: cast_nullable_to_non_nullable
as String?,isGameMaster: null == isGameMaster ? _self.isGameMaster : isGameMaster // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupMemberPreview].
extension GroupMemberPreviewPatterns on GroupMemberPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupMemberPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupMemberPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupMemberPreview value)  $default,){
final _that = this;
switch (_that) {
case _GroupMemberPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupMemberPreview value)?  $default,){
final _that = this;
switch (_that) {
case _GroupMemberPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String membershipId,  String? characterId,  String? portraitUrl,  bool isGameMaster)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupMemberPreview() when $default != null:
return $default(_that.membershipId,_that.characterId,_that.portraitUrl,_that.isGameMaster);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String membershipId,  String? characterId,  String? portraitUrl,  bool isGameMaster)  $default,) {final _that = this;
switch (_that) {
case _GroupMemberPreview():
return $default(_that.membershipId,_that.characterId,_that.portraitUrl,_that.isGameMaster);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String membershipId,  String? characterId,  String? portraitUrl,  bool isGameMaster)?  $default,) {final _that = this;
switch (_that) {
case _GroupMemberPreview() when $default != null:
return $default(_that.membershipId,_that.characterId,_that.portraitUrl,_that.isGameMaster);case _:
  return null;

}
}

}

/// @nodoc


class _GroupMemberPreview implements GroupMemberPreview {
  const _GroupMemberPreview({required this.membershipId, this.characterId, this.portraitUrl, this.isGameMaster = false});
  

@override final  String membershipId;
@override final  String? characterId;
@override final  String? portraitUrl;
@override@JsonKey() final  bool isGameMaster;

/// Create a copy of GroupMemberPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupMemberPreviewCopyWith<_GroupMemberPreview> get copyWith => __$GroupMemberPreviewCopyWithImpl<_GroupMemberPreview>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupMemberPreview&&(identical(other.membershipId, membershipId) || other.membershipId == membershipId)&&(identical(other.characterId, characterId) || other.characterId == characterId)&&(identical(other.portraitUrl, portraitUrl) || other.portraitUrl == portraitUrl)&&(identical(other.isGameMaster, isGameMaster) || other.isGameMaster == isGameMaster));
}


@override
int get hashCode => Object.hash(runtimeType,membershipId,characterId,portraitUrl,isGameMaster);

@override
String toString() {
  return 'GroupMemberPreview(membershipId: $membershipId, characterId: $characterId, portraitUrl: $portraitUrl, isGameMaster: $isGameMaster)';
}


}

/// @nodoc
abstract mixin class _$GroupMemberPreviewCopyWith<$Res> implements $GroupMemberPreviewCopyWith<$Res> {
  factory _$GroupMemberPreviewCopyWith(_GroupMemberPreview value, $Res Function(_GroupMemberPreview) _then) = __$GroupMemberPreviewCopyWithImpl;
@override @useResult
$Res call({
 String membershipId, String? characterId, String? portraitUrl, bool isGameMaster
});




}
/// @nodoc
class __$GroupMemberPreviewCopyWithImpl<$Res>
    implements _$GroupMemberPreviewCopyWith<$Res> {
  __$GroupMemberPreviewCopyWithImpl(this._self, this._then);

  final _GroupMemberPreview _self;
  final $Res Function(_GroupMemberPreview) _then;

/// Create a copy of GroupMemberPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? membershipId = null,Object? characterId = freezed,Object? portraitUrl = freezed,Object? isGameMaster = null,}) {
  return _then(_GroupMemberPreview(
membershipId: null == membershipId ? _self.membershipId : membershipId // ignore: cast_nullable_to_non_nullable
as String,characterId: freezed == characterId ? _self.characterId : characterId // ignore: cast_nullable_to_non_nullable
as String?,portraitUrl: freezed == portraitUrl ? _self.portraitUrl : portraitUrl // ignore: cast_nullable_to_non_nullable
as String?,isGameMaster: null == isGameMaster ? _self.isGameMaster : isGameMaster // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
