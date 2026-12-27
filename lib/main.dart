import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:sgsafety_mobile/app_shell.dart';
import 'package:sgsafety_mobile/controllers/app_controller.dart';
import 'package:sgsafety_mobile/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put<AppController>(AppController(), permanent: true);
  runApp(const SgSafetyMobileApp());
}

class SgSafetyMobileApp extends StatelessWidget {
  const SgSafetyMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AppController>();

    return Obx(() {
      final scale = controller.fontScale.value;
      final highContrast = controller.highContrast.value;

      return MaterialApp(
        title: 'sgsafety',
        debugShowCheckedModeBanner: false,
        theme: buildSgSafetyTheme(highContrast: highContrast),
        builder: (context, child) {
          final scaled = MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
            ),
            child: child ?? const SizedBox.shrink(),
          );

          // 桌面宽屏预览时居中展示为标准 430px 手机容器，移动端真机全屏铺满
          if (kIsWeb) {
            return LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth <= 520) return scaled;
                return ColoredBox(
                  color: const Color(0xFFE7F8FB),
                  child: Center(
                    child: Container(
                      width: 420,
                      height: constraints.maxHeight.clamp(680.0, 900.0),
                      margin: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x280EA5BE),
                            blurRadius: 36,
                            offset: Offset(0, 18),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: scaled,
                    ),
                  ),
                );
              },
            );
          }

          return scaled;
        },
        home: const AppShell(),
      );
    });
  }
}
