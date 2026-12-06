// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'class_level_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClassLevelEntry {

/// `classes.id` de cette classe additionnelle.
 int get classId;/// Niveau DANS cette classe (1 à `CharacterCreationDraft.totalLevel`).
 int get level;/// Sous-classe choisie pour CETTE classe additionnelle (`subclasses.id`),
/// résolue par la boucle généralisée dès que [level] atteint le seuil de
/// déverrouillage de cette classe (`subclasses.available_from_level`,
/// RAW doc section 3) — `null` tant que non choisie, ou si cette classe
/// n'a pas encore atteint son seuil.
 int? get subclassId;/// Choix nommé de niveau 1 propre à CETTE classe additionnelle (Style de
/// combat du Guerrier/Ennemi juré du Rôdeur — voir
/// `domain/class_choice_rules.dart::ClassChoiceKind`), résolu par la
/// boucle généralisée. `null` tant que non choisi, ou si cette classe
/// n'a pas de choix nommé de niveau 1 (voir
/// `ClassChoiceRules.kindFor`).
 String? get classFeatureChoiceValue;/// Second choix de niveau 1 propre à la SOUS-CLASSE de [subclassId] (ex.
/// type de dragon pour l'Ancêtre draconique du Lignage draconique de
/// l'Ensorceleur), résolu par la boucle généralisée. `null` tant que non
/// choisi, ou si [subclassId] n'a pas de second choix.
 String? get subclassFeatureChoiceValue;
/// Create a copy of ClassLevelEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClassLevelEntryCopyWith<ClassLevelEntry> get copyWith => _$ClassLevelEntryCopyWithImpl<ClassLevelEntry>(this as ClassLevelEntry, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClassLevelEntry&&(identical(other.classId, classId) || other.classId == classId)&&(identical(other.level, level) || other.level == level)&&(identical(other.subclassId, subclassId) || other.subclassId == subclassId)&&(identical(other.classFeatureChoiceValue, classFeatureChoiceValue) || other.classFeatureChoiceValue == classFeatureChoiceValue)&&(identical(other.subclassFeatureChoiceValue, subclassFeatureChoiceValue) || other.subclassFeatureChoiceValue == subclassFeatureChoiceValue));
}


@override
int get hashCode => Object.hash(runtimeType,classId,level,subclassId,classFeatureChoiceValue,subclassFeatureChoiceValue);

@override
String toString() {
  return 'ClassLevelEntry(classId: $classId, level: $level, subclassId: $subclassId, classFeatureChoiceValue: $classFeatureChoiceValue, subclassFeatureChoiceValue: $subclassFeatureChoiceValue)';
}


}

