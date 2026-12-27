import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:sgsafety_mobile/controllers/app_controller.dart';
import 'package:sgsafety_mobile/models/aed_unit.dart';
import 'package:sgsafety_mobile/services/aed_service.dart';
import 'package:sgsafety_mobile/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class AedMapPage extends StatefulWidget {
  const AedMapPage({super.key});

  @override
  State<AedMapPage> createState() => _AedMapPageState();
}

class _AedMapPageState extends State<AedMapPage> {
  final AppController controller = Get.find<AppController>();
  final MapController _mapController = MapController();
  final TextEditingController _postalCtrl = TextEditingController();

  @override
  void dispose() {
    _postalCtrl.dispose();
    super.dispose();
  }

  Future<void> _handlePostalSearch() async {
    final err = await controller.searchByPostalCode(_postalCtrl.text);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    _mapController.move(
      LatLng(controller.originLat.value, controller.originLng.value),
      15.2,
    );
  }

  Future<void> _handleLocateMe() async {
    final err = await controller.locateMeWithGps();
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    _mapController.move(
      LatLng(controller.originLat.value, controller.originLng.value),
      15.5,
    );
  }

  Future<void> _launchWalkRoute(AedUnit unit) async {
    final uri = AedService.buildGoogleMapsUri(unit.lat, unit.lng);
    if (uri.scheme != 'https') return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps.')),
      );
    }
  }

  Color _statusColor(AedStatus status) {
    switch (status) {
      case AedStatus.operational:
        return AppColors.okEmerald;
      case AedStatus.needsCheck:
        return AppColors.warningAmber;
      case AedStatus.outOfService:
        return AppColors.emergencyCoral;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ranked = controller.rankedAeds;
      final selectedId = controller.selectedAedId.value;
      final selected = ranked.firstWhereOrNull((r) => r.unit.id == selectedId) ??
          (ranked.isNotEmpty ? ranked.first : null);
      final origin = LatLng(controller.originLat.value, controller.originLng.value);

      return Column(
        children: [
          // 顶部 6 位新加坡邮编检索 + 2 个轻量筛选
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _postalCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: const InputDecoration(
                          counterText: '',
                          hintText: '6-digit SG postal (e.g. 238801)',
                          prefixIcon: Icon(Icons.search_rounded, color: AppColors.miku600),
                        ),
                        onSubmitted: (_) => _handlePostalSearch(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _handlePostalSearch,
                      child: const Text('Locate'),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filledTonal(
                      onPressed: controller.isLocatingGps.value ? null : _handleLocateMe,
                      tooltip: 'Use current GPS',
                      icon: controller.isLocatingGps.value
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location_rounded, color: AppColors.miku700),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    FilterChip(
                      label: const Text('24h Only'),
                      selected: controller.only24h.value,
                      selectedColor: AppColors.miku100,
                      onSelected: (v) => controller.only24h.value = v,
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Operational'),
                      selected: controller.onlyOperational.value,
                      selectedColor: AppColors.miku100,
                      onSelected: (v) => controller.onlyOperational.value = v,
                    ),
                    const Spacer(),
                    Text(
                      controller.usedLiveApi.value
                          ? 'Live · ${ranked.length}'
                          : 'Verified · ${ranked.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.miku700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // OpenStreetMap 交互地图（含 400m 半径圈）
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 255,
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(initialCenter: origin, initialZoom: 14.2),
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
                    MarkerLayer(
                      markers: [
                        for (final item in ranked.take(40))
                          Marker(
                            point: LatLng(item.unit.lat, item.unit.lng),
                            width: selected?.unit.id == item.unit.id ? 34 : 26,
                            height: selected?.unit.id == item.unit.id ? 34 : 26,
                            child: GestureDetector(
                              onTap: () {
                                controller.selectedAedId.value = item.unit.id;
                                _mapController.move(
                                  LatLng(item.unit.lat, item.unit.lng),
                                  15.5,
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _statusColor(item.unit.status),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: selected?.unit.id == item.unit.id ? 3 : 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.bolt_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                          ),
                        Marker(
                          point: origin,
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
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // 按距离排序列表（选中项高亮并带一键步行导航）
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              itemCount: ranked.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = ranked[index];
                final isSelected = selected?.unit.id == item.unit.id;
                final color = _statusColor(item.unit.status);

                return InkWell(
                  onTap: () {
                    controller.selectedAedId.value = item.unit.id;
                    _mapController.move(LatLng(item.unit.lat, item.unit.lng), 15.8);
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.miku50 : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected ? AppColors.miku500 : AppColors.miku200,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.unit.buildingName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.miku200),
                              ),
                              child: Text(
                                AedService.formatDistance(item.distanceKm),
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
                        Text(
                          item.unit.locationDescription,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                '${item.unit.statusLabel} · ${item.unit.is24Hours ? '24h' : 'Daytime'} · ${item.unit.floorLevel} · S${item.unit.postalCode}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, color: AppColors.muted),
                              ),
                            ),
                            if (isSelected)
                              TextButton.icon(
                                onPressed: () => _launchWalkRoute(item.unit),
                                icon: const Icon(Icons.directions_walk_rounded, size: 16),
                                label: const Text('Walk'),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  minimumSize: const Size(0, 30),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}
