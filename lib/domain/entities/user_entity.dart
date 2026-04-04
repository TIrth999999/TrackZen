import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/utils/timestamp_converter.dart';

part 'user_entity.freezed.dart';
part 'user_entity.g.dart';

enum UserRole { admin, employee, marketing }

@freezed
class UserEntity with _$UserEntity {
  const factory UserEntity({
    required String userId,
    required String name,
    required String email,
    @Default(UserRole.employee) UserRole role,
    String? organizationId,
    @Default(false) bool isOnDuty,
    double? latitude,
    double? longitude,
    @TimestampNullableConverter() DateTime? lastUpdated,
  }) = _UserEntity;

  factory UserEntity.fromJson(Map<String, dynamic> json) => _$UserEntityFromJson(json);
}
