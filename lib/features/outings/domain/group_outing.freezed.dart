// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_outing.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OutingPayer {

 String get uid;/// Whole pesos (COP), always positive.
 int get amount;
/// Create a copy of OutingPayer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutingPayerCopyWith<OutingPayer> get copyWith => _$OutingPayerCopyWithImpl<OutingPayer>(this as OutingPayer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OutingPayer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutingPayer&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.amount, _this.amount) || other.amount == _this.amount));
}


@override
int get hashCode {
  final _this = this as OutingPayer;
  return Object.hash(runtimeType,_this.uid,_this.amount);
}

@override
String toString() {
  final _this = this as OutingPayer;
  return 'OutingPayer(uid: ${_this.uid}, amount: ${_this.amount})';
}


}

/// @nodoc
abstract mixin class $OutingPayerCopyWith<$Res>  {
  factory $OutingPayerCopyWith(OutingPayer value, $Res Function(OutingPayer) _then) = _$OutingPayerCopyWithImpl;
@useResult
$Res call({
 String uid, int amount
});




}
/// @nodoc
class _$OutingPayerCopyWithImpl<$Res>
    implements $OutingPayerCopyWith<$Res> {
  _$OutingPayerCopyWithImpl(this._self, this._then);

  final OutingPayer _self;
  final $Res Function(OutingPayer) _then;

/// Create a copy of OutingPayer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? amount = null,}) {
  return _then(OutingPayer(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [OutingPayer].
extension OutingPayerPatterns on OutingPayer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutingPayer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutingPayer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutingPayer value)  $default,){
final _that = this;
switch (_that) {
case _OutingPayer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutingPayer value)?  $default,){
final _that = this;
switch (_that) {
case _OutingPayer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  int amount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutingPayer() when $default != null:
return $default(_that.uid,_that.amount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  int amount)  $default,) {final _that = this;
switch (_that) {
case _OutingPayer():
return $default(_that.uid,_that.amount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  int amount)?  $default,) {final _that = this;
switch (_that) {
case _OutingPayer() when $default != null:
return $default(_that.uid,_that.amount);case _:
  return null;

}
}

}

/// @nodoc


class _OutingPayer implements OutingPayer {
  const _OutingPayer({required this.uid, required this.amount});
  

@override final  String uid;
/// Whole pesos (COP), always positive.
@override final  int amount;

/// Create a copy of OutingPayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutingPayerCopyWith<_OutingPayer> get copyWith => __$OutingPayerCopyWithImpl<_OutingPayer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutingPayer&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.amount, amount) || other.amount == amount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uid,amount);
}

@override
String toString() {
    return 'OutingPayer(uid: $uid, amount: $amount)';
}


}

/// @nodoc
abstract mixin class _$OutingPayerCopyWith<$Res> implements $OutingPayerCopyWith<$Res> {
  factory _$OutingPayerCopyWith(_OutingPayer value, $Res Function(_OutingPayer) _then) = __$OutingPayerCopyWithImpl;
@override @useResult
$Res call({
 String uid, int amount
});




}
/// @nodoc
class __$OutingPayerCopyWithImpl<$Res>
    implements _$OutingPayerCopyWith<$Res> {
  __$OutingPayerCopyWithImpl(this._self, this._then);

  final _OutingPayer _self;
  final $Res Function(_OutingPayer) _then;

/// Create a copy of OutingPayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? amount = null,}) {
  return _then(_OutingPayer(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$OutingParticipant {

 String get uid;/// Whole pesos (COP).
 int get share;/// The share was set by hand ("Editado"); the rest is split equally.
 bool get fixed;/// Parts of the bill that are theirs (at least 1); only counts without
/// a [fixed] share.
 int get units;/// Short note of a fixed share ("sin carne").
 String? get note;/// Only for a guest: their name when the outing was saved.
 String? get name;/// Only for a guest: the color of their avatar, opaque ARGB.
 int? get colorValue;
/// Create a copy of OutingParticipant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutingParticipantCopyWith<OutingParticipant> get copyWith => _$OutingParticipantCopyWithImpl<OutingParticipant>(this as OutingParticipant, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OutingParticipant;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutingParticipant&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.share, _this.share) || other.share == _this.share)&&(identical(other.fixed, _this.fixed) || other.fixed == _this.fixed)&&(identical(other.units, _this.units) || other.units == _this.units)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.colorValue, _this.colorValue) || other.colorValue == _this.colorValue));
}


@override
int get hashCode {
  final _this = this as OutingParticipant;
  return Object.hash(runtimeType,_this.uid,_this.share,_this.fixed,_this.units,_this.note,_this.name,_this.colorValue);
}

@override
String toString() {
  final _this = this as OutingParticipant;
  return 'OutingParticipant(uid: ${_this.uid}, share: ${_this.share}, fixed: ${_this.fixed}, units: ${_this.units}, note: ${_this.note}, name: ${_this.name}, colorValue: ${_this.colorValue})';
}


}

/// @nodoc
abstract mixin class $OutingParticipantCopyWith<$Res>  {
  factory $OutingParticipantCopyWith(OutingParticipant value, $Res Function(OutingParticipant) _then) = _$OutingParticipantCopyWithImpl;
@useResult
$Res call({
 String uid, int share, bool fixed, int units, String? note, String? name, int? colorValue
});




}
/// @nodoc
class _$OutingParticipantCopyWithImpl<$Res>
    implements $OutingParticipantCopyWith<$Res> {
  _$OutingParticipantCopyWithImpl(this._self, this._then);

  final OutingParticipant _self;
  final $Res Function(OutingParticipant) _then;

/// Create a copy of OutingParticipant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? share = null,Object? fixed = null,Object? units = null,Object? note = freezed,Object? name = freezed,Object? colorValue = freezed,}) {
  return _then(OutingParticipant(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,share: null == share ? _self.share : share // ignore: cast_nullable_to_non_nullable
as int,fixed: null == fixed ? _self.fixed : fixed // ignore: cast_nullable_to_non_nullable
as bool,units: null == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as int,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,colorValue: freezed == colorValue ? _self.colorValue : colorValue // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [OutingParticipant].
extension OutingParticipantPatterns on OutingParticipant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutingParticipant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutingParticipant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutingParticipant value)  $default,){
final _that = this;
switch (_that) {
case _OutingParticipant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutingParticipant value)?  $default,){
final _that = this;
switch (_that) {
case _OutingParticipant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  int share,  bool fixed,  int units,  String? note,  String? name,  int? colorValue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutingParticipant() when $default != null:
return $default(_that.uid,_that.share,_that.fixed,_that.units,_that.note,_that.name,_that.colorValue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  int share,  bool fixed,  int units,  String? note,  String? name,  int? colorValue)  $default,) {final _that = this;
switch (_that) {
case _OutingParticipant():
return $default(_that.uid,_that.share,_that.fixed,_that.units,_that.note,_that.name,_that.colorValue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  int share,  bool fixed,  int units,  String? note,  String? name,  int? colorValue)?  $default,) {final _that = this;
switch (_that) {
case _OutingParticipant() when $default != null:
return $default(_that.uid,_that.share,_that.fixed,_that.units,_that.note,_that.name,_that.colorValue);case _:
  return null;

}
}

}

/// @nodoc


class _OutingParticipant extends OutingParticipant {
  const _OutingParticipant({required this.uid, required this.share, this.fixed = false, this.units = 1, this.note, this.name, this.colorValue}): super._();
  

@override final  String uid;
/// Whole pesos (COP).
@override final  int share;
/// The share was set by hand ("Editado"); the rest is split equally.
@override@JsonKey() final  bool fixed;
/// Parts of the bill that are theirs (at least 1); only counts without
/// a [fixed] share.
@override@JsonKey() final  int units;
/// Short note of a fixed share ("sin carne").
@override final  String? note;
/// Only for a guest: their name when the outing was saved.
@override final  String? name;
/// Only for a guest: the color of their avatar, opaque ARGB.
@override final  int? colorValue;

/// Create a copy of OutingParticipant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutingParticipantCopyWith<_OutingParticipant> get copyWith => __$OutingParticipantCopyWithImpl<_OutingParticipant>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutingParticipant&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.share, share) || other.share == share)&&(identical(other.fixed, fixed) || other.fixed == fixed)&&(identical(other.units, units) || other.units == units)&&(identical(other.note, note) || other.note == note)&&(identical(other.name, name) || other.name == name)&&(identical(other.colorValue, colorValue) || other.colorValue == colorValue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uid,share,fixed,units,note,name,colorValue);
}

@override
String toString() {
    return 'OutingParticipant(uid: $uid, share: $share, fixed: $fixed, units: $units, note: $note, name: $name, colorValue: $colorValue)';
}


}

/// @nodoc
abstract mixin class _$OutingParticipantCopyWith<$Res> implements $OutingParticipantCopyWith<$Res> {
  factory _$OutingParticipantCopyWith(_OutingParticipant value, $Res Function(_OutingParticipant) _then) = __$OutingParticipantCopyWithImpl;
@override @useResult
$Res call({
 String uid, int share, bool fixed, int units, String? note, String? name, int? colorValue
});




}
/// @nodoc
class __$OutingParticipantCopyWithImpl<$Res>
    implements _$OutingParticipantCopyWith<$Res> {
  __$OutingParticipantCopyWithImpl(this._self, this._then);

  final _OutingParticipant _self;
  final $Res Function(_OutingParticipant) _then;

/// Create a copy of OutingParticipant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? share = null,Object? fixed = null,Object? units = null,Object? note = freezed,Object? name = freezed,Object? colorValue = freezed,}) {
  return _then(_OutingParticipant(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,share: null == share ? _self.share : share // ignore: cast_nullable_to_non_nullable
as int,fixed: null == fixed ? _self.fixed : fixed // ignore: cast_nullable_to_non_nullable
as bool,units: null == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as int,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,colorValue: freezed == colorValue ? _self.colorValue : colorValue // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$PriceMark {

 String get uid; double get left; double get top; double get width; double get height;/// Whole pesos (COP), always positive.
 int get amount; PriceSource get source;
/// Create a copy of PriceMark
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PriceMarkCopyWith<PriceMark> get copyWith => _$PriceMarkCopyWithImpl<PriceMark>(this as PriceMark, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PriceMark;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PriceMark&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.left, _this.left) || other.left == _this.left)&&(identical(other.top, _this.top) || other.top == _this.top)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.source, _this.source) || other.source == _this.source));
}


@override
int get hashCode {
  final _this = this as PriceMark;
  return Object.hash(runtimeType,_this.uid,_this.left,_this.top,_this.width,_this.height,_this.amount,_this.source);
}

@override
String toString() {
  final _this = this as PriceMark;
  return 'PriceMark(uid: ${_this.uid}, left: ${_this.left}, top: ${_this.top}, width: ${_this.width}, height: ${_this.height}, amount: ${_this.amount}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $PriceMarkCopyWith<$Res>  {
  factory $PriceMarkCopyWith(PriceMark value, $Res Function(PriceMark) _then) = _$PriceMarkCopyWithImpl;
@useResult
$Res call({
 String uid, double left, double top, double width, double height, int amount, PriceSource source
});




}
/// @nodoc
class _$PriceMarkCopyWithImpl<$Res>
    implements $PriceMarkCopyWith<$Res> {
  _$PriceMarkCopyWithImpl(this._self, this._then);

  final PriceMark _self;
  final $Res Function(PriceMark) _then;

/// Create a copy of PriceMark
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? left = null,Object? top = null,Object? width = null,Object? height = null,Object? amount = null,Object? source = null,}) {
  return _then(PriceMark(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as double,top: null == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as double,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PriceSource,
  ));
}

}


