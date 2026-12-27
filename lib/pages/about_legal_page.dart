import 'package:material_ui/material_ui.dart';
import 'package:sgsafety_mobile/theme/app_theme.dart';

/// 还原原版 Android AboutFragment 三栏结构：About Us / Terms of Use / Privacy Policy
class AboutLegalPage extends StatelessWidget {
  final int initialTab;

  const AboutLegalPage({super.key, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: initialTab.clamp(0, 2),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('About sgsafety'),
          bottom: const TabBar(
            labelColor: AppColors.miku700,
            unselectedLabelColor: AppColors.muted,
            indicatorColor: AppColors.miku500,
            tabs: [
              Tab(text: 'About Us'),
              Tab(text: 'Terms'),
              Tab(text: 'Privacy'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _AboutUsTab(),
            _TermsTab(),
            _PrivacyTab(),
          ],
        ),
      ),
    );
  }
}

class _AboutUsTab extends StatelessWidget {
  const _AboutUsTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Image.asset(AppAssets.heroResponder, height: 150, fit: BoxFit.contain),
        ),
        const SizedBox(height: 16),
        const Text(
          'sgsafety Mobile',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.ink),
        ),
        const SizedBox(height: 6),
        const Text(
          'Version 1.0.0 · Singapore Public Safety & AED Network',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Our Mission',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 8),
                Text(
                  'Originally built for NTU CZ2006 Software Engineering and re-engineered in Flutter, sgsafety helps Singapore residents locate nearby 24-hour AEDs, practice bystander CPR at 110 BPM, and coordinate 400m volunteer response drills.',
                  style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.5),
                ),
                SizedBox(height: 14),
                Text(
                  'Open Data & Maps',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 6),
                Text(
                  '• AED Registry: data.gov.sg (SCDF AED Locations) + verified Singapore landmark fallback\n'
                  '• Postal Geocoding: OneMap Singapore + 2-digit postal sector fallback\n'
                  '• Map Tiles: OpenStreetMap contributors via flutter_map',
                  style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.5),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TermsTab extends StatelessWidget {
  const _TermsTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Card(
          child: Padding(
            padding: EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Terms of Use & Emergency Disclaimer',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 12),
                Text(
                  '1. Not an Emergency Dispatch Replacement\n'
                  'sgsafety is an informational and preparedness tool. In any life-threatening medical emergency, active fire, or security incident in Singapore, always dial 995 (SCDF) or 999 (SPF) manually on your phone.\n\n'
                  '2. Safety Guard Against Accidental Calls\n'
                  'To protect users during testing and demonstrations, sgsafety never places automatic phone calls or sends real SMS messages to SCDF.\n\n'
                  '3. Data Accuracy\n'
                  'AED availability and building access hours rely on public open data and community updates. Always follow on-site building signage and SCDF dispatcher instructions.',
                  style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.55),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PrivacyTab extends StatelessWidget {
  const _PrivacyTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        Card(
          child: Padding(
            padding: EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy Policy',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
                SizedBox(height: 12),
                Text(
                  '1. Local-First Storage\n'
                  'In Demo Mode, your profile, CPR certificate metadata, emergency contact (ICE), and display preferences are stored locally on your device via SharedPreferences and can be cleared anytime via Reset Demo Data.\n\n'
                  '2. Location Usage\n'
                  'GPS coordinates are requested only when you tap Locate Me to rank nearby AEDs and render the 400m community radius. Coordinates are not shared with third-party advertisers.\n\n'
                  '3. Notifications\n'
                  'Local notification permissions are used solely to deliver simulated or subscribed 400m community alert banners when enabled in Settings.',
                  style: TextStyle(fontSize: 13, color: AppColors.muted, height: 1.55),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
