import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/utils/timestamp_converter.dart';

part 'event_entity.freezed.dart';
part 'event_entity.g.dart';

enum EventType {
  @JsonValue('DUTY_ON')
  dutyOn,
  @JsonValue('DUTY_OFF')
  dutyOff,
  @JsonValue('CHECKPOINT')
  checkpoint,
}

@freezed
class EventEntity with _$EventEntity {
  const factory EventEntity({
    required String id,
    required String userId,
    required EventType type,
    required double latitude,
    required double longitude,
    @TimestampConverter() required DateTime timestamp,
  }) = _EventEntity;

  factory EventEntity.fromJson(Map<String, dynamic> json) =>
      _$EventEntityFromJson(json);
}
