import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sgsafety_mobile/controllers/app_controller.dart';
import 'package:sgsafety_mobile/pages/aed_map_page.dart';
import 'package:sgsafety_mobile/pages/cpr_guide_page.dart';
import 'package:sgsafety_mobile/pages/profile_page.dart';
import 'package:sgsafety_mobile/pages/sos_page.dart';
import 'package:sgsafety_mobile/theme/app_theme.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final AppController controller = Get.find<AppController>();

  static const _titles = [
    'sgsafety',
    'AED Map',
    'CPR Guide',
    'Settings',
  ];

  Widget _buildTabPage(int idx) {
    switch (idx) {
      case 0:
        return const SosPage(key: ValueKey('tab-sos'));
      case 1:
        return const AedMapPage(key: ValueKey('tab-map'));
      case 2:
        return const CprGuidePage(key: ValueKey('tab-cpr'));
      default:
        return const ProfilePage(key: ValueKey('tab-settings'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final idx = controller.currentTabIndex.value;
      final banner = controller.inAppPushBanner.value;

      return Stack(
        children: [
          Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.miku300, AppColors.miku600],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      _titles[idx],
                      key: ValueKey(_titles[idx]),
                    ),
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: TextButton.icon(
                    onPressed: () {
                      controller.currentTabIndex.value = 2;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Singapore 995 (SCDF) — Demo guard active, no real call placed.',
                          ),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFFFF1F4),
                      foregroundColor: AppColors.emergencyDark,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                    ),
                    icon: const Icon(Icons.phone_in_talk_rounded, size: 15),
                    label: const Text('995', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: Container(
                  height: 2,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.miku300, AppColors.miku500, Color(0xFF38BDF8)],
                    ),
                  ),
                ),
              ),
            ),
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: const Offset(0, 0.025),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: slide, child: child),
                );
              },
              child: _buildTabPage(idx),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: idx,
              backgroundColor: Colors.white,
              indicatorColor: AppColors.miku100,
              animationDuration: const Duration(milliseconds: 280),
              onDestinationSelected: (next) => controller.currentTabIndex.value = next,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.emergency_share_outlined),
                  selectedIcon: Icon(Icons.emergency_share_rounded, color: AppColors.miku700),
                  label: 'SOS',
                ),
                NavigationDestination(
                  icon: Icon(Icons.map_outlined),
                  selectedIcon: Icon(Icons.map_rounded, color: AppColors.miku700),
                  label: 'AED Map',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_outline_rounded),
                  selectedIcon: Icon(Icons.favorite_rounded, color: AppColors.miku700),
                  label: 'CPR',
                ),
                NavigationDestination(
                  icon: Icon(Icons.tune_outlined),
                  selectedIcon: Icon(Icons.tune_rounded, color: AppColors.miku700),
                  label: 'Settings',
                ),
              ],
            ),
          ),

          // 顶部仿真系统通知横幅（Web 端及前台点击可直达接单确认页）
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            top: banner != null ? 10 : -140,
            left: 12,
            right: 12,
            child: SafeArea(
              bottom: false,
              child: banner == null
                  ? const SizedBox.shrink()
                  : Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: controller.tapInAppPushBanner,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.ink.withValues(alpha: 0.96),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.emergencyCoral.withValues(alpha: 0.7),
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x330F172A),
                                blurRadius: 24,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.emergencyCoral,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.notifications_active_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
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
                                            banner.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        const Text(
                                          'now',
                                          style: TextStyle(color: Colors.white60, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      banner.body,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: controller.dismissInAppPushBanner,
                                icon: const Icon(Icons.close_rounded, color: Colors.white60, size: 18),
                                tooltip: 'Dismiss',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      );
    });
  }
}
