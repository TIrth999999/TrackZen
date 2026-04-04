// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'organization_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

OrganizationEntity _$OrganizationEntityFromJson(Map<String, dynamic> json) {
  return _OrganizationEntity.fromJson(json);
}

/// @nodoc
mixin _$OrganizationEntity {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get adminId => throw _privateConstructorUsedError;
  String get code => throw _privateConstructorUsedError;

  /// Serializes this OrganizationEntity to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of OrganizationEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $OrganizationEntityCopyWith<OrganizationEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrganizationEntityCopyWith<$Res> {
  factory $OrganizationEntityCopyWith(
          OrganizationEntity value, $Res Function(OrganizationEntity) then) =
      _$OrganizationEntityCopyWithImpl<$Res, OrganizationEntity>;
  @useResult
  $Res call({String id, String name, String adminId, String code});
}

/// @nodoc
class _$OrganizationEntityCopyWithImpl<$Res, $Val extends OrganizationEntity>
    implements $OrganizationEntityCopyWith<$Res> {
  _$OrganizationEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of OrganizationEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? adminId = null,
    Object? code = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      adminId: null == adminId
          ? _value.adminId
          : adminId // ignore: cast_nullable_to_non_nullable
              as String,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$OrganizationEntityImplCopyWith<$Res>
    implements $OrganizationEntityCopyWith<$Res> {
  factory _$$OrganizationEntityImplCopyWith(_$OrganizationEntityImpl value,
          $Res Function(_$OrganizationEntityImpl) then) =
      __$$OrganizationEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, String name, String adminId, String code});
}

/// @nodoc
class __$$OrganizationEntityImplCopyWithImpl<$Res>
    extends _$OrganizationEntityCopyWithImpl<$Res, _$OrganizationEntityImpl>
    implements _$$OrganizationEntityImplCopyWith<$Res> {
  __$$OrganizationEntityImplCopyWithImpl(_$OrganizationEntityImpl _value,
      $Res Function(_$OrganizationEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of OrganizationEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? adminId = null,
    Object? code = null,
  }) {
    return _then(_$OrganizationEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      adminId: null == adminId
          ? _value.adminId
          : adminId // ignore: cast_nullable_to_non_nullable
              as String,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$OrganizationEntityImpl implements _OrganizationEntity {
  const _$OrganizationEntityImpl(
      {required this.id,
      required this.name,
      required this.adminId,
      required this.code});

  factory _$OrganizationEntityImpl.fromJson(Map<String, dynamic> json) =>
      _$$OrganizationEntityImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String adminId;
  @override
  final String code;

  @override
  String toString() {
    return 'OrganizationEntity(id: $id, name: $name, adminId: $adminId, code: $code)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrganizationEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.adminId, adminId) || other.adminId == adminId) &&
            (identical(other.code, code) || other.code == code));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, adminId, code);

  /// Create a copy of OrganizationEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$OrganizationEntityImplCopyWith<_$OrganizationEntityImpl> get copyWith =>
      __$$OrganizationEntityImplCopyWithImpl<_$OrganizationEntityImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$OrganizationEntityImplToJson(
      this,
    );
  }
}

abstract class _OrganizationEntity implements OrganizationEntity {
  const factory _OrganizationEntity(
      {required final String id,
      required final String name,
      required final String adminId,
      required final String code}) = _$OrganizationEntityImpl;

  factory _OrganizationEntity.fromJson(Map<String, dynamic> json) =
      _$OrganizationEntityImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get adminId;
  @override
  String get code;

  /// Create a copy of OrganizationEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$OrganizationEntityImplCopyWith<_$OrganizationEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
