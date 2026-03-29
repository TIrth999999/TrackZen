import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/utils/timestamp_converter.dart';

part 'user_entity.freezed.dart';
part 'user_entity.g.dart';

enum UserRole { admin, marketing }

@freezed
class UserEntity with _$UserEntity {
  const factory UserEntity({
    required String userId,
    required String name,
    required UserRole role,
    @Default(false) bool isOnDuty,
    double? latitude,
    double? longitude,
    @TimestampNullableConverter() DateTime? lastUpdated,
  }) = _UserEntity;

  factory UserEntity.fromJson(Map<String, dynamic> json) =>
      _$UserEntityFromJson(json);
}