/// Adds pattern-matching-related methods to [PriceMark].
extension PriceMarkPatterns on PriceMark {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PriceMark value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PriceMark() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PriceMark value)  $default,){
final _that = this;
switch (_that) {
case _PriceMark():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PriceMark value)?  $default,){
final _that = this;
switch (_that) {
case _PriceMark() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  double left,  double top,  double width,  double height,  int amount,  PriceSource source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PriceMark() when $default != null:
return $default(_that.uid,_that.left,_that.top,_that.width,_that.height,_that.amount,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  double left,  double top,  double width,  double height,  int amount,  PriceSource source)  $default,) {final _that = this;
switch (_that) {
case _PriceMark():
return $default(_that.uid,_that.left,_that.top,_that.width,_that.height,_that.amount,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  double left,  double top,  double width,  double height,  int amount,  PriceSource source)?  $default,) {final _that = this;
switch (_that) {
case _PriceMark() when $default != null:
return $default(_that.uid,_that.left,_that.top,_that.width,_that.height,_that.amount,_that.source);case _:
  return null;

}
}

}

/// @nodoc


class _PriceMark implements PriceMark {
  const _PriceMark({required this.uid, required this.left, required this.top, required this.width, required this.height, required this.amount, this.source = PriceSource.read});
  

@override final  String uid;
@override final  double left;
@override final  double top;
@override final  double width;
@override final  double height;
/// Whole pesos (COP), always positive.
@override final  int amount;
@override@JsonKey() final  PriceSource source;

/// Create a copy of PriceMark
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PriceMarkCopyWith<_PriceMark> get copyWith => __$PriceMarkCopyWithImpl<_PriceMark>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PriceMark&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.left, left) || other.left == left)&&(identical(other.top, top) || other.top == top)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.source, source) || other.source == source));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uid,left,top,width,height,amount,source);
}

