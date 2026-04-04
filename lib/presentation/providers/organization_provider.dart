import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../data/repositories/firebase_organization_repository.dart';
import '../../domain/repositories/i_organization_repository.dart';
import '../../domain/entities/organization_entity.dart';
import 'auth_provider.dart';
import 'user_provider.dart';
import '../../domain/entities/user_entity.dart';
import 'dart:math';

final organizationRepositoryProvider = Provider<IOrganizationRepository>((ref) {
  return FirebaseOrganizationRepository();
});

final organizationProvider = FutureProvider<OrganizationEntity?>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user?.organizationId == null) return null;
  return ref.read(organizationRepositoryProvider).getOrganization(user!.organizationId!);
});

class OrganizationNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref ref;
  OrganizationNotifier(this.ref) : super(const AsyncValue.data(null));

  Future<void> createOrganization(String name) async {
    state = const AsyncValue.loading();
    try {
      final user = await ref.read(currentUserProvider.future);
      if (user == null) throw Exception('User not logged in');

      final orgId = DateTime.now().millisecondsSinceEpoch.toString();
      final code = _generateCode();
      
      final org = OrganizationEntity(
        id: orgId,
        name: name,
        adminId: user.userId,
        code: code,
      );

      await ref.read(organizationRepositoryProvider).createOrganization(org);
      
      final updatedUser = user.copyWith(
        role: UserRole.admin,
        organizationId: orgId,
      );
      await ref.read(userRepositoryProvider).updateUser(updatedUser);
      ref.invalidate(currentUserProvider);
      state = const AsyncValue.data(null);
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

  Future<void> joinOrganization(String code) async {
    state = const AsyncValue.loading();
    try {
      final org = await ref.read(organizationRepositoryProvider).getOrganizationByCode(code.toUpperCase());
      if (org == null) throw Exception('Invalid organization code');

      final user = await ref.read(currentUserProvider.future);
      if (user == null) throw Exception('User not logged in');

      final updatedUser = user.copyWith(
        role: UserRole.employee,
        organizationId: org.id,
      );
      await ref.read(userRepositoryProvider).updateUser(updatedUser);
      ref.invalidate(currentUserProvider);
      state = const AsyncValue.data(null);
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

  String _generateCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(Iterable.generate(
        4, (_) => chars.codeUnitAt(random.nextInt(chars.length))));
  }
}

final organizationActionsProvider = StateNotifierProvider<OrganizationNotifier, AsyncValue<void>>((ref) {
  return OrganizationNotifier(ref);
});
