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
  Future<UserEntity?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        var userEnt = await _userRepository.getUser(credential.user!.uid);
        if (userEnt == null) {
          // Auto-create missing Firestore Document if not present!
          userEnt = UserEntity(
            userId: credential.user!.uid,
            name: email.split('@')[0],
            role: email.contains('admin') ? UserRole.admin : UserRole.marketing,
          );
          await _userRepository.updateUser(userEnt);
        }
        return userEnt;
      }
    } catch (e) {
      // Handle login error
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
      var userEnt = await _userRepository.getUser(user.uid);
      if (userEnt == null) {
        // Auto-create missing Firestore Document for persistent sessions
        userEnt = UserEntity(
          userId: user.uid,
          name: user.email?.split('@')[0] ?? 'User',
          role: (user.email ?? '').contains('admin') ? UserRole.admin : UserRole.marketing,
        );
        await _userRepository.updateUser(userEnt);
      }
      return userEnt;
    }
    return null;
  }
}
