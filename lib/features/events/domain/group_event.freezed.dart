// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SettlementTransfer {

 String get from; String get to;/// Whole pesos (COP), always positive.
 int get amount; String get movementId;
/// Create a copy of SettlementTransfer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettlementTransferCopyWith<SettlementTransfer> get copyWith => _$SettlementTransferCopyWithImpl<SettlementTransfer>(this as SettlementTransfer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SettlementTransfer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettlementTransfer&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.movementId, _this.movementId) || other.movementId == _this.movementId));
}


@override
int get hashCode {
  final _this = this as SettlementTransfer;
  return Object.hash(runtimeType,_this.from,_this.to,_this.amount,_this.movementId);
}

@override
String toString() {
  final _this = this as SettlementTransfer;
  return 'SettlementTransfer(from: ${_this.from}, to: ${_this.to}, amount: ${_this.amount}, movementId: ${_this.movementId})';
}


}

/// @nodoc
abstract mixin class $SettlementTransferCopyWith<$Res>  {
  factory $SettlementTransferCopyWith(SettlementTransfer value, $Res Function(SettlementTransfer) _then) = _$SettlementTransferCopyWithImpl;
@useResult
$Res call({
 String from, String to, int amount, String movementId
});




}
/// @nodoc
class _$SettlementTransferCopyWithImpl<$Res>
    implements $SettlementTransferCopyWith<$Res> {
  _$SettlementTransferCopyWithImpl(this._self, this._then);

  final SettlementTransfer _self;
  final $Res Function(SettlementTransfer) _then;

/// Create a copy of SettlementTransfer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = null,Object? to = null,Object? amount = null,Object? movementId = null,}) {
  return _then(SettlementTransfer(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,movementId: null == movementId ? _self.movementId : movementId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SettlementTransfer].
extension SettlementTransferPatterns on SettlementTransfer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SettlementTransfer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SettlementTransfer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SettlementTransfer value)  $default,){
final _that = this;
switch (_that) {
case _SettlementTransfer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SettlementTransfer value)?  $default,){
final _that = this;
switch (_that) {
case _SettlementTransfer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String from,  String to,  int amount,  String movementId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SettlementTransfer() when $default != null:
return $default(_that.from,_that.to,_that.amount,_that.movementId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String from,  String to,  int amount,  String movementId)  $default,) {final _that = this;
switch (_that) {
case _SettlementTransfer():
return $default(_that.from,_that.to,_that.amount,_that.movementId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String from,  String to,  int amount,  String movementId)?  $default,) {final _that = this;
switch (_that) {
case _SettlementTransfer() when $default != null:
return $default(_that.from,_that.to,_that.amount,_that.movementId);case _:
  return null;

}
}

}

/// @nodoc


class _SettlementTransfer implements SettlementTransfer {
  const _SettlementTransfer({required this.from, required this.to, required this.amount, required this.movementId});
  

@override final  String from;
@override final  String to;
/// Whole pesos (COP), always positive.
@override final  int amount;
@override final  String movementId;

/// Create a copy of SettlementTransfer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettlementTransferCopyWith<_SettlementTransfer> get copyWith => __$SettlementTransferCopyWithImpl<_SettlementTransfer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettlementTransfer&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.movementId, movementId) || other.movementId == movementId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,from,to,amount,movementId);
}

@override
String toString() {
    return 'SettlementTransfer(from: $from, to: $to, amount: $amount, movementId: $movementId)';
}


}

