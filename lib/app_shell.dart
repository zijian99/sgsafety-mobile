import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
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

  static const _pages = [
    SosPage(),
    AedMapPage(),
    CprGuidePage(),
    ProfilePage(),
  ];

  static const _titles = [
    'sgsafety',
    'AED Map',
    'CPR Guide',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final idx = controller.currentTabIndex.value;
      return Scaffold(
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
              Text(_titles[idx]),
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
        body: IndexedStack(
          index: idx,
          children: _pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: idx,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.miku100,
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
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded, color: AppColors.miku700),
              label: 'Profile',
            ),
          ],
        ),
      );
    });
  }
}
