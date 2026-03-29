import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:latlong2/latlong2.dart';
import '../providers/user_provider.dart';
import '../../domain/entities/user_entity.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(allUsersProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Live Tracking Map')),
      body: usersAsync.when(
        data: (users) {
          final activeUsers = users.where((u) => u.latitude != null && u.longitude != null).toList();
          
          return FlutterMap(
            options: MapOptions(
              initialCenter: activeUsers.isNotEmpty
                  ? LatLng(activeUsers.first.latitude!, activeUsers.first.longitude!)
                  : const LatLng(0, 0),
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.trackzen.app',
              ),
              MarkerLayer(
                markers: activeUsers.map((user) {
                  return Marker(
                    point: LatLng(user.latitude!, user.longitude!),
                    width: 80,
                    height: 80,
                    child: GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${user.name} - ${user.isOnDuty ? 'On Duty' : 'Off Duty'}')),
                        );
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
                            ),
                            child: Text(
                              user.name,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Icon(
                            Icons.location_on,
                            size: 40,
                            color: user.isOnDuty ? Colors.green : Colors.red,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
