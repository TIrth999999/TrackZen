import 'dart:async';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'auth_provider.dart';
import 'location_provider.dart';
import 'user_provider.dart';

final dutyStatusProvider = StateProvider<bool>((ref) => false);

final trackingServiceProvider = Provider<void>((ref) {
  final isOnDuty = ref.watch(dutyStatusProvider);
  final userAsync = ref.watch(currentUserProvider);
  final locationStream = ref.watch(locationStreamProvider);
  final userRepository = ref.watch(userRepositoryProvider);

  if (!isOnDuty) return;

  userAsync.whenData((user) {
    if (user == null) return;

    locationStream.whenData((position) {
      // Update Firestore every 10-20 seconds (handled by stream throttle or manual logic)
      // Here we just update whenever the stream emits (filtered by distance in repository)
      userRepository.updateLocation(user.userId, position.latitude, position.longitude);
    });
  });
});