@override
String toString() {
    return 'PriceMark(uid: $uid, left: $left, top: $top, width: $width, height: $height, amount: $amount, source: $source)';
}


}

/// @nodoc
abstract mixin class _$PriceMarkCopyWith<$Res> implements $PriceMarkCopyWith<$Res> {
  factory _$PriceMarkCopyWith(_PriceMark value, $Res Function(_PriceMark) _then) = __$PriceMarkCopyWithImpl;
@override @useResult
$Res call({
 String uid, double left, double top, double width, double height, int amount, PriceSource source
});




}
/// @nodoc
class __$PriceMarkCopyWithImpl<$Res>
    implements _$PriceMarkCopyWith<$Res> {
  __$PriceMarkCopyWithImpl(this._self, this._then);

  final _PriceMark _self;
  final $Res Function(_PriceMark) _then;

/// Create a copy of PriceMark
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? left = null,Object? top = null,Object? width = null,Object? height = null,Object? amount = null,Object? source = null,}) {
  return _then(_PriceMark(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as double,top: null == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as double,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PriceSource,
  ));
}


}

/// @nodoc
mixin _$OutingPhoto {

/// Cloudinary `secure_url`.
 String get url; int get width; int get height; int get bytes;/// "Factura" for the first one.
 String? get label;/// The prices marked on it, per person.
 List<PriceMark> get marks;
/// Create a copy of OutingPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutingPhotoCopyWith<OutingPhoto> get copyWith => _$OutingPhotoCopyWithImpl<OutingPhoto>(this as OutingPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OutingPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutingPhoto&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.bytes, _this.bytes) || other.bytes == _this.bytes)&&(identical(other.label, _this.label) || other.label == _this.label)&&const DeepCollectionEquality().equals(other.marks, _this.marks));
}


