// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserEntityImpl _$$UserEntityImplFromJson(Map<String, dynamic> json) =>
    _$UserEntityImpl(
      userId: json['userId'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: $enumDecodeNullable(_$UserRoleEnumMap, json['role']) ??
          UserRole.employee,
      organizationId: json['organizationId'] as String?,
      isOnDuty: json['isOnDuty'] as bool? ?? false,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      lastUpdated:
          const TimestampNullableConverter().fromJson(json['lastUpdated']),
    );

Map<String, dynamic> _$$UserEntityImplToJson(_$UserEntityImpl instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'name': instance.name,
      'email': instance.email,
      'role': _$UserRoleEnumMap[instance.role]!,
      'organizationId': instance.organizationId,
      'isOnDuty': instance.isOnDuty,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'lastUpdated':
          const TimestampNullableConverter().toJson(instance.lastUpdated),
    };

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.employee: 'employee',
  UserRole.marketing: 'marketing',
};
