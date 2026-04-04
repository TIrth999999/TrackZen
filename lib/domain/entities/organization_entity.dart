import 'package:freezed_annotation/freezed_annotation.dart';

part 'organization_entity.freezed.dart';
part 'organization_entity.g.dart';

@freezed
class OrganizationEntity with _$OrganizationEntity {
  const factory OrganizationEntity({
    required String id,
    required String name,
    required String adminId,
    required String code,
  }) = _OrganizationEntity;

  factory OrganizationEntity.fromJson(Map<String, dynamic> json) =>
      _$OrganizationEntityFromJson(json);
}
