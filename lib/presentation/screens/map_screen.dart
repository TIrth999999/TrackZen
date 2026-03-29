import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../providers/user_provider.dart';
import '../../domain/entities/user_entity.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> with TickerProviderStateMixin {
  late final _mapController = AnimatedMapController(vsync: this);

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(allUsersProvider);

    // Automatically follow the first employee if zero were visible before
    ref.listen<AsyncValue<List<UserEntity>>>(allUsersProvider, (prev, next) {
      if (next is AsyncData<List<UserEntity>>) {
        final users = next.value.where((u) => u.latitude != null && u.longitude != null && u.isOnDuty).toList();
        if (users.isNotEmpty) {
          final prevActive = prev?.asData?.value.where((u) => u.latitude != null && u.longitude != null && u.isOnDuty).toList() ?? [];
          if (prevActive.isEmpty) {
            _mapController.animateTo(
              dest: LatLng(users.first.latitude!, users.first.longitude!),
              zoom: 15.0,
            );
          }
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Tracking Map'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: usersAsync.when(
        data: (users) {
          final activeUsers = users.where((u) => u.latitude != null && u.longitude != null && u.isOnDuty).toList();
          
          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController.mapController,
                options: MapOptions(
                  initialCenter: activeUsers.isNotEmpty
                      ? LatLng(activeUsers.first.latitude!, activeUsers.first.longitude!)
                      : const LatLng(20.5937, 78.9629), // Default to India center
                  initialZoom: 12.0,
                  interactionOptions: const InteractionOptions(flags: InteractiveFlag.all),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
                    userAgentPackageName: 'com.trackzen.app',
                  ),
                  MarkerLayer(
                    markers: activeUsers.map((user) {
                      return Marker(
                        point: LatLng(user.latitude!, user.longitude!),
                        width: 100,
                        height: 100,
                        rotate: true,
                        child: _buildLiveMarker(user),
                      );
                    }).toList(),
                  ),
                ],
              ),
              if (activeUsers.isEmpty)
                Container(
                  color: Colors.black.withOpacity(0.05),
                  child: const Center(
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text('Waiting for active employees to turn ON duty...', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, s) => Scaffold(body: Center(child: Text('Error: $e'))),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'zoom_in',
            onPressed: () => _mapController.animatedZoomIn(),
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'zoom_out',
            onPressed: () => _mapController.animatedZoomOut(),
            child: const Icon(Icons.remove),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveMarker(user) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 6)],
          ),
          child: Text(
            user.name,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ),
        Stack(
          alignment: Alignment.center,
          children: [
            _PulseCircle(color: user.isOnDuty ? Colors.green : Colors.red),
            const Icon(
              Icons.location_on,
              size: 36,
              color: Colors.redAccent,
            ),
          ],
        ),
      ],
    );
  }
}

class _PulseCircle extends StatefulWidget {
  final Color color;
  const _PulseCircle({required this.color});

  @override
  State<_PulseCircle> createState() => _PulseCircleState();
}

class _PulseCircleState extends State<_PulseCircle> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.5, end: 0.0).animate(_controller),
      child: ScaleTransition(
        scale: Tween(begin: 0.5, end: 2.0).animate(_controller),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color.withOpacity(0.5)),
        ),
      ),
    );
  }
}
