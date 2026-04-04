import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../../domain/repositories/i_user_repository.dart';

class FirebaseAuthRepository implements IAuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final IUserRepository _userRepository;

  FirebaseAuthRepository(this._userRepository);

  @override
  Stream<String?> get authStateChanges => _auth.authStateChanges().map((user) => user?.uid);

  @override
  Future<UserEntity?> signUp(String email, String password, String name) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        final userEnt = UserEntity(
          userId: credential.user!.uid,
          name: name,
          email: email,
          role: UserRole.employee, // Default role, will be updated if they create an org
        );
        await _userRepository.updateUser(userEnt);
        return userEnt;
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  @override
  Future<UserEntity?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        return await _userRepository.getUser(credential.user!.uid);
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user != null) {
      return await _userRepository.getUser(user.uid);
    }
    return null;
  }
}