@override
int get hashCode {
  final _this = this as OutingPhoto;
  return Object.hash(runtimeType,_this.url,_this.width,_this.height,_this.bytes,_this.label,const DeepCollectionEquality().hash(_this.marks));
}

@override
String toString() {
  final _this = this as OutingPhoto;
  return 'OutingPhoto(url: ${_this.url}, width: ${_this.width}, height: ${_this.height}, bytes: ${_this.bytes}, label: ${_this.label}, marks: ${_this.marks})';
}


}

/// @nodoc
abstract mixin class $OutingPhotoCopyWith<$Res>  {
  factory $OutingPhotoCopyWith(OutingPhoto value, $Res Function(OutingPhoto) _then) = _$OutingPhotoCopyWithImpl;
@useResult
$Res call({
 String url, int width, int height, int bytes, String? label, List<PriceMark> marks
});




}
/// @nodoc
class _$OutingPhotoCopyWithImpl<$Res>
    implements $OutingPhotoCopyWith<$Res> {
  _$OutingPhotoCopyWithImpl(this._self, this._then);

  final OutingPhoto _self;
  final $Res Function(OutingPhoto) _then;

/// Create a copy of OutingPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? width = null,Object? height = null,Object? bytes = null,Object? label = freezed,Object? marks = null,}) {
  return _then(OutingPhoto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as int,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,marks: null == marks ? _self.marks : marks // ignore: cast_nullable_to_non_nullable
as List<PriceMark>,
  ));
}

}


