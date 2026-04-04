import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/repositories/firebase_auth_repository.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../../domain/entities/user_entity.dart';
import 'user_provider.dart';

final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  final userRepository = ref.watch(userRepositoryProvider);
  return FirebaseAuthRepository(userRepository);
});

final authStateProvider = StreamProvider<String?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = StreamProvider<UserEntity?>((ref) {
  return ref.watch(authStateProvider).when(
    data: (userId) {
      if (userId == null) return Stream.value(null);
      return ref.watch(userRepositoryProvider).streamUser(userId);
    },
    loading: () => Stream.value(null),
    error: (e, s) => Stream.error(e, s),
  );
});
