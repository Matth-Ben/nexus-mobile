// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'class_spell_selection.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClassSpellSelection {

/// Sorts mineurs ("cantrips") choisis, noms affichés — même convention
/// noms-plutôt-qu'ids que `CharacterCreationDraft.classSkillChoices`.
 List<String> get cantrips;/// Sorts de niveau >= 1 choisis, TOUS niveaux confondus (voir la doc de
/// classe) — noms affichés.
 List<String> get spells;
/// Create a copy of ClassSpellSelection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClassSpellSelectionCopyWith<ClassSpellSelection> get copyWith => _$ClassSpellSelectionCopyWithImpl<ClassSpellSelection>(this as ClassSpellSelection, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClassSpellSelection&&const DeepCollectionEquality().equals(other.cantrips, cantrips)&&const DeepCollectionEquality().equals(other.spells, spells));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(cantrips),const DeepCollectionEquality().hash(spells));

@override
String toString() {
  return 'ClassSpellSelection(cantrips: $cantrips, spells: $spells)';
}


}

/// @nodoc
abstract mixin class $ClassSpellSelectionCopyWith<$Res>  {
  factory $ClassSpellSelectionCopyWith(ClassSpellSelection value, $Res Function(ClassSpellSelection) _then) = _$ClassSpellSelectionCopyWithImpl;
@useResult
$Res call({
 List<String> cantrips, List<String> spells
});




}
/// @nodoc
class _$ClassSpellSelectionCopyWithImpl<$Res>
    implements $ClassSpellSelectionCopyWith<$Res> {
  _$ClassSpellSelectionCopyWithImpl(this._self, this._then);

  final ClassSpellSelection _self;
  final $Res Function(ClassSpellSelection) _then;

/// Create a copy of ClassSpellSelection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cantrips = null,Object? spells = null,}) {
  return _then(ClassSpellSelection(
cantrips: null == cantrips ? _self.cantrips : cantrips // ignore: cast_nullable_to_non_nullable
as List<String>,spells: null == spells ? _self.spells : spells // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ClassSpellSelection].
extension ClassSpellSelectionPatterns on ClassSpellSelection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClassSpellSelection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClassSpellSelection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClassSpellSelection value)  $default,){
final _that = this;
switch (_that) {
case _ClassSpellSelection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClassSpellSelection value)?  $default,){
final _that = this;
switch (_that) {
case _ClassSpellSelection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> cantrips,  List<String> spells)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClassSpellSelection() when $default != null:
return $default(_that.cantrips,_that.spells);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> cantrips,  List<String> spells)  $default,) {final _that = this;
switch (_that) {
case _ClassSpellSelection():
return $default(_that.cantrips,_that.spells);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> cantrips,  List<String> spells)?  $default,) {final _that = this;
switch (_that) {
case _ClassSpellSelection() when $default != null:
return $default(_that.cantrips,_that.spells);case _:
  return null;

}
}

}

/// @nodoc


class _ClassSpellSelection implements ClassSpellSelection {
  const _ClassSpellSelection({ List<String> cantrips = const <String>[],  List<String> spells = const <String>[]}): _cantrips = cantrips,_spells = spells;
  

/// Sorts mineurs ("cantrips") choisis, noms affichés — même convention
/// noms-plutôt-qu'ids que `CharacterCreationDraft.classSkillChoices`.
 final  List<String> _cantrips;
/// Sorts mineurs ("cantrips") choisis, noms affichés — même convention
/// noms-plutôt-qu'ids que `CharacterCreationDraft.classSkillChoices`.
@override@JsonKey() List<String> get cantrips {
  if (_cantrips is EqualUnmodifiableListView) return _cantrips;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cantrips);
}

/// Sorts de niveau >= 1 choisis, TOUS niveaux confondus (voir la doc de
/// classe) — noms affichés.
 final  List<String> _spells;
/// Sorts de niveau >= 1 choisis, TOUS niveaux confondus (voir la doc de
/// classe) — noms affichés.
@override@JsonKey() List<String> get spells {
  if (_spells is EqualUnmodifiableListView) return _spells;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_spells);
}


/// Create a copy of ClassSpellSelection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClassSpellSelectionCopyWith<_ClassSpellSelection> get copyWith => __$ClassSpellSelectionCopyWithImpl<_ClassSpellSelection>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClassSpellSelection&&const DeepCollectionEquality().equals(other._cantrips, _cantrips)&&const DeepCollectionEquality().equals(other._spells, _spells));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_cantrips),const DeepCollectionEquality().hash(_spells));

@override
String toString() {
  return 'ClassSpellSelection(cantrips: $cantrips, spells: $spells)';
}


}

/// @nodoc
abstract mixin class _$ClassSpellSelectionCopyWith<$Res> implements $ClassSpellSelectionCopyWith<$Res> {
  factory _$ClassSpellSelectionCopyWith(_ClassSpellSelection value, $Res Function(_ClassSpellSelection) _then) = __$ClassSpellSelectionCopyWithImpl;
@override @useResult
$Res call({
 List<String> cantrips, List<String> spells
});




}
/// @nodoc
class __$ClassSpellSelectionCopyWithImpl<$Res>
    implements _$ClassSpellSelectionCopyWith<$Res> {
  __$ClassSpellSelectionCopyWithImpl(this._self, this._then);

  final _ClassSpellSelection _self;
  final $Res Function(_ClassSpellSelection) _then;

/// Create a copy of ClassSpellSelection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cantrips = null,Object? spells = null,}) {
  return _then(_ClassSpellSelection(
cantrips: null == cantrips ? _self._cantrips : cantrips // ignore: cast_nullable_to_non_nullable
as List<String>,spells: null == spells ? _self._spells : spells // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
