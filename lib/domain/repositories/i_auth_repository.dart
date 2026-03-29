import '../entities/user_entity.dart';

abstract class IAuthRepository {
  Stream<String?> get authStateChanges;
  Future<UserEntity?> signIn(String email, String password);
  Future<void> signOut();
  Future<UserEntity?> getCurrentUser();
}
