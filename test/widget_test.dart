import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sgsafety_mobile/controllers/app_controller.dart';
import 'package:sgsafety_mobile/main.dart';
import 'package:sgsafety_mobile/models/sos_alert.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
    Get.put<AppController>(AppController(), permanent: true);
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('SplashPage centers brand mark horizontally', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const SgSafetyMobileApp(skipSplash: false));
    await tester.pump(const Duration(milliseconds: 250));

    final center = tester.getCenter(find.text('sgsafety'));
    expect(center.dx, closeTo(206.0, 1.0));

    await tester.pump(const Duration(milliseconds: 900));
  });

  testWidgets('supports Auth quick sign-in and full 2-leg AED relay flow', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const SgSafetyMobileApp(skipSplash: true));
    await tester.pump(const Duration(milliseconds: 400));

    // 1. Starts on Auth page when signed out
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Quick Enter'), findsOneWidget);

    await tester.tap(find.text('Quick Enter'));
    await tester.pump(const Duration(milliseconds: 450));

    // 2. Lands on enriched SOS Home
    expect(find.text('SOS DRILL'), findsOneWidget);
    expect(find.text('Walk to AED'), findsOneWidget);

    // 3. Open 2-leg relay flow from controller (as triggered by push notification / drill bar)
    final ctrl = Get.find<AppController>();
    ctrl.openConfirmHelpFromNotification();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Can you help a neighbour nearby?'), findsOneWidget);

    await tester.tap(find.text('Yes, I Can Help'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Choose your rescue role'), findsOneWidget);

    await tester.tap(find.text('Fetch Nearest 24h AED → Casualty'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(ctrl.sosStage.value, SosFlowStage.navigatingToAed);
    expect(find.text('AED Retrieved'), findsOneWidget);

    await tester.tap(find.text('AED Retrieved'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(ctrl.sosStage.value, SosFlowStage.navigatingToVictim);
    expect(find.text('Arrived'), findsOneWidget);

    await tester.tap(find.text('Arrived'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(ctrl.sosStage.value, SosFlowStage.thankYou);
    expect(find.text('Thank you for stepping up!'), findsOneWidget);
  });
}
