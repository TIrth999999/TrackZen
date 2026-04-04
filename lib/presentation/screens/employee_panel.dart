import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../providers/auth_provider.dart';
import '../providers/tracking_provider.dart';
import '../providers/location_provider.dart';
import '../providers/event_provider.dart';
import '../providers/user_provider.dart';
import '../providers/organization_provider.dart';
import '../../domain/entities/event_entity.dart';
import 'map_screen.dart';

class EmployeePanel extends ConsumerStatefulWidget {
  const EmployeePanel({super.key});

  @override
  ConsumerState<EmployeePanel> createState() => _EmployeePanelState();
}

class _EmployeePanelState extends ConsumerState<EmployeePanel>
    with SingleTickerProviderStateMixin {
  final _uuid = const Uuid();
  int _selectedIndex = 0;
  late final AnimationController _radarController;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final hasPerm = await ref.read(locationRepositoryProvider).checkPermissions();
      if (!hasPerm && mounted) {
        await ref.read(locationRepositoryProvider).requestPermissions();
      }
    });
  }

  @override
  void dispose() {
    _radarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    final orgAsync = ref.watch(organizationProvider);
    ref.watch(trackingServiceProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      drawer: _buildDrawer(context, ref, orgAsync, user?.name ?? ''),
      body: _selectedIndex == 0
          ? _HomeBody(
              user: user,
              orgAsync: orgAsync,
              radarController: _radarController,
              uuid: _uuid,
              ref: ref,
              context: context,
            )
          : const MapScreen(isEmbedded: true),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                _BottomNavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  isSelected: _selectedIndex == 0,
                  onTap: () => setState(() => _selectedIndex = 0),
                ),
                _BottomNavItem(
                  icon: Icons.map_rounded,
                  label: 'My Location',
                  isSelected: _selectedIndex == 1,
                  onTap: () => setState(() => _selectedIndex = 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<dynamic> orgAsync,
    String userName,
  ) {
    final isOnDuty = ref.watch(dutyStatusProvider);

    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 24,
              bottom: 24,
              left: 20,
              right: 20,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D2137), Color(0xFF1565C0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Center(
                    child: Text(
                      userName.isNotEmpty ? userName[0].toUpperCase() : '?',
                      style: GoogleFonts.inter(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  userName,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOnDuty
                        ? const Color(0xFF4CAF50).withOpacity(0.3)
                        : Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isOnDuty ? const Color(0xFF81C784) : Colors.white60,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isOnDuty ? 'On Duty' : 'Off Duty',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                orgAsync.when(
                  data: (org) => org != null
                      ? _OrgCodeTile(orgName: org.name, code: org.code)
                      : const SizedBox.shrink(),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _DrawerItem(
            icon: Icons.home_rounded,
            label: 'Home',
            onTap: () {
              setState(() => _selectedIndex = 0);
              Navigator.pop(context);
            },
          ),
          _DrawerItem(
            icon: Icons.map_rounded,
            label: 'My Location',
            onTap: () {
              setState(() => _selectedIndex = 1);
              Navigator.pop(context);
            },
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          const Spacer(),
          const Divider(height: 1, indent: 16, endIndent: 16),
          _DrawerItem(
            icon: Icons.logout_rounded,
            label: 'Logout',
            iconColor: Colors.red,
            labelColor: Colors.red,
            onTap: () => ref.read(authRepositoryProvider).signOut(),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _HomeBody extends StatefulWidget {
  final dynamic user;
  final AsyncValue<dynamic> orgAsync;
  final AnimationController radarController;
  final Uuid uuid;
  final WidgetRef ref;
  final BuildContext context;

  const _HomeBody({
    required this.user,
    required this.orgAsync,
    required this.radarController,
    required this.uuid,
    required this.ref,
    required this.context,
  });

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> {
  bool _isCheckpointLoading = false;

  @override
  Widget build(BuildContext context) {
    final isOnDuty = widget.ref.watch(dutyStatusProvider);

    return CustomScrollView(
      slivers: [
        // AppBar
        SliverAppBar(
          pinned: true,
          backgroundColor: Colors.white,
          leading: Builder(
            builder: (ctx) => IconButton(
              onPressed: () => Scaffold.of(ctx).openDrawer(),
              icon: const Icon(Icons.menu_rounded, color: Color(0xFF0D2137)),
            ),
          ),
          title: Text(
            'Employee Panel',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: const Color(0xFF0D2137),
            ),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isOnDuty
                    ? const Color(0xFF4CAF50).withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isOnDuty ? const Color(0xFF4CAF50) : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isOnDuty ? 'Live' : 'Idle',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isOnDuty ? const Color(0xFF2E7D32) : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // Profile hero card
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF1E88E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1565C0).withOpacity(0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      widget.user?.name?.isNotEmpty == true
                          ? widget.user!.name[0].toUpperCase()
                          : '?',
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.user?.name ?? 'Loading...',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      widget.orgAsync.when(
                        data: (org) => Text(
                          org?.name ?? 'No Organization',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: Colors.white70,
                          ),
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Duty toggle card
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isOnDuty
                    ? const Color(0xFF4CAF50).withOpacity(0.3)
                    : const Color(0xFFE8EDFB),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isOnDuty
                        ? const Color(0xFF4CAF50).withOpacity(0.12)
                        : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isOnDuty ? Icons.location_on_rounded : Icons.location_off_rounded,
                    color: isOnDuty ? const Color(0xFF4CAF50) : Colors.grey,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Duty Status',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: const Color(0xFF0D2137),
                        ),
                      ),
                      Text(
                        isOnDuty
                            ? 'Location sharing is active'
                            : 'Tap to start sharing location',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: isOnDuty ? const Color(0xFF2E7D32) : Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: isOnDuty,
                  activeColor: const Color(0xFF4CAF50),
                  onChanged: (value) async {
                    final hasPermission =
                        await widget.ref.read(locationPermissionProvider.future);
                    if (!mounted) return;
                    if (hasPermission && widget.user != null) {
                      widget.ref.read(dutyStatusProvider.notifier).state = value;
                      await widget.ref
                          .read(userRepositoryProvider)
                          .updateDutyStatus(widget.user!.userId, value);

                      final pos = await widget.ref
                          .read(locationRepositoryProvider)
                          .getCurrentLocation();
                      if (pos != null) {
                        await widget.ref
                            .read(userRepositoryProvider)
                            .updateLocation(widget.user!.userId, pos.latitude, pos.longitude);
                        await widget.ref.read(eventRepositoryProvider).logEvent(EventEntity(
                              id: widget.uuid.v4(),
                              userId: widget.user!.userId,
                              type: value ? EventType.dutyOn : EventType.dutyOff,
                              latitude: pos.latitude,
                              longitude: pos.longitude,
                              timestamp: DateTime.now(),
                            ));
                      }
                    } else if (!hasPermission) {
                      await widget.ref
                          .read(locationRepositoryProvider)
                          .requestPermissions();
                    }
                  },
                ),
              ],
            ),
          ),
        ),

        // Radar animation / tracking status
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: isOnDuty
                ? Column(
                    children: [
                      _RadarAnimation(controller: widget.radarController),
                      const SizedBox(height: 16),
                      Text(
                        'Live Tracking Active',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1565C0),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your location is being shared with your admin in real-time',
                        style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[500]),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Icon(
                        Icons.location_off_rounded,
                        size: 80,
                        color: Colors.grey[200],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Tracking Paused',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey[400],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Enable duty status to start sharing your location',
                        style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[400]),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
          ),
        ),

        // Checkpoint button
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF1E88E5)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1565C0).withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: _isCheckpointLoading
                    ? null
                    : () async {
                        setState(() => _isCheckpointLoading = true);
                        try {
                          final pos = await widget.ref
                              .read(locationRepositoryProvider)
                              .getCurrentLocation();
                          if (!mounted) return;
                          if (pos != null && widget.user != null) {
                            await widget.ref
                                .read(userRepositoryProvider)
                                .updateLocation(
                                    widget.user!.userId, pos.latitude, pos.longitude);
                            await widget.ref
                                .read(eventRepositoryProvider)
                                .logEvent(EventEntity(
                                  id: widget.uuid.v4(),
                                  userId: widget.user!.userId,
                                  type: EventType.checkpoint,
                                  latitude: pos.latitude,
                                  longitude: pos.longitude,
                                  timestamp: DateTime.now(),
                                ));
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Row(
                                    children: [
                                      Icon(Icons.check_circle_outline_rounded,
                                          color: Colors.white, size: 18),
                                      SizedBox(width: 8),
                                      Text('Checkpoint sent successfully!'),
                                    ],
                                  ),
                                  backgroundColor: const Color(0xFF2E7D32),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                  margin: const EdgeInsets.all(16),
                                ),
                              );
                            }
                          }
                        } finally {
                          if (mounted) setState(() => _isCheckpointLoading = false);
                        }
                      },
                icon: _isCheckpointLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location_rounded),
                label: Text(
                  _isCheckpointLoading ? 'Sending...' : 'Send Checkpoint',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RadarAnimation extends StatelessWidget {
  final AnimationController controller;

  const _RadarAnimation({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: AnimatedBuilder(
        animation: controller,
        builder: (_, __) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Outer ripple
              Container(
                width: 120 * controller.value,
                height: 120 * controller.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF1565C0)
                      .withOpacity(0.1 * (1 - controller.value)),
                ),
              ),
              // Middle ripple
              Container(
                width: 80 * controller.value + 20,
                height: 80 * controller.value + 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF1565C0)
                      .withOpacity(0.15 * (1 - controller.value * 0.7)),
                ),
              ),
              // Center dot
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF1565C0).withOpacity(0.15),
                ),
                child: const Icon(
                  Icons.my_location_rounded,
                  color: Color(0xFF1565C0),
                  size: 26,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OrgCodeTile extends StatelessWidget {
  final String orgName;
  final String code;

  const _OrgCodeTile({required this.orgName, required this.code});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.business_rounded, color: Colors.white60, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  orgName,
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Org Code: $code',
                  style: GoogleFonts.inter(fontSize: 11, color: Colors.white54),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: code));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Code "$code" copied!'),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: const Color(0xFF1565C0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  margin: const EdgeInsets.all(16),
                ),
              );
            },
            child: const Icon(Icons.copy_rounded, size: 14, color: Colors.white60),
          ),
        ],
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF1565C0).withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? const Color(0xFF1565C0) : Colors.grey[400],
                size: 24,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? const Color(0xFF1565C0) : Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? labelColor;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Icon(icon, color: iconColor ?? const Color(0xFF1565C0), size: 22),
      title: Text(
        label,
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: labelColor ?? const Color(0xFF0D2137),
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
