import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../../domain/entities/user_entity.dart';
import 'map_screen.dart';

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(allUsersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MapScreen()),
            ),
            icon: const Icon(Icons.map),
          ),
          IconButton(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: usersAsync.when(
        data: (users) {
          final marketingUsers = users.where((u) => u.role == UserRole.marketing).toList();
          return ListView.builder(
            itemCount: marketingUsers.length,
            itemBuilder: (context, index) {
              final user = marketingUsers[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: user.isOnDuty ? Colors.green : Colors.grey,
                  child: const Icon(Icons.person, color: Colors.white),
                ),
                title: Text(user.name),
                subtitle: Text(user.isOnDuty ? 'On Duty' : 'Off Duty'),
                trailing: Text(
                  user.lastUpdated != null
                      ? 'Last seen: ${user.lastUpdated!.hour}:${user.lastUpdated!.minute}'
                      : 'Never seen',
                  style: const TextStyle(fontSize: 12),
                ),
                onTap: () {
                  // Show details or focus on map
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
