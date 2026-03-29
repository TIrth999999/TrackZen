import 'dart:async';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:geolocator/geolocator.dart'; // Added for Position type
import 'auth_provider.dart';
import 'location_provider.dart';
import 'user_provider.dart';

final dutyStatusProvider = StateProvider<bool>((ref) => false);

final trackingServiceProvider = Provider<void>((ref) {
  final isOnDuty = ref.watch(dutyStatusProvider);
  if (!isOnDuty) return;

  // 1. Immediately push the last known location if available since stream might not emit until movement occurs
  final currentStream = ref.read(locationStreamProvider);
  currentStream.whenData((position) {
    final user = ref.read(currentUserProvider).value;
    if (user != null) {
      ref.read(userRepositoryProvider).updateLocation(user.userId, position.latitude, position.longitude);
    }
  });

  // 2. Safely listen for any future movement changes continuously without breaking Riverpod's build phase
  ref.listen<AsyncValue<Position>>(
    locationStreamProvider,
    (previous, next) {
      next.whenData((position) {
        final user = ref.read(currentUserProvider).value;
        if (user != null) {
          ref.read(userRepositoryProvider).updateLocation(user.userId, position.latitude, position.longitude);
        }
      });
    },
    fireImmediately: true,
  );
});
