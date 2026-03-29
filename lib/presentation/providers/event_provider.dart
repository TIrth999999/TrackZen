import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/repositories/firestore_event_repository.dart';
import '../../domain/repositories/i_event_repository.dart';
import '../../domain/entities/event_entity.dart';

final eventRepositoryProvider = Provider<IEventRepository>((ref) {
  return FirestoreEventRepository();
});

final eventStreamProvider = StreamProvider.family<List<EventEntity>, String>((ref, userId) {
  return ref.watch(eventRepositoryProvider).streamEvents(userId);
});
