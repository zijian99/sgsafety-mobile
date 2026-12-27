import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:sgsafety_mobile/controllers/app_controller.dart';
import 'package:sgsafety_mobile/models/sos_alert.dart';
import 'package:sgsafety_mobile/services/aed_service.dart';
import 'package:sgsafety_mobile/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class SosPage extends StatefulWidget {
  const SosPage({super.key});

  @override
  State<SosPage> createState() => _SosPageState();
}

class _SosPageState extends State<SosPage> {
  final AppController controller = Get.find<AppController>();

  double _holdProgress = 0;
  Timer? _holdTimer;

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  void _startHold() {
    _holdTimer?.cancel();
    setState(() => _holdProgress = 0.05);
    const tick = Duration(milliseconds: 30);
    _holdTimer = Timer.periodic(tick, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final next = _holdProgress + 0.025;
      if (next >= 1.0) {
        timer.cancel();
        setState(() => _holdProgress = 0);
        controller.triggerSosDrill();
      } else {
        setState(() => _holdProgress = next);
      }
    });
  }

  void _cancelHold() {
    _holdTimer?.cancel();
    if (_holdProgress > 0) {
      setState(() => _holdProgress = 0);
    }
  }

  Future<void> _copy995Script(DistressIncident incident) async {
    final script =
        'SCDF 995 Emergency Location Script (Demo): Suspected cardiac arrest at '
        '${incident.locationLabel}, Postal S${incident.postalCode} '
        '(${incident.lat.toStringAsFixed(5)}, ${incident.lng.toStringAsFixed(5)}). '
        'Bystander CPR initiated.';
    await Clipboard.setData(ClipboardData(text: script));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          '995 script copied. Safety guard active — no real call or SMS was sent.',
        ),
      ),
    );
  }

  Future<void> _openSafeMaps(double lat, double lng) async {
    final uri = AedService.buildGoogleMapsUri(lat, lng);
    if (uri.scheme != 'https') return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to launch external maps on this device.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      switch (controller.sosStage.value) {
        case SosFlowStage.idle:
          return _buildIdleView();
        case SosFlowStage.sosBroadcasted:
          return _buildBroadcastedView();
        case SosFlowStage.incomingAlert:
          return _buildIncomingAlertView();
        case SosFlowStage.navigating:
          return _buildNavigatingView();
        case SosFlowStage.thankYou:
          return _buildThankYouView();
      }
    });
  }

  Widget _buildIdleView() {
    final nearest = controller.nearestOperationalAed;
    final profile = controller.userProfile.value;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        // 顶部精简位置与最近 AED 摘要
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.miku200),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.miku50,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.bolt_rounded, color: AppColors.miku600),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nearest?.unit.buildingName ?? 'Junction 8 Shopping Centre',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      nearest != null
                          ? 'Nearest 24h AED · ${AedService.formatDistance(nearest.distanceKm)} · ${nearest.unit.floorLevel}'
                          : 'Bishan Central · S${profile.postalCode}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => controller.currentTabIndex.value = 1,
                child: const Text('Map', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // 核心主角：长按 1.5s 触发 400m 互助求助演练按钮
        Center(
          child: Column(
            children: [
              const Text(
                '400m Emergency Assist',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Hold 1.5s to run a simulated 400m volunteer alert',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => _startHold(),
                onTapUp: (_) => _cancelHold(),
                onTapCancel: _cancelHold,
                child: SizedBox(
                  width: 210,
                  height: 210,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.emergencyCoral.withValues(alpha: 0.08),
                        ),
                      ),
                      SizedBox(
                        width: 186,
                        height: 186,
                        child: CircularProgressIndicator(
                          value: _holdProgress > 0 ? _holdProgress : 1,
                          strokeWidth: 7,
                          color: _holdProgress > 0
                              ? AppColors.emergencyCoral
                              : AppColors.emergencyCoral.withValues(alpha: 0.22),
                        ),
                      ),
                      Container(
                        width: 158,
                        height: 158,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFFF5C85), AppColors.emergencyCoral],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x44FF3B6B),
                              blurRadius: 26,
                              offset: Offset(0, 12),
                            ),
                          ],
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.emergency_share_rounded, color: Colors.white, size: 38),
                            SizedBox(height: 6),
                            Text(
                              'SOS DRILL',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.1,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Hold to Alert',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Safety guard enabled — never places real 995 calls or SMS',
                style: TextStyle(fontSize: 11, color: AppColors.subtle),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        // 志愿者接单演练入口（还原原版 Android App 核心双路径互助闭环）
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.miku50, Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.miku200),
          ),
          child: Row(
            children: [
              Image.asset(AppAssets.heroResponder, height: 86, fit: BoxFit.contain),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Volunteer Mode Preview',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Test receiving a 400m alert and choosing Fetch AED or Go for CPR.',
                      style: TextStyle(fontSize: 12, color: AppColors.muted, height: 1.35),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: controller.simulateIncomingNearbyAlert,
                      icon: const Icon(Icons.notifications_active_rounded, size: 17),
                      label: const Text('Simulate Nearby Alert'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBroadcastedView() {
    final incident = controller.activeIncident.value;
    if (incident == null) return _buildIdleView();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF1F4),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFFFCDD9)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.radar_rounded, color: AppColors.emergencyDark),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '400m Alert Broadcasted (Drill)',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppColors.emergencyDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${incident.notifiedVolunteers} certified volunteers within 400m of ${incident.locationLabel} were alerted.',
                style: const TextStyle(fontSize: 14, color: AppColors.ink, height: 1.4),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFCDD9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SCDF 995 Location Script',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.emergencyDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Location: ${incident.locationLabel}\nPostal: S${incident.postalCode}\nGPS: ${incident.lat.toStringAsFixed(5)}, ${incident.lng.toStringAsFixed(5)}',
                      style: const TextStyle(fontSize: 13, color: AppColors.ink, height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.emergencyCoral),
                      onPressed: () => _copy995Script(incident),
                      icon: const Icon(Icons.copy_rounded, size: 17),
                      label: const Text('Copy 995 Script'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: controller.resetSosFlow,
                  child: const Text('End Drill & Return'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIncomingAlertView() {
    final incident = controller.activeIncident.value;
    if (incident == null) return _buildIdleView();
    final nearest = controller.nearestOperationalAed;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.emergencyCoral, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.emergencyCoral,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text(
                        '400m NEARBY ALERT',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${incident.distanceMeters}m away',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.emergencyDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                incident.locationLabel,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                incident.summary,
                style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.45),
              ),
              const SizedBox(height: 20),
              const Text(
                'Choose how you want to help',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ink),
              ),
              const SizedBox(height: 12),
              _MissionOptionTile(
                icon: Icons.bolt_rounded,
                accent: AppColors.miku600,
                title: 'Fetch Nearest 24h AED',
                subtitle: nearest != null
                    ? '${nearest.unit.buildingName} (${AedService.formatDistance(nearest.distanceKm)}) → Casualty'
                    : 'Route via nearest operational AED',
                onTap: () => controller.acceptHelperMission(HelperMissionType.fetchAed),
              ),
              const SizedBox(height: 10),
              _MissionOptionTile(
                icon: Icons.favorite_rounded,
                accent: AppColors.emergencyCoral,
                title: 'Go Directly to Start CPR',
                subtitle: 'Shortest walking route to casualty (${incident.distanceMeters}m)',
                onTap: () => controller.acceptHelperMission(HelperMissionType.performCpr),
              ),
              const SizedBox(height: 14),
              Center(
                child: TextButton(
                  onPressed: controller.resetSosFlow,
                  child: const Text('Dismiss Alert'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNavigatingView() {
    final incident = controller.activeIncident.value;
    final mission = controller.chosenMission.value;
    if (incident == null || mission == null) return _buildIdleView();

    final nearest = controller.nearestOperationalAed;
    final isAedMission = mission == HelperMissionType.fetchAed && nearest != null;
    final targetLat = isAedMission ? nearest.unit.lat : incident.lat;
    final targetLng = isAedMission ? nearest.unit.lng : incident.lng;
    final targetTitle = isAedMission ? nearest.unit.buildingName : incident.locationLabel;
    final targetSubtitle = isAedMission
        ? '${nearest.unit.floorLevel} · ${nearest.unit.locationDescription}'
        : 'Casualty location · S${incident.postalCode}';

    final origin = LatLng(controller.originLat.value, controller.originLng.value);
    final dest = LatLng(targetLat, targetLng);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        Row(
          children: [
            Icon(
              isAedMission ? Icons.bolt_rounded : Icons.favorite_rounded,
              color: isAedMission ? AppColors.miku600 : AppColors.emergencyCoral,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isAedMission ? 'Mission: Retrieve Nearest AED' : 'Mission: Go Directly for CPR',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 290,
            child: FlutterMap(
              options: MapOptions(initialCenter: dest, initialZoom: 16),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'sg.sgsafety.mobile',
                ),
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: origin,
                      radius: 400,
                      useRadiusInMeter: true,
                      color: AppColors.miku400.withValues(alpha: 0.14),
                      borderColor: AppColors.miku500,
                      borderStrokeWidth: 1.5,
                    ),
                  ],
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [origin, dest],
                      color: isAedMission ? AppColors.miku600 : AppColors.emergencyCoral,
                      strokeWidth: 4,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: origin,
                      width: 28,
                      height: 28,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.miku600,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                      ),
                    ),
                    Marker(
                      point: dest,
                      width: 36,
                      height: 36,
                      child: Container(
                        decoration: BoxDecoration(
                          color: isAedMission ? AppColors.okEmerald : AppColors.emergencyCoral,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: Icon(
                          isAedMission ? Icons.bolt_rounded : Icons.favorite_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  targetTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(targetSubtitle, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openSafeMaps(targetLat, targetLng),
                        icon: const Icon(Icons.directions_walk_rounded, size: 18),
                        label: const Text('Google Maps'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => controller.completeHelperMission(),
                        icon: const Icon(Icons.check_circle_rounded, size: 18),
                        label: const Text('Arrived'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThankYouView() {
    final drills = controller.userProfile.value.completedDrills;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Image.asset(AppAssets.authWelcome, height: 170, fit: BoxFit.contain),
            const SizedBox(height: 16),
            const Text(
              'Thank you for stepping up!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Community response drill logged. You have now completed $drills readiness missions in sgsafety.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppColors.muted, height: 1.45),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: controller.resetSosFlow,
              child: const Text('Back to SOS Home'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissionOptionTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MissionOptionTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.canvas,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.miku200),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.miku600),
          ],
        ),
      ),
    );
  }
}
