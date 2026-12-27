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

  testWidgets('runs full 2-leg AED relay rescue flow (Confirm -> Choose -> Leg 1 -> Leg 2 -> Thank You)',
      (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const SgSafetyMobileApp());
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('sgsafety'), findsOneWidget);
    expect(find.text('SOS DRILL'), findsOneWidget);
    expect(find.text('Open Flow'), findsOneWidget);

    // 1. Open incoming 400m alert confirmation (ChoicePage)
    await tester.tap(find.text('Open Flow'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Can you help a neighbour nearby?'), findsOneWidget);

    // 2. Confirm Yes -> HelperChoice
    await tester.tap(find.text('Yes, I Can Help'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Choose your rescue role'), findsOneWidget);

    // 3. Choose 2-Leg AED Relay -> Leg 1: Pick up AED
    await tester.tap(find.text('Fetch Nearest 24h AED → Casualty'));
    await tester.pump(const Duration(milliseconds: 350));
    final ctrl = Get.find<AppController>();
    expect(ctrl.sosStage.value, SosFlowStage.navigatingToAed);
    expect(find.text('AED Retrieved'), findsOneWidget);

    // 4. Mark AED Retrieved -> Leg 2: Deliver to Casualty
    await tester.tap(find.text('AED Retrieved'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(ctrl.sosStage.value, SosFlowStage.navigatingToVictim);
    expect(find.text('Arrived'), findsOneWidget);

    // 5. Mark Arrived -> Thank You
    await tester.tap(find.text('Arrived'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(ctrl.sosStage.value, SosFlowStage.thankYou);
    expect(find.text('Thank you for stepping up!'), findsOneWidget);
  });
}
