import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/repositories/firestore_user_repository.dart';
import '../../domain/repositories/i_user_repository.dart';
import '../../domain/entities/user_entity.dart';

final userRepositoryProvider = Provider<IUserRepository>((ref) {
  return FirestoreUserRepository();
});

final allUsersProvider = StreamProvider<List<UserEntity>>((ref) {
  return ref.watch(userRepositoryProvider).streamAllUsers();
});

final userStreamProvider = StreamProvider.family<UserEntity?, String>((ref, userId) {
  return ref.watch(userRepositoryProvider).streamUser(userId);
});
