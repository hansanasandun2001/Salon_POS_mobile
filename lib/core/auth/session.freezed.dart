// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Session {

 UserRole get role; Map<String, bool> get permissions; String get userId; String get userName; String get userEmail;/// Raw backend role text (e.g. 'salon_manager'), for display only.
 String get roleName; String get businessId; String get businessName;/// POS type key, e.g. 'salon'. Picks the PosModule.
 String get posType;
/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionCopyWith<Session> get copyWith => _$SessionCopyWithImpl<Session>(this as Session, _$identity);

  /// Serializes this Session to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Session;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Session&&(identical(other.role, _this.role) || other.role == _this.role)&&const DeepCollectionEquality().equals(other.permissions, _this.permissions)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.userName, _this.userName) || other.userName == _this.userName)&&(identical(other.userEmail, _this.userEmail) || other.userEmail == _this.userEmail)&&(identical(other.roleName, _this.roleName) || other.roleName == _this.roleName)&&(identical(other.businessId, _this.businessId) || other.businessId == _this.businessId)&&(identical(other.businessName, _this.businessName) || other.businessName == _this.businessName)&&(identical(other.posType, _this.posType) || other.posType == _this.posType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Session;
  return Object.hash(runtimeType,_this.role,const DeepCollectionEquality().hash(_this.permissions),_this.userId,_this.userName,_this.userEmail,_this.roleName,_this.businessId,_this.businessName,_this.posType);
}

@override
String toString() {
  final _this = this as Session;
  return 'Session(role: ${_this.role}, permissions: ${_this.permissions}, userId: ${_this.userId}, userName: ${_this.userName}, userEmail: ${_this.userEmail}, roleName: ${_this.roleName}, businessId: ${_this.businessId}, businessName: ${_this.businessName}, posType: ${_this.posType})';
}


}

/// @nodoc
abstract mixin class $SessionCopyWith<$Res>  {
  factory $SessionCopyWith(Session value, $Res Function(Session) _then) = _$SessionCopyWithImpl;
@useResult
$Res call({
 UserRole role, Map<String, bool> permissions, String userId, String userName, String userEmail, String roleName, String businessId, String businessName, String posType
});




}
/// @nodoc
class _$SessionCopyWithImpl<$Res>
    implements $SessionCopyWith<$Res> {
  _$SessionCopyWithImpl(this._self, this._then);

  final Session _self;
  final $Res Function(Session) _then;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? permissions = null,Object? userId = null,Object? userName = null,Object? userEmail = null,Object? roleName = null,Object? businessId = null,Object? businessName = null,Object? posType = null,}) {
  return _then(Session(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserRole,permissions: null == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,userName: null == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String,userEmail: null == userEmail ? _self.userEmail : userEmail // ignore: cast_nullable_to_non_nullable
as String,roleName: null == roleName ? _self.roleName : roleName // ignore: cast_nullable_to_non_nullable
as String,businessId: null == businessId ? _self.businessId : businessId // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,posType: null == posType ? _self.posType : posType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Session].
extension SessionPatterns on Session {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Session value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Session() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Session value)  $default,){
final _that = this;
switch (_that) {
case _Session():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Session value)?  $default,){
final _that = this;
switch (_that) {
case _Session() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UserRole role,  Map<String, bool> permissions,  String userId,  String userName,  String userEmail,  String roleName,  String businessId,  String businessName,  String posType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Session() when $default != null:
return $default(_that.role,_that.permissions,_that.userId,_that.userName,_that.userEmail,_that.roleName,_that.businessId,_that.businessName,_that.posType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UserRole role,  Map<String, bool> permissions,  String userId,  String userName,  String userEmail,  String roleName,  String businessId,  String businessName,  String posType)  $default,) {final _that = this;
switch (_that) {
case _Session():
return $default(_that.role,_that.permissions,_that.userId,_that.userName,_that.userEmail,_that.roleName,_that.businessId,_that.businessName,_that.posType);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UserRole role,  Map<String, bool> permissions,  String userId,  String userName,  String userEmail,  String roleName,  String businessId,  String businessName,  String posType)?  $default,) {final _that = this;
switch (_that) {
case _Session() when $default != null:
return $default(_that.role,_that.permissions,_that.userId,_that.userName,_that.userEmail,_that.roleName,_that.businessId,_that.businessName,_that.posType);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _Session extends Session {
  const _Session({required this.role,  Map<String, bool> permissions = const <String, bool>{}, this.userId = '', this.userName = '', this.userEmail = '', this.roleName = '', this.businessId = '', this.businessName = '', this.posType = 'salon'}): _permissions = permissions,super._();
  factory _Session.fromJson(Map<String, dynamic> json) => _$SessionFromJson(json);

@override final  UserRole role;
 final  Map<String, bool> _permissions;
@override@JsonKey() Map<String, bool> get permissions {
  if (_permissions is EqualUnmodifiableMapView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_permissions);
}

@override@JsonKey() final  String userId;
@override@JsonKey() final  String userName;
@override@JsonKey() final  String userEmail;
/// Raw backend role text (e.g. 'salon_manager'), for display only.
@override@JsonKey() final  String roleName;
@override@JsonKey() final  String businessId;
@override@JsonKey() final  String businessName;
/// POS type key, e.g. 'salon'. Picks the PosModule.
@override@JsonKey() final  String posType;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionCopyWith<_Session> get copyWith => __$SessionCopyWithImpl<_Session>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SessionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Session&&(identical(other.role, role) || other.role == role)&&const DeepCollectionEquality().equals(other.permissions, _permissions)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.userEmail, userEmail) || other.userEmail == userEmail)&&(identical(other.roleName, roleName) || other.roleName == roleName)&&(identical(other.businessId, businessId) || other.businessId == businessId)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.posType, posType) || other.posType == posType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,const DeepCollectionEquality().hash(_permissions),userId,userName,userEmail,roleName,businessId,businessName,posType);
}

@override
String toString() {
    return 'Session(role: $role, permissions: $permissions, userId: $userId, userName: $userName, userEmail: $userEmail, roleName: $roleName, businessId: $businessId, businessName: $businessName, posType: $posType)';
}


}

/// @nodoc
abstract mixin class _$SessionCopyWith<$Res> implements $SessionCopyWith<$Res> {
  factory _$SessionCopyWith(_Session value, $Res Function(_Session) _then) = __$SessionCopyWithImpl;
@override @useResult
$Res call({
 UserRole role, Map<String, bool> permissions, String userId, String userName, String userEmail, String roleName, String businessId, String businessName, String posType
});




}
/// @nodoc
class __$SessionCopyWithImpl<$Res>
    implements _$SessionCopyWith<$Res> {
  __$SessionCopyWithImpl(this._self, this._then);

  final _Session _self;
  final $Res Function(_Session) _then;

/// Create a copy of Session
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? permissions = null,Object? userId = null,Object? userName = null,Object? userEmail = null,Object? roleName = null,Object? businessId = null,Object? businessName = null,Object? posType = null,}) {
  return _then(_Session(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as UserRole,permissions: null == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,userName: null == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String,userEmail: null == userEmail ? _self.userEmail : userEmail // ignore: cast_nullable_to_non_nullable
as String,roleName: null == roleName ? _self.roleName : roleName // ignore: cast_nullable_to_non_nullable
as String,businessId: null == businessId ? _self.businessId : businessId // ignore: cast_nullable_to_non_nullable
as String,businessName: null == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String,posType: null == posType ? _self.posType : posType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
