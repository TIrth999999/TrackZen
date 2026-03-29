import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../providers/auth_provider.dart';
import '../providers/tracking_provider.dart';
import '../providers/location_provider.dart';
import '../providers/event_provider.dart';
import '../providers/user_provider.dart';
import '../../domain/entities/event_entity.dart';

class MarketingUserPanel extends ConsumerStatefulWidget {
  const MarketingUserPanel({super.key});

  @override
  ConsumerState<MarketingUserPanel> createState() => _MarketingUserPanelState();
}

class _MarketingUserPanelState extends ConsumerState<MarketingUserPanel> {
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    // Prompt for location permissions immediately on login
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final hasPerm = await ref.read(locationRepositoryProvider).checkPermissions();
      if (!hasPerm) {
        await ref.read(locationRepositoryProvider).requestPermissions();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final isOnDuty = ref.watch(dutyStatusProvider);
    
    // Ensure tracking service is active when on duty
    ref.watch(trackingServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('TrackZen - User Panel'),
        actions: [
          IconButton(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.deepPurple.shade100,
                      child: const Icon(Icons.person, size: 40),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.name ?? 'Loading...',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const Text('Marketing User', style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Duty Status', style: TextStyle(fontSize: 18)),
                        Switch(
                          value: isOnDuty,
                          onChanged: (value) async {
                            final hasPermission = await ref.read(locationPermissionProvider.future);
                            if (!mounted) return;
                            if (hasPermission && user != null) {
                              ref.read(dutyStatusProvider.notifier).state = value;
                              await ref.read(userRepositoryProvider).updateDutyStatus(user.userId, value);
                              
                              // Log Event
                              final pos = await ref.read(locationRepositoryProvider).getCurrentLocation();
                              if (pos != null) {
                                // Update user location immediately!
                                await ref.read(userRepositoryProvider).updateLocation(user.userId, pos.latitude, pos.longitude);
                                
                                await ref.read(eventRepositoryProvider).logEvent(EventEntity(
                                  id: _uuid.v4(),
                                  userId: user.userId,
                                  type: value ? EventType.dutyOn : EventType.dutyOff,
                                  latitude: pos.latitude,
                                  longitude: pos.longitude,
                                  timestamp: DateTime.now(),
                                ));
                              }
                            } else if (!hasPermission) {
                              await ref.read(locationRepositoryProvider).requestPermissions();
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            if (isOnDuty)
              const Column(
                children: [
                  Icon(Icons.radar, size: 100, color: Colors.green),
                  SizedBox(height: 16),
                  Text(
                    'Tracking active',
                    style: TextStyle(fontSize: 20, color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                  Text('Your location is being shared every 10-20s'),
                ],
              )
            else
              const Column(
                children: [
                  Icon(Icons.location_off, size: 100, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Tracking paused',
                    style: TextStyle(fontSize: 20, color: Colors.grey),
                  ),
                  Text('Toggle Duty ON to start sharing location'),
                ],
              ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () async {
                final pos = await ref.read(locationRepositoryProvider).getCurrentLocation();
                if (!mounted) return;
                if (pos != null && user != null) {
                  await ref.read(userRepositoryProvider).updateLocation(user.userId, pos.latitude, pos.longitude);
                  
                  // Log Checkpoint Event
                  await ref.read(eventRepositoryProvider).logEvent(EventEntity(
                    id: _uuid.v4(),
                    userId: user.userId,
                    type: EventType.checkpoint,
                    latitude: pos.latitude,
                    longitude: pos.longitude,
                    timestamp: DateTime.now(),
                  ));

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Location shared successfully')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.my_location),
              label: const Text('Send Current Location'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