/// Adds pattern-matching-related methods to [OutingPhoto].
extension OutingPhotoPatterns on OutingPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutingPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutingPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutingPhoto value)  $default,){
final _that = this;
switch (_that) {
case _OutingPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutingPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _OutingPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  int width,  int height,  int bytes,  String? label,  List<PriceMark> marks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutingPhoto() when $default != null:
return $default(_that.url,_that.width,_that.height,_that.bytes,_that.label,_that.marks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  int width,  int height,  int bytes,  String? label,  List<PriceMark> marks)  $default,) {final _that = this;
switch (_that) {
case _OutingPhoto():
return $default(_that.url,_that.width,_that.height,_that.bytes,_that.label,_that.marks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  int width,  int height,  int bytes,  String? label,  List<PriceMark> marks)?  $default,) {final _that = this;
switch (_that) {
case _OutingPhoto() when $default != null:
return $default(_that.url,_that.width,_that.height,_that.bytes,_that.label,_that.marks);case _:
  return null;

}
}

}

/// @nodoc


class _OutingPhoto implements OutingPhoto {
  const _OutingPhoto({required this.url, this.width = 0, this.height = 0, this.bytes = 0, this.label,  List<PriceMark> marks = const <PriceMark>[]}): _marks = marks;
  

/// Cloudinary `secure_url`.
@override final  String url;
@override@JsonKey() final  int width;
@override@JsonKey() final  int height;
@override@JsonKey() final  int bytes;
/// "Factura" for the first one.
@override final  String? label;
/// The prices marked on it, per person.
 final  List<PriceMark> _marks;
/// The prices marked on it, per person.
@override@JsonKey() List<PriceMark> get marks {
  if (_marks is EqualUnmodifiableListView) return _marks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_marks);
}


/// Create a copy of OutingPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutingPhotoCopyWith<_OutingPhoto> get copyWith => __$OutingPhotoCopyWithImpl<_OutingPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutingPhoto&&(identical(other.url, url) || other.url == url)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.bytes, bytes) || other.bytes == bytes)&&(identical(other.label, label) || other.label == label)&&const DeepCollectionEquality().equals(other.marks, _marks));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url,width,height,bytes,label,const DeepCollectionEquality().hash(_marks));
}

@override
String toString() {
    return 'OutingPhoto(url: $url, width: $width, height: $height, bytes: $bytes, label: $label, marks: $marks)';
}


}

/// @nodoc
abstract mixin class _$OutingPhotoCopyWith<$Res> implements $OutingPhotoCopyWith<$Res> {
  factory _$OutingPhotoCopyWith(_OutingPhoto value, $Res Function(_OutingPhoto) _then) = __$OutingPhotoCopyWithImpl;
@override @useResult
$Res call({
 String url, int width, int height, int bytes, String? label, List<PriceMark> marks
});




}
/// @nodoc
class __$OutingPhotoCopyWithImpl<$Res>
    implements _$OutingPhotoCopyWith<$Res> {
  __$OutingPhotoCopyWithImpl(this._self, this._then);

  final _OutingPhoto _self;
  final $Res Function(_OutingPhoto) _then;

/// Create a copy of OutingPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? width = null,Object? height = null,Object? bytes = null,Object? label = freezed,Object? marks = null,}) {
  return _then(_OutingPhoto(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as int,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,marks: null == marks ? _self._marks : marks // ignore: cast_nullable_to_non_nullable
as List<PriceMark>,
  ));
}


}

/// @nodoc
mixin _$GroupOuting {

 String get id; String get groupId;/// "Asado donde Feli" (2–40 characters).
 String get name;/// What it was about (0–140 characters).
 String get description;/// Whole pesos (COP), the whole bill (the tip included).
 int get total;/// When it happened (chosen by the user).
 DateTime get date; String get createdBy;/// Set by the server; `null` while a local write is pending.
 DateTime? get createdAt; DateTime? get updatedAt;/// They add up to [total]; by default only [createdBy].
 List<OutingPayer> get payers;/// They add up to [total].
 List<OutingParticipant> get participants;/// At most 4; the first one is the cover.
 List<OutingPhoto> get photos;/// Soft delete.
 bool get deleted; DateTime? get deletedAt;
/// Create a copy of GroupOuting
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupOutingCopyWith<GroupOuting> get copyWith => _$GroupOutingCopyWithImpl<GroupOuting>(this as GroupOuting, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupOuting;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupOuting&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.payers, _this.payers)&&const DeepCollectionEquality().equals(other.participants, _this.participants)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}


