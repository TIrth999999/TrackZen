import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/repositories/firestore_user_repository.dart';
import '../../domain/repositories/i_user_repository.dart';
import '../../domain/entities/user_entity.dart';
import 'auth_provider.dart';

final userRepositoryProvider = Provider<IUserRepository>((ref) {
  return FirestoreUserRepository();
});

/// Streams ALL users in the same organization as the current user.
/// Used by admin to see employees.
final allUsersProvider = StreamProvider<List<UserEntity>>((ref) {
  final AsyncValue<UserEntity?> userAsync = ref.watch(currentUserProvider);
  return userAsync.when(
    data: (UserEntity? user) {
      if (user?.organizationId == null) return Stream.value([]);
      return ref
          .watch(userRepositoryProvider)
          .streamUsersInOrganization(user!.organizationId!);
    },
    loading: () => Stream.value([]),
    error: (e, s) => Stream.error(e, s),
  );
});

/// Stream for a specific user (used for real-time self updates).
final userStreamProvider = StreamProvider.family<UserEntity?, String>((ref, userId) {
  return ref.watch(userRepositoryProvider).streamUser(userId);
});
