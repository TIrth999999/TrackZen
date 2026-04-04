import '../entities/user_entity.dart';

abstract class IUserRepository {
  Future<UserEntity?> getUser(String userId);
  Future<void> updateUser(UserEntity user);
  Stream<UserEntity?> streamUser(String userId);
  Stream<List<UserEntity>> streamAllUsers();
  Stream<List<UserEntity>> streamUsersInOrganization(String organizationId);
  Future<void> updateLocation(String userId, double lat, double lng);
  Future<void> updateDutyStatus(String userId, bool isOnDuty);
}
