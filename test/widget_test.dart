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

  testWidgets('renders SOS home and supports simulated 400m volunteer alert flow', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const SgSafetyMobileApp());
    await tester.pumpAndSettle();

    expect(find.text('sgsafety'), findsOneWidget);
    expect(find.text('SOS DRILL'), findsOneWidget);
    expect(find.text('Simulate Nearby Alert'), findsOneWidget);

    await tester.tap(find.text('Simulate Nearby Alert'));
    await tester.pumpAndSettle();

    expect(find.text('400m NEARBY ALERT'), findsOneWidget);
    expect(find.text('Fetch Nearest 24h AED'), findsOneWidget);
    expect(find.text('Go Directly to Start CPR'), findsOneWidget);

    final ctrl = Get.find<AppController>();
    expect(ctrl.sosStage.value, SosFlowStage.incomingAlert);
  });
}
