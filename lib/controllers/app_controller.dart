import 'dart:async';

import 'package:get/get.dart';
import 'package:sgsafety_mobile/data/sg_aed_fallback.dart';
import 'package:sgsafety_mobile/models/aed_unit.dart';
import 'package:sgsafety_mobile/models/sos_alert.dart';
import 'package:sgsafety_mobile/services/aed_service.dart';
import 'package:sgsafety_mobile/services/local_store_service.dart';
import 'package:sgsafety_mobile/services/location_service.dart';
import 'package:sgsafety_mobile/services/notification_service.dart';

class AppController extends GetxController {
  final AedService _aedService;
  final LocalStoreService _store;
  final NotificationService _notifications;
  final LocationService _locationService;

  AppController({
    AedService? aedService,
    LocalStoreService? store,
    NotificationService? notifications,
    LocationService? locationService,
  })  : _aedService = aedService ?? AedService(),
        _store = store ?? LocalStoreService(),
        _notifications = notifications ?? NotificationService(),
        _locationService = locationService ?? LocationService();

  // 认证与启动屏状态
  final isBootstrapping = true.obs;
  final isSignedIn = false.obs;

  // 底部 4 Tab 索引：0=SOS互助, 1=AED地图, 2=CPR指南, 3=Settings/Profile
  final currentTabIndex = 0.obs;

  // A11y 显示偏好
  final fontScale = 1.0.obs;
  final highContrast = false.obs;

  // AED 地图与定位状态
  final isLoadingAeds = false.obs;
  final isLocatingGps = false.obs;
  final usedLiveApi = false.obs;
  final aedUnits = <AedUnit>[...fallbackSgAeds].obs;
  final originLat = 1.3508.obs;
  final originLng = 103.8485.obs;
  final originLabel = 'Bishan Central (S579837)'.obs;
  final only24h = false.obs;
  final onlyOperational = false.obs;
  final searchQuery = ''.obs;
  final selectedAedId = RxnString('aed-sg-001');

  // 400m 互助演练与两段式接力救援状态
  final sosStage = SosFlowStage.idle.obs;
  final activeIncident = Rxn<DistressIncident>();
  final chosenMission = Rxn<HelperMissionType>();
  final retrievedAed = Rxn<AedUnit>();
  final lastMissionSummary = ''.obs;

  // 应用内仿真系统通知横幅（Web 端及前台演练用，点击直达接单页）
  final inAppPushBanner = Rxn<SimulatedPushNotification>();
  Timer? _bannerAutoHideTimer;
  Timer? _delayedPushTimer;

  // 用户档案与 CPR 证书
  final userProfile = LocalStoreService.defaultProfile.obs;
  final certificate = LocalStoreService.defaultCertificate.obs;

  int _postalReqSeq = 0;

  @override
  void onInit() {
    super.onInit();
    _bootstrap();
  }

  @override
  void onClose() {
    _bannerAutoHideTimer?.cancel();
    _delayedPushTimer?.cancel();
    super.onClose();
  }

  Future<void> _bootstrap() async {
    try {
      await _notifications.init(onTap: _handleNotificationTap);
      await Future.wait([
        _loadLocalPrefs(),
        refreshAeds(),
      ]);
    } finally {
      isBootstrapping.value = false;
    }
  }

  void _handleNotificationTap(String payload) {
    if (payload == NotificationService.nearbyAlertPayload) {
      openConfirmHelpFromNotification();
    }
  }

  Future<void> _loadLocalPrefs() async {
    try {
      final profile = await _store.loadProfile();
      final cert = await _store.loadCertificate();
      final display = await _store.loadDisplayPrefs();
      final signedIn = await _store.loadSignedIn();
      userProfile.value = profile;
      certificate.value = cert;
      fontScale.value = display.fontScale;
      highContrast.value = display.highContrast;
      isSignedIn.value = signedIn;
    } catch (_) {}
  }

