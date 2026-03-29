import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../data/repositories/geolocator_location_repository.dart';
import '../../domain/repositories/i_location_repository.dart';

final locationRepositoryProvider = Provider<ILocationRepository>((ref) {
  return GeolocatorLocationRepository();
});

final locationPermissionProvider = FutureProvider<bool>((ref) async {
  return await ref.watch(locationRepositoryProvider).checkPermissions();
});

final locationStreamProvider = StreamProvider<Position>((ref) {
  return ref.watch(locationRepositoryProvider).getLocationStream();
});