@override
int get hashCode {
  final _this = this as GroupOuting;
  return Object.hash(runtimeType,_this.id,_this.groupId,_this.name,_this.description,_this.total,_this.date,_this.createdBy,_this.createdAt,_this.updatedAt,const DeepCollectionEquality().hash(_this.payers),const DeepCollectionEquality().hash(_this.participants),const DeepCollectionEquality().hash(_this.photos),_this.deleted,_this.deletedAt);
}

@override
String toString() {
  final _this = this as GroupOuting;
  return 'GroupOuting(id: ${_this.id}, groupId: ${_this.groupId}, name: ${_this.name}, description: ${_this.description}, total: ${_this.total}, date: ${_this.date}, createdBy: ${_this.createdBy}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, payers: ${_this.payers}, participants: ${_this.participants}, photos: ${_this.photos}, deleted: ${_this.deleted}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $GroupOutingCopyWith<$Res>  {
  factory $GroupOutingCopyWith(GroupOuting value, $Res Function(GroupOuting) _then) = _$GroupOutingCopyWithImpl;
@useResult
$Res call({
 String id, String groupId, String name, String description, int total, DateTime date, String createdBy, DateTime? createdAt, DateTime? updatedAt, List<OutingPayer> payers, List<OutingParticipant> participants, List<OutingPhoto> photos, bool deleted, DateTime? deletedAt
});




}
/// @nodoc
class _$GroupOutingCopyWithImpl<$Res>
    implements $GroupOutingCopyWith<$Res> {
  _$GroupOutingCopyWithImpl(this._self, this._then);

  final GroupOuting _self;
  final $Res Function(GroupOuting) _then;

/// Create a copy of GroupOuting
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? groupId = null,Object? name = null,Object? description = null,Object? total = null,Object? date = null,Object? createdBy = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? payers = null,Object? participants = null,Object? photos = null,Object? deleted = null,Object? deletedAt = freezed,}) {
  return _then(GroupOuting(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,payers: null == payers ? _self.payers : payers // ignore: cast_nullable_to_non_nullable
as List<OutingPayer>,participants: null == participants ? _self.participants : participants // ignore: cast_nullable_to_non_nullable
as List<OutingParticipant>,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<OutingPhoto>,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupOuting].
extension GroupOutingPatterns on GroupOuting {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupOuting value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupOuting() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupOuting value)  $default,){
final _that = this;
switch (_that) {
case _GroupOuting():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupOuting value)?  $default,){
final _that = this;
switch (_that) {
case _GroupOuting() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String groupId,  String name,  String description,  int total,  DateTime date,  String createdBy,  DateTime? createdAt,  DateTime? updatedAt,  List<OutingPayer> payers,  List<OutingParticipant> participants,  List<OutingPhoto> photos,  bool deleted,  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupOuting() when $default != null:
return $default(_that.id,_that.groupId,_that.name,_that.description,_that.total,_that.date,_that.createdBy,_that.createdAt,_that.updatedAt,_that.payers,_that.participants,_that.photos,_that.deleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String groupId,  String name,  String description,  int total,  DateTime date,  String createdBy,  DateTime? createdAt,  DateTime? updatedAt,  List<OutingPayer> payers,  List<OutingParticipant> participants,  List<OutingPhoto> photos,  bool deleted,  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _GroupOuting():
return $default(_that.id,_that.groupId,_that.name,_that.description,_that.total,_that.date,_that.createdBy,_that.createdAt,_that.updatedAt,_that.payers,_that.participants,_that.photos,_that.deleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String groupId,  String name,  String description,  int total,  DateTime date,  String createdBy,  DateTime? createdAt,  DateTime? updatedAt,  List<OutingPayer> payers,  List<OutingParticipant> participants,  List<OutingPhoto> photos,  bool deleted,  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _GroupOuting() when $default != null:
return $default(_that.id,_that.groupId,_that.name,_that.description,_that.total,_that.date,_that.createdBy,_that.createdAt,_that.updatedAt,_that.payers,_that.participants,_that.photos,_that.deleted,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc


class _GroupOuting extends GroupOuting {
  const _GroupOuting({required this.id, required this.groupId, required this.name, this.description = '', required this.total, required this.date, required this.createdBy, this.createdAt, this.updatedAt,  List<OutingPayer> payers = const <OutingPayer>[],  List<OutingParticipant> participants = const <OutingParticipant>[],  List<OutingPhoto> photos = const <OutingPhoto>[], this.deleted = false, this.deletedAt}): _payers = payers,_participants = participants,_photos = photos,super._();
  

@override final  String id;
@override final  String groupId;
/// "Asado donde Feli" (2–40 characters).
@override final  String name;
/// What it was about (0–140 characters).
@override@JsonKey() final  String description;
/// Whole pesos (COP), the whole bill (the tip included).
@override final  int total;
/// When it happened (chosen by the user).
@override final  DateTime date;
@override final  String createdBy;
/// Set by the server; `null` while a local write is pending.
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;
/// They add up to [total]; by default only [createdBy].
 final  List<OutingPayer> _payers;
/// They add up to [total]; by default only [createdBy].
@override@JsonKey() List<OutingPayer> get payers {
  if (_payers is EqualUnmodifiableListView) return _payers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payers);
}

/// They add up to [total].
 final  List<OutingParticipant> _participants;
/// They add up to [total].
@override@JsonKey() List<OutingParticipant> get participants {
  if (_participants is EqualUnmodifiableListView) return _participants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_participants);
}

/// At most 4; the first one is the cover.
 final  List<OutingPhoto> _photos;
/// At most 4; the first one is the cover.
@override@JsonKey() List<OutingPhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

/// Soft delete.
@override@JsonKey() final  bool deleted;
@override final  DateTime? deletedAt;

/// Create a copy of GroupOuting
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupOutingCopyWith<_GroupOuting> get copyWith => __$GroupOutingCopyWithImpl<_GroupOuting>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupOuting&&(identical(other.id, id) || other.id == id)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.total, total) || other.total == total)&&(identical(other.date, date) || other.date == date)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.payers, _payers)&&const DeepCollectionEquality().equals(other.participants, _participants)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,groupId,name,description,total,date,createdBy,createdAt,updatedAt,const DeepCollectionEquality().hash(_payers),const DeepCollectionEquality().hash(_participants),const DeepCollectionEquality().hash(_photos),deleted,deletedAt);
}

