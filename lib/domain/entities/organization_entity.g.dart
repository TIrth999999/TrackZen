// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'organization_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$OrganizationEntityImpl _$$OrganizationEntityImplFromJson(
        Map<String, dynamic> json) =>
    _$OrganizationEntityImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      adminId: json['adminId'] as String,
      code: json['code'] as String,
    );

Map<String, dynamic> _$$OrganizationEntityImplToJson(
        _$OrganizationEntityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'adminId': instance.adminId,
      'code': instance.code,
    };
