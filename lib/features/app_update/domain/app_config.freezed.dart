// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppConfig {

/// Oldest build allowed to run; anything lower is blocked.
 int get minBuild;/// Newest build published; anything lower is only invited to update.
 int get latestBuild;/// Version shown to the user ("1.1.0"). Display only.
 String get latestVersion;/// Where to download the update. Without it the screen asks the user
/// to request the new APK.
 String? get updateUrl;/// Extra text shown under the update message.
 String? get message;
/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppConfigCopyWith<AppConfig> get copyWith => _$AppConfigCopyWithImpl<AppConfig>(this as AppConfig, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppConfig&&(identical(other.minBuild, _this.minBuild) || other.minBuild == _this.minBuild)&&(identical(other.latestBuild, _this.latestBuild) || other.latestBuild == _this.latestBuild)&&(identical(other.latestVersion, _this.latestVersion) || other.latestVersion == _this.latestVersion)&&(identical(other.updateUrl, _this.updateUrl) || other.updateUrl == _this.updateUrl)&&(identical(other.message, _this.message) || other.message == _this.message));
}


@override
int get hashCode {
  final _this = this as AppConfig;
  return Object.hash(runtimeType,_this.minBuild,_this.latestBuild,_this.latestVersion,_this.updateUrl,_this.message);
}

@override
String toString() {
  final _this = this as AppConfig;
  return 'AppConfig(minBuild: ${_this.minBuild}, latestBuild: ${_this.latestBuild}, latestVersion: ${_this.latestVersion}, updateUrl: ${_this.updateUrl}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $AppConfigCopyWith<$Res>  {
  factory $AppConfigCopyWith(AppConfig value, $Res Function(AppConfig) _then) = _$AppConfigCopyWithImpl;
@useResult
$Res call({
 int minBuild, int latestBuild, String latestVersion, String? updateUrl, String? message
});




}
/// @nodoc
class _$AppConfigCopyWithImpl<$Res>
    implements $AppConfigCopyWith<$Res> {
  _$AppConfigCopyWithImpl(this._self, this._then);

  final AppConfig _self;
  final $Res Function(AppConfig) _then;

/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minBuild = null,Object? latestBuild = null,Object? latestVersion = null,Object? updateUrl = freezed,Object? message = freezed,}) {
  return _then(AppConfig(
minBuild: null == minBuild ? _self.minBuild : minBuild // ignore: cast_nullable_to_non_nullable
as int,latestBuild: null == latestBuild ? _self.latestBuild : latestBuild // ignore: cast_nullable_to_non_nullable
as int,latestVersion: null == latestVersion ? _self.latestVersion : latestVersion // ignore: cast_nullable_to_non_nullable
as String,updateUrl: freezed == updateUrl ? _self.updateUrl : updateUrl // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppConfig].
extension AppConfigPatterns on AppConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppConfig value)  $default,){
final _that = this;
switch (_that) {
case _AppConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppConfig value)?  $default,){
final _that = this;
switch (_that) {
case _AppConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int minBuild,  int latestBuild,  String latestVersion,  String? updateUrl,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppConfig() when $default != null:
return $default(_that.minBuild,_that.latestBuild,_that.latestVersion,_that.updateUrl,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int minBuild,  int latestBuild,  String latestVersion,  String? updateUrl,  String? message)  $default,) {final _that = this;
switch (_that) {
case _AppConfig():
return $default(_that.minBuild,_that.latestBuild,_that.latestVersion,_that.updateUrl,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int minBuild,  int latestBuild,  String latestVersion,  String? updateUrl,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _AppConfig() when $default != null:
return $default(_that.minBuild,_that.latestBuild,_that.latestVersion,_that.updateUrl,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _AppConfig implements AppConfig {
  const _AppConfig({required this.minBuild, required this.latestBuild, this.latestVersion = '', this.updateUrl, this.message});
  

/// Oldest build allowed to run; anything lower is blocked.
@override final  int minBuild;
/// Newest build published; anything lower is only invited to update.
@override final  int latestBuild;
/// Version shown to the user ("1.1.0"). Display only.
@override@JsonKey() final  String latestVersion;
/// Where to download the update. Without it the screen asks the user
/// to request the new APK.
@override final  String? updateUrl;
/// Extra text shown under the update message.
@override final  String? message;

/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppConfigCopyWith<_AppConfig> get copyWith => __$AppConfigCopyWithImpl<_AppConfig>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppConfig&&(identical(other.minBuild, minBuild) || other.minBuild == minBuild)&&(identical(other.latestBuild, latestBuild) || other.latestBuild == latestBuild)&&(identical(other.latestVersion, latestVersion) || other.latestVersion == latestVersion)&&(identical(other.updateUrl, updateUrl) || other.updateUrl == updateUrl)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,minBuild,latestBuild,latestVersion,updateUrl,message);
}

@override
String toString() {
    return 'AppConfig(minBuild: $minBuild, latestBuild: $latestBuild, latestVersion: $latestVersion, updateUrl: $updateUrl, message: $message)';
}


}

/// @nodoc
abstract mixin class _$AppConfigCopyWith<$Res> implements $AppConfigCopyWith<$Res> {
  factory _$AppConfigCopyWith(_AppConfig value, $Res Function(_AppConfig) _then) = __$AppConfigCopyWithImpl;
@override @useResult
$Res call({
 int minBuild, int latestBuild, String latestVersion, String? updateUrl, String? message
});




}
/// @nodoc
class __$AppConfigCopyWithImpl<$Res>
    implements _$AppConfigCopyWith<$Res> {
  __$AppConfigCopyWithImpl(this._self, this._then);

  final _AppConfig _self;
  final $Res Function(_AppConfig) _then;

/// Create a copy of AppConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? minBuild = null,Object? latestBuild = null,Object? latestVersion = null,Object? updateUrl = freezed,Object? message = freezed,}) {
  return _then(_AppConfig(
minBuild: null == minBuild ? _self.minBuild : minBuild // ignore: cast_nullable_to_non_nullable
as int,latestBuild: null == latestBuild ? _self.latestBuild : latestBuild // ignore: cast_nullable_to_non_nullable
as int,latestVersion: null == latestVersion ? _self.latestVersion : latestVersion // ignore: cast_nullable_to_non_nullable
as String,updateUrl: freezed == updateUrl ? _self.updateUrl : updateUrl // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