  Future<String?> signIn({required String email, required String password}) async {
    final normalized = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalized)) {
      return 'Please enter a valid email address.';
    }
    if (password.length < 6) {
      return 'Invalid email or password.';
    }
    final nextProfile = userProfile.value.copyWith(email: normalized);
    userProfile.value = nextProfile;
    isSignedIn.value = true;
    await _store.saveProfile(nextProfile);
    await _store.saveSignedIn(true);
    return null;
  }

  Future<String?> registerAccount({
    required String displayName,
    required String email,
    required String contactNumber,
    required String password,
    required String confirmPassword,
  }) async {
    final name = displayName.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final digits = contactNumber.replaceAll(RegExp(r'\D'), '');
    final emailPrefix = normalizedEmail.split('@').first;

    if (name.length < 2) {
      return 'Enter your full name.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalizedEmail)) {
      return 'Enter a valid email address.';
    }
    if (!RegExp(r'^[89]\d{7}$').hasMatch(digits)) {
      return 'Enter an 8-digit Singapore mobile number starting with 8 or 9.';
    }
    if (password.length < 8 || password.length > 128) {
      return 'Password must be between 8 and 128 characters.';
    }
    if (emailPrefix.isNotEmpty && password.toLowerCase().contains(emailPrefix)) {
      return 'Password cannot contain your email prefix.';
    }
    if (password != confirmPassword) {
      return 'Passwords do not match.';
    }

    final created = userProfile.value.copyWith(
      displayName: name,
      email: normalizedEmail,
      contactNumber: digits,
    );
    userProfile.value = created;
    certificate.value = certificate.value.copyWith(holderName: name);
    isSignedIn.value = true;
    await _store.saveProfile(created);
    await _store.saveCertificate(certificate.value);
    await _store.saveSignedIn(true);
    return null;
  }

  Future<void> signInAsDemo() async {
    userProfile.value = LocalStoreService.defaultProfile;
    certificate.value = LocalStoreService.defaultCertificate;
    isSignedIn.value = true;
    await _store.saveProfile(userProfile.value);
    await _store.saveCertificate(certificate.value);
    await _store.saveSignedIn(true);
  }

  Future<void> signOut() async {
    isSignedIn.value = false;
    currentTabIndex.value = 0;
    resetSosFlow();
    dismissInAppPushBanner();
    await _store.saveSignedIn(false);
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

  Future<String?> locateMeWithGps() async {
    isLocatingGps.value = true;
    try {
      final res = await _locationService.getCurrentPosition();
      if (res.position == null) {
        return res.error;
      }
      originLat.value = res.position!.lat;
      originLng.value = res.position!.lng;
      originLabel.value =
          'Current GPS (${res.position!.lat.toStringAsFixed(4)}, ${res.position!.lng.toStringAsFixed(4)})';
      final list = rankedAeds;
      if (list.isNotEmpty) {
        selectedAedId.value = list.first.unit.id;
      }
      return null;
    } finally {
      isLocatingGps.value = false;
    }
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
          'Simulated cardiac arrest alert broadcast within ${userProfile.value.alertRadiusMeters}m radius. Copy the SCDF 995 location script below or tap I Am Safe.',
    );
    chosenMission.value = null;
    retrievedAed.value = null;
    sosStage.value = SosFlowStage.sosBroadcasted;
  }

  /// 触发一条真实的系统通知（Android/iOS 弹系统通知栏；Web 弹顶部仿真推送横幅），点击通知直达接单确认页
  Future<String> sendNearbyAlertPush({bool delayed = false}) async {
    if (!userProfile.value.alertsEnabled) {
      return 'Volunteer alerts are paused in Settings. Enable 400m alerts first.';
    }

    Future<void> fire() async {
      const title = 'sgsafety · Urgent 400m Alert';
      const body =
          'Neighbour collapsed 185m away near Bishan Place Walkway. Tap to respond with AED or CPR.';
      final sentNative = await _notifications.showNearbyEmergencyNotification(
        title: title,
        body: body,
      );
      // 无论真机前台还是 Web 预览，都同步滑出可点击的系统推送横幅，确保点击后直接跳入接单页
      if (!sentNative) {
        _showInAppPushBanner(
          const SimulatedPushNotification(
            title: title,
            body: body,
            payload: NotificationService.nearbyAlertPayload,
          ),
        );
      }
    }

    if (delayed) {
      _delayedPushTimer?.cancel();
      _delayedPushTimer = Timer(const Duration(seconds: 3), () {
        unawaited(fire());
      });
      return 'Test notification scheduled in 3 seconds. Lock or switch apps to test native alert.';
    }

    await fire();
    return 'Notification dispatched — tap the alert banner to open the response flow.';
  }

  void _showInAppPushBanner(SimulatedPushNotification banner) {
    _bannerAutoHideTimer?.cancel();
    inAppPushBanner.value = banner;
    _bannerAutoHideTimer = Timer(const Duration(seconds: 9), () {
      inAppPushBanner.value = null;
    });
  }

  void dismissInAppPushBanner() {
    _bannerAutoHideTimer?.cancel();
    inAppPushBanner.value = null;
  }

  void tapInAppPushBanner() {
    final banner = inAppPushBanner.value;
    dismissInAppPushBanner();
    if (banner != null) {
      _handleNotificationTap(banner.payload);
    }
  }

  /// 点击系统通知或「Simulate Nearby Alert」后进入原版 ChoicePage（Yes / No 施救确认）
  void openConfirmHelpFromNotification() {
    dismissInAppPushBanner();
    if (!isSignedIn.value) {
      isSignedIn.value = true;
    }
    activeIncident.value = const DistressIncident(
      id: 'nearby-400m-001',
      callerName: 'Bystander at Bishan MRT Exit C',
      locationLabel: 'Bishan Place Walkway, near Junction 8',
      postalCode: '579837',
      lat: 1.3514,
      lng: 103.8498,
      distanceMeters: 185,
      notifiedVolunteers: 5,
      summary:
          'Unresponsive casualty reported 185m from your location. Confirm if you are able to respond now.',
    );
    chosenMission.value = null;
    retrievedAed.value = null;
    currentTabIndex.value = 0;
    sosStage.value = SosFlowStage.confirmHelp;
  }

  void confirmCanHelp() {
    sosStage.value = SosFlowStage.chooseMission;
  }

  void acceptHelperMission(HelperMissionType mission) {
    chosenMission.value = mission;
    if (mission == HelperMissionType.fetchAed) {
      retrievedAed.value = nearestOperationalAed?.unit ?? fallbackSgAeds.first;
      sosStage.value = SosFlowStage.navigatingToAed;
    } else {
      retrievedAed.value = null;
      sosStage.value = SosFlowStage.navigatingToVictim;
    }
  }

  /// 两段式接力关键一步：在 AED 点拿到设备后，立即切到阶段 2 导航前往伤者位置
  void markAedRetrieved() {
    sosStage.value = SosFlowStage.navigatingToVictim;
  }

  Future<void> completeHelperMission() async {
    final wasAedRelay = chosenMission.value == HelperMissionType.fetchAed;
    final aedName = retrievedAed.value?.buildingName ?? 'nearest AED';
    lastMissionSummary.value = wasAedRelay
        ? 'Completed 2-leg AED relay: retrieved defibrillator at $aedName and delivered to casualty.'
        : 'Completed direct CPR response and handed over to SCDF paramedics.';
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
    retrievedAed.value = null;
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
    dismissInAppPushBanner();
    resetSosFlow();
  }
}