/// @nodoc
abstract mixin class $ClassLevelEntryCopyWith<$Res>  {
  factory $ClassLevelEntryCopyWith(ClassLevelEntry value, $Res Function(ClassLevelEntry) _then) = _$ClassLevelEntryCopyWithImpl;
@useResult
$Res call({
 int classId, int level, int? subclassId, String? classFeatureChoiceValue, String? subclassFeatureChoiceValue
});




}
/// @nodoc
class _$ClassLevelEntryCopyWithImpl<$Res>
    implements $ClassLevelEntryCopyWith<$Res> {
  _$ClassLevelEntryCopyWithImpl(this._self, this._then);

  final ClassLevelEntry _self;
  final $Res Function(ClassLevelEntry) _then;

/// Create a copy of ClassLevelEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? classId = null,Object? level = null,Object? subclassId = freezed,Object? classFeatureChoiceValue = freezed,Object? subclassFeatureChoiceValue = freezed,}) {
  return _then(ClassLevelEntry(
classId: null == classId ? _self.classId : classId // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,subclassId: freezed == subclassId ? _self.subclassId : subclassId // ignore: cast_nullable_to_non_nullable
as int?,classFeatureChoiceValue: freezed == classFeatureChoiceValue ? _self.classFeatureChoiceValue : classFeatureChoiceValue // ignore: cast_nullable_to_non_nullable
as String?,subclassFeatureChoiceValue: freezed == subclassFeatureChoiceValue ? _self.subclassFeatureChoiceValue : subclassFeatureChoiceValue // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ClassLevelEntry].
extension ClassLevelEntryPatterns on ClassLevelEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ClassLevelEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ClassLevelEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ClassLevelEntry value)  $default,){
final _that = this;
switch (_that) {
case _ClassLevelEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ClassLevelEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ClassLevelEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int classId,  int level,  int? subclassId,  String? classFeatureChoiceValue,  String? subclassFeatureChoiceValue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ClassLevelEntry() when $default != null:
return $default(_that.classId,_that.level,_that.subclassId,_that.classFeatureChoiceValue,_that.subclassFeatureChoiceValue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int classId,  int level,  int? subclassId,  String? classFeatureChoiceValue,  String? subclassFeatureChoiceValue)  $default,) {final _that = this;
switch (_that) {
case _ClassLevelEntry():
return $default(_that.classId,_that.level,_that.subclassId,_that.classFeatureChoiceValue,_that.subclassFeatureChoiceValue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int classId,  int level,  int? subclassId,  String? classFeatureChoiceValue,  String? subclassFeatureChoiceValue)?  $default,) {final _that = this;
switch (_that) {
case _ClassLevelEntry() when $default != null:
return $default(_that.classId,_that.level,_that.subclassId,_that.classFeatureChoiceValue,_that.subclassFeatureChoiceValue);case _:
  return null;

}
}

}

/// @nodoc


class _ClassLevelEntry implements ClassLevelEntry {
  const _ClassLevelEntry({required this.classId, required this.level, this.subclassId, this.classFeatureChoiceValue, this.subclassFeatureChoiceValue});
  

/// `classes.id` de cette classe additionnelle.
@override final  int classId;
/// Niveau DANS cette classe (1 à `CharacterCreationDraft.totalLevel`).
@override final  int level;
/// Sous-classe choisie pour CETTE classe additionnelle (`subclasses.id`),
/// résolue par la boucle généralisée dès que [level] atteint le seuil de
/// déverrouillage de cette classe (`subclasses.available_from_level`,
/// RAW doc section 3) — `null` tant que non choisie, ou si cette classe
/// n'a pas encore atteint son seuil.
@override final  int? subclassId;
/// Choix nommé de niveau 1 propre à CETTE classe additionnelle (Style de
/// combat du Guerrier/Ennemi juré du Rôdeur — voir
/// `domain/class_choice_rules.dart::ClassChoiceKind`), résolu par la
/// boucle généralisée. `null` tant que non choisi, ou si cette classe
/// n'a pas de choix nommé de niveau 1 (voir
/// `ClassChoiceRules.kindFor`).
@override final  String? classFeatureChoiceValue;
/// Second choix de niveau 1 propre à la SOUS-CLASSE de [subclassId] (ex.
/// type de dragon pour l'Ancêtre draconique du Lignage draconique de
/// l'Ensorceleur), résolu par la boucle généralisée. `null` tant que non
/// choisi, ou si [subclassId] n'a pas de second choix.
@override final  String? subclassFeatureChoiceValue;

/// Create a copy of ClassLevelEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClassLevelEntryCopyWith<_ClassLevelEntry> get copyWith => __$ClassLevelEntryCopyWithImpl<_ClassLevelEntry>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ClassLevelEntry&&(identical(other.classId, classId) || other.classId == classId)&&(identical(other.level, level) || other.level == level)&&(identical(other.subclassId, subclassId) || other.subclassId == subclassId)&&(identical(other.classFeatureChoiceValue, classFeatureChoiceValue) || other.classFeatureChoiceValue == classFeatureChoiceValue)&&(identical(other.subclassFeatureChoiceValue, subclassFeatureChoiceValue) || other.subclassFeatureChoiceValue == subclassFeatureChoiceValue));
}


@override
int get hashCode => Object.hash(runtimeType,classId,level,subclassId,classFeatureChoiceValue,subclassFeatureChoiceValue);

@override
String toString() {
  return 'ClassLevelEntry(classId: $classId, level: $level, subclassId: $subclassId, classFeatureChoiceValue: $classFeatureChoiceValue, subclassFeatureChoiceValue: $subclassFeatureChoiceValue)';
}


}

/// @nodoc
abstract mixin class _$ClassLevelEntryCopyWith<$Res> implements $ClassLevelEntryCopyWith<$Res> {
  factory _$ClassLevelEntryCopyWith(_ClassLevelEntry value, $Res Function(_ClassLevelEntry) _then) = __$ClassLevelEntryCopyWithImpl;
@override @useResult
$Res call({
 int classId, int level, int? subclassId, String? classFeatureChoiceValue, String? subclassFeatureChoiceValue
});




}
/// @nodoc
class __$ClassLevelEntryCopyWithImpl<$Res>
    implements _$ClassLevelEntryCopyWith<$Res> {
  __$ClassLevelEntryCopyWithImpl(this._self, this._then);

  final _ClassLevelEntry _self;
  final $Res Function(_ClassLevelEntry) _then;

/// Create a copy of ClassLevelEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? classId = null,Object? level = null,Object? subclassId = freezed,Object? classFeatureChoiceValue = freezed,Object? subclassFeatureChoiceValue = freezed,}) {
  return _then(_ClassLevelEntry(
classId: null == classId ? _self.classId : classId // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,subclassId: freezed == subclassId ? _self.subclassId : subclassId // ignore: cast_nullable_to_non_nullable
as int?,classFeatureChoiceValue: freezed == classFeatureChoiceValue ? _self.classFeatureChoiceValue : classFeatureChoiceValue // ignore: cast_nullable_to_non_nullable
as String?,subclassFeatureChoiceValue: freezed == subclassFeatureChoiceValue ? _self.subclassFeatureChoiceValue : subclassFeatureChoiceValue // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
