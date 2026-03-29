import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/repositories/firebase_auth_repository.dart';
import '../../domain/repositories/i_auth_repository.dart';
import 'user_provider.dart';

final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  final userRepository = ref.watch(userRepositoryProvider);
  return FirebaseAuthRepository(userRepository);
});

final authStateProvider = StreamProvider<String?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = FutureProvider((ref) async {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (userId) async {
      if (userId == null) return null;
      return await ref.watch(authRepositoryProvider).getCurrentUser();
    },
    loading: () => null,
    error: (_, __) => null,
  );
});
