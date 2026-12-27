import 'package:get/get.dart';
import 'package:sgsafety_mobile/data/sg_aed_fallback.dart';
import 'package:sgsafety_mobile/models/aed_unit.dart';
import 'package:sgsafety_mobile/models/sos_alert.dart';
import 'package:sgsafety_mobile/services/aed_service.dart';
import 'package:sgsafety_mobile/services/local_store_service.dart';

class AppController extends GetxController {
  final AedService _aedService;
  final LocalStoreService _store;

  AppController({
    AedService? aedService,
    LocalStoreService? store,
  })  : _aedService = aedService ?? AedService(),
        _store = store ?? LocalStoreService();

  // 底部 4 Tab 索引：0=SOS互助, 1=AED地图, 2=CPR指南, 3=个人中心
  final currentTabIndex = 0.obs;

  // A11y 显示偏好
  final fontScale = 1.0.obs;
  final highContrast = false.obs;

  // AED 地图与定位状态
  final isLoadingAeds = false.obs;
  final usedLiveApi = false.obs;
  final aedUnits = <AedUnit>[...fallbackSgAeds].obs;
  final originLat = 1.3508.obs;
  final originLng = 103.8485.obs;
  final originLabel = 'Bishan Central (S579837)'.obs;
  final only24h = false.obs;
  final onlyOperational = false.obs;
  final searchQuery = ''.obs;
  final selectedAedId = RxnString('aed-sg-001');

  // 400m 互助演练与志愿者接单流程状态
  final sosStage = SosFlowStage.idle.obs;
  final activeIncident = Rxn<DistressIncident>();
  final chosenMission = Rxn<HelperMissionType>();

  // 用户档案与 CPR 证书
  final userProfile = LocalStoreService.defaultProfile.obs;
  final certificate = LocalStoreService.defaultCertificate.obs;

  int _postalReqSeq = 0;

  @override
  void onInit() {
    super.onInit();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.wait([
      _loadLocalPrefs(),
      refreshAeds(),
    ]);
  }

  Future<void> _loadLocalPrefs() async {
    try {
      final profile = await _store.loadProfile();
      final cert = await _store.loadCertificate();
      final display = await _store.loadDisplayPrefs();
      userProfile.value = profile;
      certificate.value = cert;
      fontScale.value = display.fontScale;
      highContrast.value = display.highContrast;
    } catch (_) {}
  }

  Future<void> refreshAeds() async {
    isLoadingAeds.value = true;
    try {
      final res = await _aedService.fetchSingaporeAeds();
      aedUnits.value = res.units;
      usedLiveApi.value = res.usedLiveApi;
      if (selectedAedId.value == null && res.units.isNotEmpty) {
        selectedAedId.value = res.units.first.id;
      }
    } finally {
      isLoadingAeds.value = false;
    }
  }

  List<RankedAed> get rankedAeds => AedService.rankByDistance(
        units: aedUnits,
        originLat: originLat.value,
        originLng: originLng.value,
        only24h: only24h.value,
        onlyOperational: onlyOperational.value,
        query: searchQuery.value,
      );

  RankedAed? get nearestOperationalAed {
    final ops = AedService.rankByDistance(
      units: aedUnits,
      originLat: originLat.value,
      originLng: originLng.value,
      onlyOperational: true,
    );
    return ops.isNotEmpty ? ops.first : null;
  }

  Future<String?> searchByPostalCode(String rawInput) async {
    final cleaned = rawInput.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length != 6) {
      return 'Please enter a valid 6-digit Singapore postal code.';
    }
    final seq = ++_postalReqSeq;
    final found = await _aedService.lookupPostalCode(cleaned);
    if (seq != _postalReqSeq || found == null) return null;

    originLat.value = found.lat;
    originLng.value = found.lng;
    originLabel.value = found.label;
    final list = rankedAeds;
    if (list.isNotEmpty) {
      selectedAedId.value = list.first.unit.id;
    }
    return null;
  }

  // 触发 400m 模拟求助广播（仅演练，不拨打真实 995 或发送真实短信）
  void triggerSosDrill() {
    activeIncident.value = DistressIncident(
      id: 'drill-${DateTime.now().millisecondsSinceEpoch}',
      callerName: userProfile.value.displayName,
      locationLabel: originLabel.value,
      postalCode: userProfile.value.postalCode,
      lat: originLat.value,
      lng: originLng.value,
      distanceMeters: 0,
      notifiedVolunteers: 6,
      summary:
          'Simulated cardiac arrest alert broadcast within 400m radius. Copy the SCDF 995 location script below or cancel drill.',
    );
    chosenMission.value = null;
    sosStage.value = SosFlowStage.sosBroadcasted;
  }

  // 模拟作为周边 400m 内志愿者收到求助推送
  void simulateIncomingNearbyAlert() {
    activeIncident.value = const DistressIncident(
      id: 'nearby-400m-001',
      callerName: 'Bystander at Bishan MRT Exit C',
      locationLabel: 'Bishan Place Walkway, near Junction 8',
      postalCode: '579837',
      lat: 1.3509,
      lng: 103.8489,
      distanceMeters: 185,
      notifiedVolunteers: 5,
      summary:
          'Unresponsive casualty reported 185m away. Choose whether to retrieve the nearest 24h AED or head directly to start CPR.',
    );
    chosenMission.value = null;
    sosStage.value = SosFlowStage.incomingAlert;
  }

  void acceptHelperMission(HelperMissionType mission) {
    chosenMission.value = mission;
    sosStage.value = SosFlowStage.navigating;
  }

  Future<void> completeHelperMission() async {
    sosStage.value = SosFlowStage.thankYou;
    final updated = userProfile.value.copyWith(
      completedDrills: userProfile.value.completedDrills + 1,
    );
    userProfile.value = updated;
    await _store.saveProfile(updated);
  }

  void resetSosFlow() {
    sosStage.value = SosFlowStage.idle;
    activeIncident.value = null;
    chosenMission.value = null;
  }

  Future<void> updateCertificate(CprCertificate next) async {
    certificate.value = next;
    await _store.saveCertificate(next);
  }

  Future<void> updateProfile(MobileUserProfile next) async {
    userProfile.value = next;
    await _store.saveProfile(next);
  }

  Future<void> setFontScale(double scale) async {
    fontScale.value = scale;
    await _store.saveDisplayPrefs(fontScale: scale, highContrast: highContrast.value);
  }

  Future<void> toggleHighContrast(bool enabled) async {
    highContrast.value = enabled;
    await _store.saveDisplayPrefs(fontScale: fontScale.value, highContrast: enabled);
  }

  Future<void> resetDemoData() async {
    await _store.resetAll();
    userProfile.value = LocalStoreService.defaultProfile;
    certificate.value = LocalStoreService.defaultCertificate;
    fontScale.value = 1.0;
    highContrast.value = false;
    originLat.value = 1.3508;
    originLng.value = 103.8485;
    originLabel.value = 'Bishan Central (S579837)';
    only24h.value = false;
    onlyOperational.value = false;
    searchQuery.value = '';
    resetSosFlow();
  }
}