/// @nodoc
abstract mixin class _$SettlementTransferCopyWith<$Res> implements $SettlementTransferCopyWith<$Res> {
  factory _$SettlementTransferCopyWith(_SettlementTransfer value, $Res Function(_SettlementTransfer) _then) = __$SettlementTransferCopyWithImpl;
@override @useResult
$Res call({
 String from, String to, int amount, String movementId
});




}
/// @nodoc
class __$SettlementTransferCopyWithImpl<$Res>
    implements _$SettlementTransferCopyWith<$Res> {
  __$SettlementTransferCopyWithImpl(this._self, this._then);

  final _SettlementTransfer _self;
  final $Res Function(_SettlementTransfer) _then;

/// Create a copy of SettlementTransfer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = null,Object? to = null,Object? amount = null,Object? movementId = null,}) {
  return _then(_SettlementTransfer(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,movementId: null == movementId ? _self.movementId : movementId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$GroupEvent {

 String get id; String get groupId;/// "Viaje a Villa de Leyva" (2–40 characters).
 String get name;/// What it is about (0–140 characters).
 String get description;/// First day of the plan (informative: it does not limit the sections).
 DateTime get dateFrom;/// Last day of the plan, `null` for a single day.
 DateTime? get dateTo;/// The members taking part (2–10), the author included.
 List<String> get participantUids;/// At most 4, the first one is the cover (no prices marked on them).
 List<OutingPhoto> get photos; EventStatus get status; DateTime? get closedAt; String? get closedBy;/// How many times it was closed (0 = never): the settlement version.
 int get settlementVersion;/// The settlement in force: the payments written when it was closed.
 List<SettlementTransfer> get settlement; String get createdBy;/// Set by the server; `null` while a local write is pending.
 DateTime? get createdAt; DateTime? get updatedAt;/// Soft delete.
 bool get deleted; DateTime? get deletedAt;
/// Create a copy of GroupEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupEventCopyWith<GroupEvent> get copyWith => _$GroupEventCopyWithImpl<GroupEvent>(this as GroupEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GroupEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.dateFrom, _this.dateFrom) || other.dateFrom == _this.dateFrom)&&(identical(other.dateTo, _this.dateTo) || other.dateTo == _this.dateTo)&&const DeepCollectionEquality().equals(other.participantUids, _this.participantUids)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.closedBy, _this.closedBy) || other.closedBy == _this.closedBy)&&(identical(other.settlementVersion, _this.settlementVersion) || other.settlementVersion == _this.settlementVersion)&&const DeepCollectionEquality().equals(other.settlement, _this.settlement)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}


@override
int get hashCode {
  final _this = this as GroupEvent;
  return Object.hash(runtimeType,_this.id,_this.groupId,_this.name,_this.description,_this.dateFrom,_this.dateTo,const DeepCollectionEquality().hash(_this.participantUids),const DeepCollectionEquality().hash(_this.photos),_this.status,_this.closedAt,_this.closedBy,_this.settlementVersion,const DeepCollectionEquality().hash(_this.settlement),_this.createdBy,_this.createdAt,_this.updatedAt,_this.deleted,_this.deletedAt);
}

@override
String toString() {
  final _this = this as GroupEvent;
  return 'GroupEvent(id: ${_this.id}, groupId: ${_this.groupId}, name: ${_this.name}, description: ${_this.description}, dateFrom: ${_this.dateFrom}, dateTo: ${_this.dateTo}, participantUids: ${_this.participantUids}, photos: ${_this.photos}, status: ${_this.status}, closedAt: ${_this.closedAt}, closedBy: ${_this.closedBy}, settlementVersion: ${_this.settlementVersion}, settlement: ${_this.settlement}, createdBy: ${_this.createdBy}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, deleted: ${_this.deleted}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $GroupEventCopyWith<$Res>  {
  factory $GroupEventCopyWith(GroupEvent value, $Res Function(GroupEvent) _then) = _$GroupEventCopyWithImpl;
@useResult
$Res call({
 String id, String groupId, String name, String description, DateTime dateFrom, DateTime? dateTo, List<String> participantUids, List<OutingPhoto> photos, EventStatus status, DateTime? closedAt, String? closedBy, int settlementVersion, List<SettlementTransfer> settlement, String createdBy, DateTime? createdAt, DateTime? updatedAt, bool deleted, DateTime? deletedAt
});




}
/// @nodoc
class _$GroupEventCopyWithImpl<$Res>
    implements $GroupEventCopyWith<$Res> {
  _$GroupEventCopyWithImpl(this._self, this._then);

  final GroupEvent _self;
  final $Res Function(GroupEvent) _then;

/// Create a copy of GroupEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? groupId = null,Object? name = null,Object? description = null,Object? dateFrom = null,Object? dateTo = freezed,Object? participantUids = null,Object? photos = null,Object? status = null,Object? closedAt = freezed,Object? closedBy = freezed,Object? settlementVersion = null,Object? settlement = null,Object? createdBy = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? deleted = null,Object? deletedAt = freezed,}) {
  return _then(GroupEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,dateFrom: null == dateFrom ? _self.dateFrom : dateFrom // ignore: cast_nullable_to_non_nullable
as DateTime,dateTo: freezed == dateTo ? _self.dateTo : dateTo // ignore: cast_nullable_to_non_nullable
as DateTime?,participantUids: null == participantUids ? _self.participantUids : participantUids // ignore: cast_nullable_to_non_nullable
as List<String>,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<OutingPhoto>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventStatus,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedBy: freezed == closedBy ? _self.closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as String?,settlementVersion: null == settlementVersion ? _self.settlementVersion : settlementVersion // ignore: cast_nullable_to_non_nullable
as int,settlement: null == settlement ? _self.settlement : settlement // ignore: cast_nullable_to_non_nullable
as List<SettlementTransfer>,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupEvent].
extension GroupEventPatterns on GroupEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupEvent value)  $default,){
final _that = this;
switch (_that) {
case _GroupEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupEvent value)?  $default,){
final _that = this;
switch (_that) {
case _GroupEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String groupId,  String name,  String description,  DateTime dateFrom,  DateTime? dateTo,  List<String> participantUids,  List<OutingPhoto> photos,  EventStatus status,  DateTime? closedAt,  String? closedBy,  int settlementVersion,  List<SettlementTransfer> settlement,  String createdBy,  DateTime? createdAt,  DateTime? updatedAt,  bool deleted,  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupEvent() when $default != null:
return $default(_that.id,_that.groupId,_that.name,_that.description,_that.dateFrom,_that.dateTo,_that.participantUids,_that.photos,_that.status,_that.closedAt,_that.closedBy,_that.settlementVersion,_that.settlement,_that.createdBy,_that.createdAt,_that.updatedAt,_that.deleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String groupId,  String name,  String description,  DateTime dateFrom,  DateTime? dateTo,  List<String> participantUids,  List<OutingPhoto> photos,  EventStatus status,  DateTime? closedAt,  String? closedBy,  int settlementVersion,  List<SettlementTransfer> settlement,  String createdBy,  DateTime? createdAt,  DateTime? updatedAt,  bool deleted,  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _GroupEvent():
return $default(_that.id,_that.groupId,_that.name,_that.description,_that.dateFrom,_that.dateTo,_that.participantUids,_that.photos,_that.status,_that.closedAt,_that.closedBy,_that.settlementVersion,_that.settlement,_that.createdBy,_that.createdAt,_that.updatedAt,_that.deleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String groupId,  String name,  String description,  DateTime dateFrom,  DateTime? dateTo,  List<String> participantUids,  List<OutingPhoto> photos,  EventStatus status,  DateTime? closedAt,  String? closedBy,  int settlementVersion,  List<SettlementTransfer> settlement,  String createdBy,  DateTime? createdAt,  DateTime? updatedAt,  bool deleted,  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _GroupEvent() when $default != null:
return $default(_that.id,_that.groupId,_that.name,_that.description,_that.dateFrom,_that.dateTo,_that.participantUids,_that.photos,_that.status,_that.closedAt,_that.closedBy,_that.settlementVersion,_that.settlement,_that.createdBy,_that.createdAt,_that.updatedAt,_that.deleted,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc


class _GroupEvent extends GroupEvent {
  const _GroupEvent({required this.id, required this.groupId, required this.name, this.description = '', required this.dateFrom, this.dateTo,  List<String> participantUids = const <String>[],  List<OutingPhoto> photos = const <OutingPhoto>[], this.status = EventStatus.open, this.closedAt, this.closedBy, this.settlementVersion = 0,  List<SettlementTransfer> settlement = const <SettlementTransfer>[], required this.createdBy, this.createdAt, this.updatedAt, this.deleted = false, this.deletedAt}): _participantUids = participantUids,_photos = photos,_settlement = settlement,super._();
  

@override final  String id;
@override final  String groupId;
/// "Viaje a Villa de Leyva" (2–40 characters).
@override final  String name;
/// What it is about (0–140 characters).
@override@JsonKey() final  String description;
/// First day of the plan (informative: it does not limit the sections).
@override final  DateTime dateFrom;
/// Last day of the plan, `null` for a single day.
@override final  DateTime? dateTo;
/// The members taking part (2–10), the author included.
 final  List<String> _participantUids;
/// The members taking part (2–10), the author included.
@override@JsonKey() List<String> get participantUids {
  if (_participantUids is EqualUnmodifiableListView) return _participantUids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_participantUids);
}

/// At most 4, the first one is the cover (no prices marked on them).
 final  List<OutingPhoto> _photos;
/// At most 4, the first one is the cover (no prices marked on them).
@override@JsonKey() List<OutingPhoto> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override@JsonKey() final  EventStatus status;
@override final  DateTime? closedAt;
@override final  String? closedBy;
/// How many times it was closed (0 = never): the settlement version.
@override@JsonKey() final  int settlementVersion;
/// The settlement in force: the payments written when it was closed.
 final  List<SettlementTransfer> _settlement;
/// The settlement in force: the payments written when it was closed.
@override@JsonKey() List<SettlementTransfer> get settlement {
  if (_settlement is EqualUnmodifiableListView) return _settlement;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_settlement);
}

@override final  String createdBy;
/// Set by the server; `null` while a local write is pending.
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;
/// Soft delete.
@override@JsonKey() final  bool deleted;
@override final  DateTime? deletedAt;

/// Create a copy of GroupEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupEventCopyWith<_GroupEvent> get copyWith => __$GroupEventCopyWithImpl<_GroupEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.dateFrom, dateFrom) || other.dateFrom == dateFrom)&&(identical(other.dateTo, dateTo) || other.dateTo == dateTo)&&const DeepCollectionEquality().equals(other.participantUids, _participantUids)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.status, status) || other.status == status)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.closedBy, closedBy) || other.closedBy == closedBy)&&(identical(other.settlementVersion, settlementVersion) || other.settlementVersion == settlementVersion)&&const DeepCollectionEquality().equals(other.settlement, _settlement)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,groupId,name,description,dateFrom,dateTo,const DeepCollectionEquality().hash(_participantUids),const DeepCollectionEquality().hash(_photos),status,closedAt,closedBy,settlementVersion,const DeepCollectionEquality().hash(_settlement),createdBy,createdAt,updatedAt,deleted,deletedAt);
}

@override
String toString() {
    return 'GroupEvent(id: $id, groupId: $groupId, name: $name, description: $description, dateFrom: $dateFrom, dateTo: $dateTo, participantUids: $participantUids, photos: $photos, status: $status, closedAt: $closedAt, closedBy: $closedBy, settlementVersion: $settlementVersion, settlement: $settlement, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, deleted: $deleted, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$GroupEventCopyWith<$Res> implements $GroupEventCopyWith<$Res> {
  factory _$GroupEventCopyWith(_GroupEvent value, $Res Function(_GroupEvent) _then) = __$GroupEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String groupId, String name, String description, DateTime dateFrom, DateTime? dateTo, List<String> participantUids, List<OutingPhoto> photos, EventStatus status, DateTime? closedAt, String? closedBy, int settlementVersion, List<SettlementTransfer> settlement, String createdBy, DateTime? createdAt, DateTime? updatedAt, bool deleted, DateTime? deletedAt
});




}
/// @nodoc
class __$GroupEventCopyWithImpl<$Res>
    implements _$GroupEventCopyWith<$Res> {
  __$GroupEventCopyWithImpl(this._self, this._then);

  final _GroupEvent _self;
  final $Res Function(_GroupEvent) _then;

/// Create a copy of GroupEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? groupId = null,Object? name = null,Object? description = null,Object? dateFrom = null,Object? dateTo = freezed,Object? participantUids = null,Object? photos = null,Object? status = null,Object? closedAt = freezed,Object? closedBy = freezed,Object? settlementVersion = null,Object? settlement = null,Object? createdBy = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? deleted = null,Object? deletedAt = freezed,}) {
  return _then(_GroupEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,dateFrom: null == dateFrom ? _self.dateFrom : dateFrom // ignore: cast_nullable_to_non_nullable
as DateTime,dateTo: freezed == dateTo ? _self.dateTo : dateTo // ignore: cast_nullable_to_non_nullable
as DateTime?,participantUids: null == participantUids ? _self._participantUids : participantUids // ignore: cast_nullable_to_non_nullable
as List<String>,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<OutingPhoto>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as EventStatus,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedBy: freezed == closedBy ? _self.closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as String?,settlementVersion: null == settlementVersion ? _self.settlementVersion : settlementVersion // ignore: cast_nullable_to_non_nullable
as int,settlement: null == settlement ? _self._settlement : settlement // ignore: cast_nullable_to_non_nullable
as List<SettlementTransfer>,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$EventSection {

 String get id; String get eventId; String get groupId;/// "Hospedaje" (2–40 characters).
 String get name;/// Whole pesos (COP), the whole bill.
 int get total;/// When it happened (chosen by the user).
 DateTime get date;/// Position in the event (0 first).
 int get order;/// They add up to [total].
 List<OutingPayer> get payers;/// They add up to [total].
 List<OutingParticipant> get participants;/// At most 4; the first one is the cover.
 List<OutingPhoto> get photos; String get createdBy; DateTime? get createdAt; DateTime? get updatedAt;/// Soft delete.
 bool get deleted; DateTime? get deletedAt;
/// Create a copy of EventSection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventSectionCopyWith<EventSection> get copyWith => _$EventSectionCopyWithImpl<EventSection>(this as EventSection, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventSection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventSection&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.order, _this.order) || other.order == _this.order)&&const DeepCollectionEquality().equals(other.payers, _this.payers)&&const DeepCollectionEquality().equals(other.participants, _this.participants)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}


@override
int get hashCode {
  final _this = this as EventSection;
  return Object.hash(runtimeType,_this.id,_this.eventId,_this.groupId,_this.name,_this.total,_this.date,_this.order,const DeepCollectionEquality().hash(_this.payers),const DeepCollectionEquality().hash(_this.participants),const DeepCollectionEquality().hash(_this.photos),_this.createdBy,_this.createdAt,_this.updatedAt,_this.deleted,_this.deletedAt);
}

@override
String toString() {
  final _this = this as EventSection;
  return 'EventSection(id: ${_this.id}, eventId: ${_this.eventId}, groupId: ${_this.groupId}, name: ${_this.name}, total: ${_this.total}, date: ${_this.date}, order: ${_this.order}, payers: ${_this.payers}, participants: ${_this.participants}, photos: ${_this.photos}, createdBy: ${_this.createdBy}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, deleted: ${_this.deleted}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $EventSectionCopyWith<$Res>  {
  factory $EventSectionCopyWith(EventSection value, $Res Function(EventSection) _then) = _$EventSectionCopyWithImpl;
@useResult
$Res call({
 String id, String eventId, String groupId, String name, int total, DateTime date, int order, List<OutingPayer> payers, List<OutingParticipant> participants, List<OutingPhoto> photos, String createdBy, DateTime? createdAt, DateTime? updatedAt, bool deleted, DateTime? deletedAt
});




}
/// @nodoc
class _$EventSectionCopyWithImpl<$Res>
    implements $EventSectionCopyWith<$Res> {
  _$EventSectionCopyWithImpl(this._self, this._then);

  final EventSection _self;
  final $Res Function(EventSection) _then;

/// Create a copy of EventSection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? eventId = null,Object? groupId = null,Object? name = null,Object? total = null,Object? date = null,Object? order = null,Object? payers = null,Object? participants = null,Object? photos = null,Object? createdBy = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? deleted = null,Object? deletedAt = freezed,}) {
  return _then(EventSection(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,payers: null == payers ? _self.payers : payers // ignore: cast_nullable_to_non_nullable
as List<OutingPayer>,participants: null == participants ? _self.participants : participants // ignore: cast_nullable_to_non_nullable
as List<OutingParticipant>,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<OutingPhoto>,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [EventSection].
extension EventSectionPatterns on EventSection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventSection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventSection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventSection value)  $default,){
final _that = this;
switch (_that) {
case _EventSection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventSection value)?  $default,){
final _that = this;
switch (_that) {
case _EventSection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String eventId,  String groupId,  String name,  int total,  DateTime date,  int order,  List<OutingPayer> payers,  List<OutingParticipant> participants,  List<OutingPhoto> photos,  String createdBy,  DateTime? createdAt,  DateTime? updatedAt,  bool deleted,  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventSection() when $default != null:
return $default(_that.id,_that.eventId,_that.groupId,_that.name,_that.total,_that.date,_that.order,_that.payers,_that.participants,_that.photos,_that.createdBy,_that.createdAt,_that.updatedAt,_that.deleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String eventId,  String groupId,  String name,  int total,  DateTime date,  int order,  List<OutingPayer> payers,  List<OutingParticipant> participants,  List<OutingPhoto> photos,  String createdBy,  DateTime? createdAt,  DateTime? updatedAt,  bool deleted,  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _EventSection():
return $default(_that.id,_that.eventId,_that.groupId,_that.name,_that.total,_that.date,_that.order,_that.payers,_that.participants,_that.photos,_that.createdBy,_that.createdAt,_that.updatedAt,_that.deleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String eventId,  String groupId,  String name,  int total,  DateTime date,  int order,  List<OutingPayer> payers,  List<OutingParticipant> participants,  List<OutingPhoto> photos,  String createdBy,  DateTime? createdAt,  DateTime? updatedAt,  bool deleted,  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _EventSection() when $default != null:
return $default(_that.id,_that.eventId,_that.groupId,_that.name,_that.total,_that.date,_that.order,_that.payers,_that.participants,_that.photos,_that.createdBy,_that.createdAt,_that.updatedAt,_that.deleted,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc


class _EventSection extends EventSection {
  const _EventSection({required this.id, required this.eventId, required this.groupId, required this.name, required this.total, required this.date, this.order = 0,  List<OutingPayer> payers = const <OutingPayer>[],  List<OutingParticipant> participants = const <OutingParticipant>[],  List<OutingPhoto> photos = const <OutingPhoto>[], required this.createdBy, this.createdAt, this.updatedAt, this.deleted = false, this.deletedAt}): _payers = payers,_participants = participants,_photos = photos,super._();
  

@override final  String id;
@override final  String eventId;
@override final  String groupId;
/// "Hospedaje" (2–40 characters).
@override final  String name;
/// Whole pesos (COP), the whole bill.
@override final  int total;
/// When it happened (chosen by the user).
@override final  DateTime date;
/// Position in the event (0 first).
@override@JsonKey() final  int order;
/// They add up to [total].
 final  List<OutingPayer> _payers;
/// They add up to [total].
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

@override final  String createdBy;
@override final  DateTime? createdAt;
@override final  DateTime? updatedAt;
/// Soft delete.
@override@JsonKey() final  bool deleted;
@override final  DateTime? deletedAt;

/// Create a copy of EventSection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventSectionCopyWith<_EventSection> get copyWith => __$EventSectionCopyWithImpl<_EventSection>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventSection&&(identical(other.id, id) || other.id == id)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.name, name) || other.name == name)&&(identical(other.total, total) || other.total == total)&&(identical(other.date, date) || other.date == date)&&(identical(other.order, order) || other.order == order)&&const DeepCollectionEquality().equals(other.payers, _payers)&&const DeepCollectionEquality().equals(other.participants, _participants)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,eventId,groupId,name,total,date,order,const DeepCollectionEquality().hash(_payers),const DeepCollectionEquality().hash(_participants),const DeepCollectionEquality().hash(_photos),createdBy,createdAt,updatedAt,deleted,deletedAt);
}

@override
String toString() {
    return 'EventSection(id: $id, eventId: $eventId, groupId: $groupId, name: $name, total: $total, date: $date, order: $order, payers: $payers, participants: $participants, photos: $photos, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, deleted: $deleted, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$EventSectionCopyWith<$Res> implements $EventSectionCopyWith<$Res> {
  factory _$EventSectionCopyWith(_EventSection value, $Res Function(_EventSection) _then) = __$EventSectionCopyWithImpl;
@override @useResult
$Res call({
 String id, String eventId, String groupId, String name, int total, DateTime date, int order, List<OutingPayer> payers, List<OutingParticipant> participants, List<OutingPhoto> photos, String createdBy, DateTime? createdAt, DateTime? updatedAt, bool deleted, DateTime? deletedAt
});




}
/// @nodoc
class __$EventSectionCopyWithImpl<$Res>
    implements _$EventSectionCopyWith<$Res> {
  __$EventSectionCopyWithImpl(this._self, this._then);

  final _EventSection _self;
  final $Res Function(_EventSection) _then;

/// Create a copy of EventSection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? eventId = null,Object? groupId = null,Object? name = null,Object? total = null,Object? date = null,Object? order = null,Object? payers = null,Object? participants = null,Object? photos = null,Object? createdBy = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? deleted = null,Object? deletedAt = freezed,}) {
  return _then(_EventSection(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,payers: null == payers ? _self._payers : payers // ignore: cast_nullable_to_non_nullable
as List<OutingPayer>,participants: null == participants ? _self._participants : participants // ignore: cast_nullable_to_non_nullable
as List<OutingParticipant>,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<OutingPhoto>,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
