import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/i_user_repository.dart';

class FirestoreUserRepository implements IUserRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  CollectionReference<Map<String, dynamic>> get _users => _firestore.collection('users');

  @override
  Future<UserEntity?> getUser(String userId) async {
    final doc = await _users.doc(userId).get();
    if (doc.exists) {
      return UserEntity.fromJson(doc.data()!);
    }
    return null;
  }

  @override
  Future<void> updateUser(UserEntity user) async {
    await _users.doc(user.userId).set(user.toJson(), SetOptions(merge: true));
  }

  @override
  Stream<UserEntity?> streamUser(String userId) {
    return _users.doc(userId).snapshots().map((doc) {
      if (doc.exists) {
        return UserEntity.fromJson(doc.data()!);
      }
      return null;
    });
  }

  @override
  Stream<List<UserEntity>> streamAllUsers() {
    return _users.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserEntity.fromJson(doc.data()))
          .toList();
    });
  }

  @override
  Stream<List<UserEntity>> streamUsersInOrganization(String organizationId) {
    return _users
        .where('organizationId', isEqualTo: organizationId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => UserEntity.fromJson(doc.data()))
          .toList();
    });
  }

  @override
  Future<void> updateLocation(String userId, double lat, double lng) async {
    await _users.doc(userId).update({
      'latitude': lat,
      'longitude': lng,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateDutyStatus(String userId, bool isOnDuty) async {
    await _users.doc(userId).update({
      'isOnDuty': isOnDuty,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }
}