@override
String toString() {
    return 'GroupOuting(id: $id, groupId: $groupId, name: $name, description: $description, total: $total, date: $date, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, payers: $payers, participants: $participants, photos: $photos, deleted: $deleted, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$GroupOutingCopyWith<$Res> implements $GroupOutingCopyWith<$Res> {
  factory _$GroupOutingCopyWith(_GroupOuting value, $Res Function(_GroupOuting) _then) = __$GroupOutingCopyWithImpl;
@override @useResult
$Res call({
 String id, String groupId, String name, String description, int total, DateTime date, String createdBy, DateTime? createdAt, DateTime? updatedAt, List<OutingPayer> payers, List<OutingParticipant> participants, List<OutingPhoto> photos, bool deleted, DateTime? deletedAt
});




}
/// @nodoc
class __$GroupOutingCopyWithImpl<$Res>
    implements _$GroupOutingCopyWith<$Res> {
  __$GroupOutingCopyWithImpl(this._self, this._then);

  final _GroupOuting _self;
  final $Res Function(_GroupOuting) _then;

/// Create a copy of GroupOuting
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? groupId = null,Object? name = null,Object? description = null,Object? total = null,Object? date = null,Object? createdBy = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? payers = null,Object? participants = null,Object? photos = null,Object? deleted = null,Object? deletedAt = freezed,}) {
  return _then(_GroupOuting(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,payers: null == payers ? _self._payers : payers // ignore: cast_nullable_to_non_nullable
as List<OutingPayer>,participants: null == participants ? _self._participants : participants // ignore: cast_nullable_to_non_nullable
as List<OutingParticipant>,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<OutingPhoto>,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
