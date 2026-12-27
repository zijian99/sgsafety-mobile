import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sgsafety_mobile/app_shell.dart';
import 'package:sgsafety_mobile/controllers/app_controller.dart';
import 'package:sgsafety_mobile/pages/auth_page.dart';
import 'package:sgsafety_mobile/pages/splash_page.dart';
import 'package:sgsafety_mobile/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put<AppController>(AppController(), permanent: true);
  runApp(const SgSafetyMobileApp());
}

class SgSafetyMobileApp extends StatefulWidget {
  final bool skipSplash;

  const SgSafetyMobileApp({super.key, this.skipSplash = false});

  @override
  State<SgSafetyMobileApp> createState() => _SgSafetyMobileAppState();
}

class _SgSafetyMobileAppState extends State<SgSafetyMobileApp> {
  late bool _showSplash;

  @override
  void initState() {
    super.initState();
    _showSplash = !widget.skipSplash;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AppController>();

    return Obx(() {
      final scale = controller.fontScale.value;
      final highContrast = controller.highContrast.value;
      final signedIn = controller.isSignedIn.value;

      Widget rootScreen;
      if (_showSplash) {
        rootScreen = SplashPage(
          key: const ValueKey('screen-splash'),
          onFinished: () {
            if (mounted) setState(() => _showSplash = false);
          },
        );
      } else if (!signedIn) {
        rootScreen = const AuthPage(key: ValueKey('screen-auth'));
      } else {
        rootScreen = const AppShell(key: ValueKey('screen-shell'));
      }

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

          // 桌面宽屏预览时居中展示为标准 420px 手机容器，移动端真机全屏铺满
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
        home: AnimatedSwitcher(
          duration: const Duration(milliseconds: 340),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: rootScreen,
        ),
      );
    });
  }
}
