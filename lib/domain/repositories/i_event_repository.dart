import '../entities/event_entity.dart';

abstract class IEventRepository {
  Future<void> logEvent(EventEntity event);
  Stream<List<EventEntity>> streamEvents(String userId);
}
