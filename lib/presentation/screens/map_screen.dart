import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../providers/user_provider.dart';
import '../providers/auth_provider.dart';
import '../../domain/entities/user_entity.dart';

class MapScreen extends ConsumerWidget {
  /// When [isEmbedded] is true, the map is shown inside another scaffold
  /// (admin/employee bottom nav) so we don't show our own AppBar.
  final bool isEmbedded;

  const MapScreen({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(allUsersProvider);
    final currentUser = ref.watch(currentUserProvider).value;
    final isAdmin = currentUser?.role == UserRole.admin;

    Widget body = usersAsync.when(
      data: (users) {
        // Admin sees all employees; employee sees only themselves
        final List<UserEntity> trackableUsers = isAdmin
            ? users.where((u) => u.role != UserRole.admin).toList()
            : users.where((u) => u.userId == currentUser?.userId).toList();

        final activeUsers = trackableUsers
            .where((u) => u.latitude != null && u.longitude != null)
            .toList();

        final mapCenter = activeUsers.isNotEmpty
            ? LatLng(activeUsers.first.latitude!, activeUsers.first.longitude!)
            : const LatLng(20.5937, 78.9629); // Center of India as default

        return Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: mapCenter,
                initialZoom: activeUsers.length == 1 ? 14.0 : 5.0,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.trackzen.app',
                  maxZoom: 19,
                ),
                MarkerLayer(
                  markers: activeUsers.map((user) {
                    final isOnDuty = user.isOnDuty;
                    return Marker(
                      point: LatLng(user.latitude!, user.longitude!),
                      width: 120,
                      height: 80,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Name tag
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [
                                BoxShadow(blurRadius: 6, color: Colors.black26),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: isOnDuty ? const Color(0xFF4CAF50) : Colors.grey,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    user.name,
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF0D2137),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Pin
                          Icon(
                            Icons.location_pin,
                            size: 36,
                            color: isOnDuty ? const Color(0xFF1565C0) : Colors.red,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),

            // Legend overlay
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${activeUsers.length} on map',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: const Color(0xFF0D2137),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _LegendItem(
                      color: const Color(0xFF1565C0),
                      label: 'On Duty',
                    ),
                    const SizedBox(height: 4),
                    _LegendItem(
                      color: Colors.red,
                      label: 'Off Duty',
                    ),
                  ],
                ),
              ),
            ),

            // Empty state overlay
            if (activeUsers.isEmpty)
              Center(
                child: Container(
                  margin: const EdgeInsets.all(32),
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_searching_rounded,
                        size: 56,
                        color: Color(0xFF1565C0),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No Active Locations',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0D2137),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isAdmin
                            ? 'Team members will appear here when they enable duty status'
                            : 'Enable duty status to see your location on the map',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: Color(0xFF1565C0)),
      ),
      error: (e, s) => Center(
        child: Text('Error loading locations: $e'),
      ),
    );

    if (isEmbedded) return body;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAdmin ? 'Live Team Map' : 'My Location',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
      ),
      body: body,
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.location_pin, color: color, size: 14),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 10, color: Colors.grey[600]),
        ),
      ],
    );
  }
}
