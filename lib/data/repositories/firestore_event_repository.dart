import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/repositories/i_event_repository.dart';

class FirestoreEventRepository implements IEventRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _events => _firestore.collection('events');

  @override
  Future<void> logEvent(EventEntity event) async {
    await _events.add({
      ...event.toJson(),
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  Stream<List<EventEntity>> streamEvents(String userId) {
    return _events
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => EventEntity.fromJson(doc.data()))
          .toList();
    });
  }
}
