import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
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

class _SosPageState extends State<SosPage> with SingleTickerProviderStateMixin {
  final AppController controller = Get.find<AppController>();

  double _holdProgress = 0;
  Timer? _holdTimer;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _startHold() {
    _holdTimer?.cancel();
    setState(() => _holdProgress = 0.05);
    _holdTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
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
        content: Text('995 script copied. Safety guard active — no real call or SMS was sent.'),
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

  int _estimateWalkMinutes(double km) => (km * 12).ceil().clamp(1, 30);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final stage = controller.sosStage.value;
      Widget view;
      switch (stage) {
        case SosFlowStage.idle:
          view = _buildIdleView();
        case SosFlowStage.sosBroadcasted:
          view = _buildBroadcastedView();
        case SosFlowStage.confirmHelp:
          view = _buildConfirmHelpView();
        case SosFlowStage.chooseMission:
          view = _buildChooseMissionView();
        case SosFlowStage.navigatingToAed:
          view = _buildRelayNavigationView(isLegOneAed: true);
        case SosFlowStage.navigatingToVictim:
          view = _buildRelayNavigationView(isLegOneAed: false);
        case SosFlowStage.thankYou:
          view = _buildThankYouView();
      }

      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, anim) {
          final offset = Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(anim);
          return FadeTransition(
            opacity: anim,
            child: SlideTransition(position: offset, child: child),
          );
        },
        child: KeyedSubtree(key: ValueKey(stage), child: view),
      );
    });
  }

  Widget _buildIdleView() {
    final nearest = controller.nearestOperationalAed;
    final profile = controller.userProfile.value;
    final cert = controller.certificate.value;
    final aedCount = controller.aedUnits.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        // 1. 实时志愿状态条
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: profile.alertsEnabled ? AppColors.okEmerald : AppColors.warningAmber,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                '${profile.district} · ${profile.alertRadiusMeters}m Radar ${profile.alertsEnabled ? 'Active' : 'Paused'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.miku50,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: AppColors.miku200),
              ),
              child: Text(
                cert.isCertified ? 'CPR Ready' : 'Volunteer',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.miku700,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // 2. 核心 SOS 400m 应急求助卡
        Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Color(0xFFFFF8FA)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.miku200),
          ),
          child: Column(
            children: [
              const Text(
                'Emergency Assist',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Hold 1.5s to alert nearby volunteers within ${profile.alertRadiusMeters}m',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => _startHold(),
                onTapUp: (_) => _cancelHold(),
                onTapCancel: _cancelHold,
                child: AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (context, child) {
                    final haloScale = 0.96 + (_pulseCtrl.value * 0.08);
                    return SizedBox(
                      width: 190,
                      height: 190,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Transform.scale(
                            scale: haloScale,
                            child: Container(
                              width: 186,
                              height: 186,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.emergencyCoral.withValues(
                                  alpha: 0.07 + (1 - _pulseCtrl.value) * 0.06,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 164,
                            height: 164,
                            child: CircularProgressIndicator(
                              value: _holdProgress > 0 ? _holdProgress : 1,
                              strokeWidth: 6.5,
                              color: _holdProgress > 0
                                  ? AppColors.emergencyCoral
                                  : AppColors.emergencyCoral.withValues(alpha: 0.22),
                            ),
                          ),
                          child!,
                        ],
                      ),
                    );
                  },
                  child: Container(
                    width: 140,
                    height: 140,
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
                          blurRadius: 22,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.emergency_share_rounded, color: Colors.white, size: 34),
                        SizedBox(height: 5),
                        Text(
                          'SOS DRILL',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Hold to Alert',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Demo safety guard — never places real 995 calls or SMS',
                style: TextStyle(fontSize: 11, color: AppColors.subtle),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 3. 最近 24h AED 快捷行动卡
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.miku200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.miku50,
                      borderRadius: BorderRadius.circular(12),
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
                              ? 'Nearest 24h AED · ${AedService.formatDistance(nearest.distanceKm)} (~${_estimateWalkMinutes(nearest.distanceKm)} min) · ${nearest.unit.floorLevel}'
                              : 'Bishan Central · S${profile.postalCode}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: nearest != null
                          ? () => _openSafeMaps(nearest.unit.lat, nearest.unit.lng)
                          : () => controller.currentTabIndex.value = 1,
                      icon: const Icon(Icons.directions_walk_rounded, size: 17),
                      label: const Text('Walk to AED'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => controller.currentTabIndex.value = 1,
                      icon: const Icon(Icons.map_outlined, size: 17),
                      label: Text('$aedCount AEDs'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 4. 常用急救快捷入口（2 列清爽网格）
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.favorite_rounded,
                accent: AppColors.emergencyCoral,
                title: '110 BPM CPR',
                subtitle: 'Metronome & 5 steps',
                onTap: () => controller.currentTabIndex.value = 2,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.verified_rounded,
                accent: AppColors.okEmerald,
                title: 'CPR Cert',
                subtitle: 'Exp ${cert.expiryDate}',
                onTap: () => controller.currentTabIndex.value = 3,
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // 5. 新加坡实时社区安全通告（真实场景内容，与官网同步风格）
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.campaign_rounded, size: 18, color: AppColors.warningAmber),
                    SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Singapore Safety Advisories',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const _AdvisoryItem(
                  badge: 'WARNING',
                  badgeColor: AppColors.warningAmber,
                  title: 'Heavy Squall & Flash Ponding Watch',
                  meta: 'Bukit Timah Canal & Bishan · Avoid low underpasses',
                ),
                const Divider(height: 18),
                const _AdvisoryItem(
                  badge: 'AED OPS',
                  badgeColor: AppColors.miku600,
                  title: 'Heartbeat@Bedok Atrium Unit Servicing',
                  meta: 'Use Bedok CC Main Lobby (140m east, 24h operational)',
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        // 6. 轻量级志愿接单演练条（保留一键演示真机推送与两段接力，不喧宾夺主）
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.miku50,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.miku200),
          ),
          child: Row(
            children: [
              Image.asset(AppAssets.heroResponder, height: 46, fit: BoxFit.contain),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Volunteer Push Drill',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Test push & 2-leg relay',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () async {
                  final msg = await controller.sendNearbyAlertPush();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
                  );
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 34),
                ),
                child: const Text('Push', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              FilledButton(
                onPressed: controller.openConfirmHelpFromNotification,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: const Size(0, 34),
                ),
                child: const Text('Open', style: TextStyle(fontSize: 12)),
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
                '${incident.notifiedVolunteers} certified volunteers near ${incident.locationLabel} have been notified.',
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
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.emergencyCoral),
                  onPressed: () => _copy995Script(incident),
                  icon: const Icon(Icons.copy_rounded, size: 17),
                  label: const Text('Copy 995 Location Script'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: controller.resetSosFlow,
                  icon: const Icon(Icons.verified_user_rounded, size: 17),
                  label: const Text('I Am Safe · End Alert'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 还原原版 ChoicePageActivity：点开通知后先确认 Yes / No 是否能前往施救
  Widget _buildConfirmHelpView() {
    final incident = controller.activeIncident.value;
    if (incident == null) return _buildIdleView();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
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
              const SizedBox(height: 16),
              const Text(
                'Can you help a neighbour nearby?',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${incident.locationLabel} (S${incident.postalCode})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.miku700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                incident.summary,
                style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.45),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.emergencyCoral),
                  onPressed: controller.confirmCanHelp,
                  icon: const Icon(Icons.volunteer_activism_rounded, size: 18),
                  label: const Text('Yes, I Can Help'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: controller.resetSosFlow,
                  child: const Text('No, Unable Right Now'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 还原原版 HelperChoiceActivity：确认帮忙后选择「两段接力取 AED 送达」或「直奔做 CPR」
  Widget _buildChooseMissionView() {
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
            border: Border.all(color: AppColors.miku300, width: 1.4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose your rescue role',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Casualty at ${incident.locationLabel} (${incident.distanceMeters}m away)',
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              _MissionOptionTile(
                icon: Icons.bolt_rounded,
                accent: AppColors.miku600,
                badge: '2-Leg Relay',
                title: 'Fetch Nearest 24h AED → Casualty',
                subtitle: nearest != null
                    ? 'Leg 1: ${nearest.unit.buildingName} (${AedService.formatDistance(nearest.distanceKm)}) → Leg 2: Deliver to casualty'
                    : 'Leg 1: Pick up AED → Leg 2: Deliver to casualty',
                onTap: () => controller.acceptHelperMission(HelperMissionType.fetchAed),
              ),
              const SizedBox(height: 12),
              _MissionOptionTile(
                icon: Icons.favorite_rounded,
                accent: AppColors.emergencyCoral,
                badge: 'Direct',
                title: 'Go Directly to Start CPR',
                subtitle: 'Shortest route straight to casualty (${incident.distanceMeters}m)',
                onTap: () => controller.acceptHelperMission(HelperMissionType.performCpr),
              ),
              const SizedBox(height: 14),
              Center(
                child: TextButton(
                  onPressed: controller.resetSosFlow,
                  child: const Text('Cancel Mission'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 两段式接力地图导航：
  /// - Leg 1 (isLegOneAed = true)：当前位置 → 最近 AED，同时在地图上标出伤者与后续路线，点击「AED Retrieved」切入 Leg 2
  /// - Leg 2 (isLegOneAed = false)：AED/当前位置 → 伤者位置，点击「Arrived & Handover」进入 Thank You
  Widget _buildRelayNavigationView({required bool isLegOneAed}) {
    final incident = controller.activeIncident.value;
    if (incident == null) return _buildIdleView();

    final isTwoLegRelay = controller.chosenMission.value == HelperMissionType.fetchAed;
    final aed = controller.retrievedAed.value ?? controller.nearestOperationalAed?.unit;

    final userPoint = LatLng(controller.originLat.value, controller.originLng.value);
    final victimPoint = LatLng(incident.lat, incident.lng);
    final aedPoint = aed != null ? LatLng(aed.lat, aed.lng) : userPoint;

    final activeStart = (isTwoLegRelay && !isLegOneAed) ? aedPoint : userPoint;
    final activeDest = (isTwoLegRelay && isLegOneAed) ? aedPoint : victimPoint;
    final activeDistKm = AedService.haversineKm(
      activeStart.latitude,
      activeStart.longitude,
      activeDest.latitude,
      activeDest.longitude,
    );
    final etaMins = _estimateWalkMinutes(activeDistKm);

    final targetTitle = (isTwoLegRelay && isLegOneAed && aed != null)
        ? aed.buildingName
        : incident.locationLabel;
    final targetSubtitle = (isTwoLegRelay && isLegOneAed && aed != null)
        ? '${aed.floorLevel} · ${aed.locationDescription}'
        : 'Deliver help to casualty · S${incident.postalCode}';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        // 两段接力进度指示条
        if (isTwoLegRelay) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.miku200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _StepChip(
                      label: '1. Pick up AED',
                      active: isLegOneAed,
                      done: !isLegOneAed,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.subtle),
                    ),
                    _StepChip(
                      label: '2. Deliver to Casualty',
                      active: !isLegOneAed,
                      done: false,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: isLegOneAed ? 0.45 : 0.9,
                    minHeight: 6,
                    backgroundColor: AppColors.miku100,
                    color: isLegOneAed ? AppColors.miku500 : AppColors.emergencyCoral,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ] else ...[
          const Row(
            children: [
              Icon(Icons.favorite_rounded, color: AppColors.emergencyCoral),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Direct CPR Route to Casualty',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],

        // 三点接力地图（当前位置 + AED + 伤者 + 两段路线）
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 280,
            child: FlutterMap(
              key: ValueKey('relay-map-$isLegOneAed'),
              options: MapOptions(initialCenter: activeDest, initialZoom: 16.2),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'sg.sgsafety.mobile',
                ),
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: victimPoint,
                      radius: 400,
                      useRadiusInMeter: true,
                      color: AppColors.miku400.withValues(alpha: 0.12),
                      borderColor: AppColors.miku500,
                      borderStrokeWidth: 1.5,
                    ),
                  ],
                ),
                PolylineLayer(
                  polylines: [
                    if (isTwoLegRelay && aed != null)
                      Polyline(
                        points: [userPoint, aedPoint],
                        color: isLegOneAed
                            ? AppColors.miku600
                            : AppColors.okEmerald.withValues(alpha: 0.55),
                        strokeWidth: isLegOneAed ? 4.5 : 3,
                      ),
                    Polyline(
                      points: [isTwoLegRelay ? aedPoint : userPoint, victimPoint],
                      color: isLegOneAed
                          ? AppColors.emergencyCoral.withValues(alpha: 0.45)
                          : AppColors.emergencyCoral,
                      strokeWidth: isLegOneAed ? 3 : 4.5,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: userPoint,
                      width: 24,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.miku600,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                      ),
                    ),
                    if (isTwoLegRelay && aed != null)
                      Marker(
                        point: aedPoint,
                        width: isLegOneAed ? 36 : 30,
                        height: isLegOneAed ? 36 : 30,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.okEmerald,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 17),
                        ),
                      ),
                    Marker(
                      point: victimPoint,
                      width: !isLegOneAed ? 38 : 30,
                      height: !isLegOneAed ? 38 : 30,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.emergencyCoral,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 17),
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
                if (isTwoLegRelay && !isLegOneAed && aed != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, color: AppColors.okEmerald, size: 15),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'AED retrieved (${aed.buildingName}) · Heading to casualty',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.okEmerald,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        targetTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.miku50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${AedService.formatDistance(activeDistKm)} · ~$etaMins min',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.miku700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(targetSubtitle, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openSafeMaps(activeDest.latitude, activeDest.longitude),
                        icon: const Icon(Icons.directions_walk_rounded, size: 18),
                        label: const Text('Google Maps'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: isLegOneAed
                          ? FilledButton.icon(
                              onPressed: controller.markAedRetrieved,
                              icon: const Icon(Icons.bolt_rounded, size: 18),
                              label: const Text('AED Retrieved'),
                            )
                          : FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.emergencyCoral,
                              ),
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
    final summary = controller.lastMissionSummary.value;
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
              summary.isNotEmpty
                  ? summary
                  : 'Community response mission logged ($drills completed).',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppColors.muted, height: 1.45),
            ),
            const SizedBox(height: 8),
            Text(
              'Total readiness missions completed: $drills',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.miku700,
              ),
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

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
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
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.miku200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: accent, size: 19),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdvisoryItem extends StatelessWidget {
  final String badge;
  final Color badgeColor;
  final String title;
  final String meta;

  const _AdvisoryItem({
    required this.badge,
    required this.badgeColor,
    required this.title,
    required this.meta,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: badgeColor),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(meta, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      ],
    );
  }
}

class _StepChip extends StatelessWidget {
  final String label;
  final bool active;
  final bool done;

  const _StepChip({
    required this.label,
    required this.active,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    final bg = done
        ? const Color(0xFFECFDF5)
        : active
            ? AppColors.miku50
            : const Color(0xFFF1F5F9);
    final fg = done
        ? AppColors.okEmerald
        : active
            ? AppColors.miku700
            : AppColors.muted;

    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          done ? '✓ $label' : label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: fg),
        ),
      ),
    );
  }
}

class _MissionOptionTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String badge;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MissionOptionTile({
    required this.icon,
    required this.accent,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.canvas,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.miku200),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          badge,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: AppColors.muted, height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: AppColors.miku600),
          ],
        ),
      ),
    );
  }
}
