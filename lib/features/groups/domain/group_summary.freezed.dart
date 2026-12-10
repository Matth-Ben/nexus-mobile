// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupSummary {

 String get id; String get name; int get memberCount; String get founderId; int get deadCount; int get lowHpCount; int get playersCount; List<GroupMemberPreview> get members;
/// Create a copy of GroupSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupSummaryCopyWith<GroupSummary> get copyWith => _$GroupSummaryCopyWithImpl<GroupSummary>(this as GroupSummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.memberCount, memberCount) || other.memberCount == memberCount)&&(identical(other.founderId, founderId) || other.founderId == founderId)&&(identical(other.deadCount, deadCount) || other.deadCount == deadCount)&&(identical(other.lowHpCount, lowHpCount) || other.lowHpCount == lowHpCount)&&(identical(other.playersCount, playersCount) || other.playersCount == playersCount)&&const DeepCollectionEquality().equals(other.members, members));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,memberCount,founderId,deadCount,lowHpCount,playersCount,const DeepCollectionEquality().hash(members));

@override
String toString() {
  return 'GroupSummary(id: $id, name: $name, memberCount: $memberCount, founderId: $founderId, deadCount: $deadCount, lowHpCount: $lowHpCount, playersCount: $playersCount, members: $members)';
}


}

/// @nodoc
abstract mixin class $GroupSummaryCopyWith<$Res>  {
  factory $GroupSummaryCopyWith(GroupSummary value, $Res Function(GroupSummary) _then) = _$GroupSummaryCopyWithImpl;
@useResult
$Res call({
 String id, String name, int memberCount, String founderId, int deadCount, int lowHpCount, int playersCount, List<GroupMemberPreview> members
});




}
/// @nodoc
class _$GroupSummaryCopyWithImpl<$Res>
    implements $GroupSummaryCopyWith<$Res> {
  _$GroupSummaryCopyWithImpl(this._self, this._then);

  final GroupSummary _self;
  final $Res Function(GroupSummary) _then;

/// Create a copy of GroupSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? memberCount = null,Object? founderId = null,Object? deadCount = null,Object? lowHpCount = null,Object? playersCount = null,Object? members = null,}) {
  return _then(GroupSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,memberCount: null == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int,founderId: null == founderId ? _self.founderId : founderId // ignore: cast_nullable_to_non_nullable
as String,deadCount: null == deadCount ? _self.deadCount : deadCount // ignore: cast_nullable_to_non_nullable
as int,lowHpCount: null == lowHpCount ? _self.lowHpCount : lowHpCount // ignore: cast_nullable_to_non_nullable
as int,playersCount: null == playersCount ? _self.playersCount : playersCount // ignore: cast_nullable_to_non_nullable
as int,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<GroupMemberPreview>,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupSummary].
extension GroupSummaryPatterns on GroupSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupSummary value)  $default,){
final _that = this;
switch (_that) {
case _GroupSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupSummary value)?  $default,){
final _that = this;
switch (_that) {
case _GroupSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int memberCount,  String founderId,  int deadCount,  int lowHpCount,  int playersCount,  List<GroupMemberPreview> members)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupSummary() when $default != null:
return $default(_that.id,_that.name,_that.memberCount,_that.founderId,_that.deadCount,_that.lowHpCount,_that.playersCount,_that.members);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int memberCount,  String founderId,  int deadCount,  int lowHpCount,  int playersCount,  List<GroupMemberPreview> members)  $default,) {final _that = this;
switch (_that) {
case _GroupSummary():
return $default(_that.id,_that.name,_that.memberCount,_that.founderId,_that.deadCount,_that.lowHpCount,_that.playersCount,_that.members);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int memberCount,  String founderId,  int deadCount,  int lowHpCount,  int playersCount,  List<GroupMemberPreview> members)?  $default,) {final _that = this;
switch (_that) {
case _GroupSummary() when $default != null:
return $default(_that.id,_that.name,_that.memberCount,_that.founderId,_that.deadCount,_that.lowHpCount,_that.playersCount,_that.members);case _:
  return null;

}
}

}

/// @nodoc


class _GroupSummary implements GroupSummary {
  const _GroupSummary({required this.id, required this.name, required this.memberCount, required this.founderId, this.deadCount = 0, this.lowHpCount = 0, this.playersCount = 0,  List<GroupMemberPreview> members = const <GroupMemberPreview>[]}): _members = members;
  

@override final  String id;
@override final  String name;
@override final  int memberCount;
@override final  String founderId;
@override@JsonKey() final  int deadCount;
@override@JsonKey() final  int lowHpCount;
@override@JsonKey() final  int playersCount;
 final  List<GroupMemberPreview> _members;
@override@JsonKey() List<GroupMemberPreview> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}


/// Create a copy of GroupSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupSummaryCopyWith<_GroupSummary> get copyWith => __$GroupSummaryCopyWithImpl<_GroupSummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.memberCount, memberCount) || other.memberCount == memberCount)&&(identical(other.founderId, founderId) || other.founderId == founderId)&&(identical(other.deadCount, deadCount) || other.deadCount == deadCount)&&(identical(other.lowHpCount, lowHpCount) || other.lowHpCount == lowHpCount)&&(identical(other.playersCount, playersCount) || other.playersCount == playersCount)&&const DeepCollectionEquality().equals(other._members, _members));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,memberCount,founderId,deadCount,lowHpCount,playersCount,const DeepCollectionEquality().hash(_members));

@override
String toString() {
  return 'GroupSummary(id: $id, name: $name, memberCount: $memberCount, founderId: $founderId, deadCount: $deadCount, lowHpCount: $lowHpCount, playersCount: $playersCount, members: $members)';
}


}

/// @nodoc
abstract mixin class _$GroupSummaryCopyWith<$Res> implements $GroupSummaryCopyWith<$Res> {
  factory _$GroupSummaryCopyWith(_GroupSummary value, $Res Function(_GroupSummary) _then) = __$GroupSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int memberCount, String founderId, int deadCount, int lowHpCount, int playersCount, List<GroupMemberPreview> members
});




}
/// @nodoc
class __$GroupSummaryCopyWithImpl<$Res>
    implements _$GroupSummaryCopyWith<$Res> {
  __$GroupSummaryCopyWithImpl(this._self, this._then);

  final _GroupSummary _self;
  final $Res Function(_GroupSummary) _then;

/// Create a copy of GroupSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? memberCount = null,Object? founderId = null,Object? deadCount = null,Object? lowHpCount = null,Object? playersCount = null,Object? members = null,}) {
  return _then(_GroupSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,memberCount: null == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int,founderId: null == founderId ? _self.founderId : founderId // ignore: cast_nullable_to_non_nullable
as String,deadCount: null == deadCount ? _self.deadCount : deadCount // ignore: cast_nullable_to_non_nullable
as int,lowHpCount: null == lowHpCount ? _self.lowHpCount : lowHpCount // ignore: cast_nullable_to_non_nullable
as int,playersCount: null == playersCount ? _self.playersCount : playersCount // ignore: cast_nullable_to_non_nullable
as int,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<GroupMemberPreview>,
  ));
}


}

// dart format on
