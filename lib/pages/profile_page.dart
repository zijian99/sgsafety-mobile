import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sgsafety_mobile/controllers/app_controller.dart';
import 'package:sgsafety_mobile/pages/about_legal_page.dart';
import 'package:sgsafety_mobile/theme/app_theme.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AppController controller = Get.find<AppController>();

  void _openAboutPage([int initialTab = 0]) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, _, _) => AboutLegalPage(initialTab: initialTab),
        transitionsBuilder: (_, animation, _, child) {
          final slide = Tween<Offset>(
            begin: const Offset(0.08, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
      ),
    );
  }

  Future<void> _openEditEmailSheet() async {
    final current = controller.userProfile.value;
    final emailCtrl = TextEditingController(text: current.email);
    String? err;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(ctx).bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Edit Email', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: 'Email Address', errorText: err),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final next = emailCtrl.text.trim();
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(next)) {
                      setSheet(() => err = 'Enter a valid email address.');
                      return;
                    }
                    await controller.updateProfile(current.copyWith(email: next));
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Email updated.')),
                    );
                  },
                  child: const Text('Save Email'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    emailCtrl.dispose();
  }

  Future<void> _openEditContactSheet() async {
    final current = controller.userProfile.value;
    final phoneCtrl = TextEditingController(text: current.contactNumber);
    final otpCtrl = TextEditingController();
    var otpSent = false;
    String? err;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(ctx).bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Change Contact Number',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              const Text(
                'Singapore 8-digit mobile number with Demo OTP verification.',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      maxLength: 8,
                      decoration: InputDecoration(
                        counterText: '',
                        prefixText: '+65 ',
                        labelText: 'Mobile Number',
                        errorText: err,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {
                      final digits = phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
                      if (!RegExp(r'^[89]\d{7}$').hasMatch(digits)) {
                        setSheet(() => err = 'Enter an 8-digit SG mobile (8/9xxxxxxx).');
                        return;
                      }
                      setSheet(() {
                        err = null;
                        otpSent = true;
                        otpCtrl.text = '123456';
                      });
                    },
                    child: Text(otpSent ? 'Resend' : 'Send OTP'),
                  ),
                ],
              ),
              if (otpSent) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: otpCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    counterText: '',
                    labelText: '6-digit Verification Code (Demo: 123456)',
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final digits = phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
                    if (!RegExp(r'^[89]\d{7}$').hasMatch(digits)) {
                      setSheet(() => err = 'Enter an 8-digit SG mobile starting with 8 or 9.');
                      return;
                    }
                    if (!otpSent || otpCtrl.text.trim().length != 6) {
                      setSheet(() => err = 'Tap Send OTP and verify the 6-digit code first.');
                      return;
                    }
                    await controller.updateProfile(current.copyWith(contactNumber: digits));
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Contact number verified & saved.')),
                    );
                  },
                  child: const Text('Verify & Save Number'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    phoneCtrl.dispose();
    otpCtrl.dispose();
  }

  Future<void> _openChangePasswordSheet() async {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? err;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(ctx).bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Change Password',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: oldCtrl,
                obscureText: true,
                maxLength: 128,
                decoration: const InputDecoration(counterText: '', labelText: 'Current Password'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: newCtrl,
                obscureText: true,
                maxLength: 128,
                decoration: const InputDecoration(
                  counterText: '',
                  labelText: 'New Password (8+ chars)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: confirmCtrl,
                obscureText: true,
                maxLength: 128,
                decoration: InputDecoration(
                  counterText: '',
                  labelText: 'Confirm New Password',
                  errorText: err,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final oldPwd = oldCtrl.text;
                    final nextPwd = newCtrl.text;
                    final confirmPwd = confirmCtrl.text;
                    final emailPrefix =
                        controller.userProfile.value.email.split('@').first.toLowerCase();

                    if (oldPwd.isEmpty) {
                      setSheet(() => err = 'Enter your current password.');
                      return;
                    }
                    if (nextPwd.length < 8) {
                      setSheet(() => err = 'New password must be at least 8 characters.');
                      return;
                    }
                    if (nextPwd == oldPwd) {
                      setSheet(() => err = 'New password must differ from current password.');
                      return;
                    }
                    if (emailPrefix.isNotEmpty && nextPwd.toLowerCase().contains(emailPrefix)) {
                      setSheet(() => err = 'Password cannot contain your email prefix.');
                      return;
                    }
                    if (nextPwd != confirmPwd) {
                      setSheet(() => err = 'Passwords do not match.');
                      return;
                    }
                    oldCtrl.clear();
                    newCtrl.clear();
                    confirmCtrl.clear();
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Password updated (Demo session).')),
                    );
                  },
                  child: const Text('Update Password'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    oldCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
  }

  Future<void> _openEditCertSheet() async {
    final current = controller.certificate.value;
    final idCtrl = TextEditingController(text: current.certificateId);
    final providerCtrl = TextEditingController(text: current.provider);
    final expiryCtrl = TextEditingController(text: current.expiryDate);
    var certified = current.isCertified;
    String? err;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(ctx).bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Update CPR / BCLS Certificate',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('CPR + AED Certified Volunteer'),
                value: certified,
                onChanged: (v) => setSheet(() => certified = v),
              ),
              TextField(
                controller: idCtrl,
                decoration: const InputDecoration(labelText: 'Certificate ID'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: providerCtrl,
                decoration: const InputDecoration(labelText: 'Issuing Organisation'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: expiryCtrl,
                decoration: InputDecoration(
                  labelText: 'Expiry Date (YYYY-MM-DD, must be future)',
                  errorText: err,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today_rounded, size: 18),
                    onPressed: () async {
                      final tomorrow = DateTime.now().add(const Duration(days: 1));
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: DateTime.tryParse(expiryCtrl.text) ??
                            DateTime.now().add(const Duration(days: 365)),
                        firstDate: tomorrow,
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) {
                        final formatted =
                            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                        setSheet(() {
                          expiryCtrl.text = formatted;
                          err = null;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final parsed = DateTime.tryParse(expiryCtrl.text.trim());
                    final today = DateTime.now();
                    final todayDate = DateTime(today.year, today.month, today.day);
                    if (parsed == null || !parsed.isAfter(todayDate)) {
                      setSheet(() => err = 'Please select a valid future expiry date.');
                      return;
                    }
                    await controller.updateCertificate(
                      current.copyWith(
                        isCertified: certified,
                        certificateId: idCtrl.text.trim(),
                        provider: providerCtrl.text.trim(),
                        expiryDate: expiryCtrl.text.trim(),
                      ),
                    );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('CPR certificate saved.')),
                    );
                  },
                  child: const Text('Save Certificate'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    idCtrl.dispose();
    providerCtrl.dispose();
    expiryCtrl.dispose();
  }

  Future<void> _openIceContactSheet() async {
    final current = controller.userProfile.value;
    final nameCtrl = TextEditingController(text: current.iceContactName);
    final phoneCtrl = TextEditingController(text: current.iceContactPhone);
    String? err;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(ctx).bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Emergency Contact (ICE)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Contact Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                maxLength: 8,
                decoration: InputDecoration(
                  counterText: '',
                  prefixText: '+65 ',
                  labelText: 'SG Mobile Number',
                  errorText: err,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final digits = phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
                    if (!RegExp(r'^[689]\d{7}$').hasMatch(digits)) {
                      setSheet(() => err = 'Enter an 8-digit Singapore phone number.');
                      return;
                    }
                    await controller.updateProfile(
                      current.copyWith(
                        iceContactName: nameCtrl.text.trim(),
                        iceContactPhone: digits,
                      ),
                    );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Emergency contact updated.')),
                    );
                  },
                  child: const Text('Save ICE Contact'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final profile = controller.userProfile.value;
      final cert = controller.certificate.value;

      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // 顶部志愿者概览卡
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.miku50, Colors.white],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.miku200),
            ),
            child: Row(
              children: [
                Image.asset(AppAssets.roleCitizen, height: 78, fit: BoxFit.contain),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.displayName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${profile.district} · +65 ${profile.contactNumber}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _MiniTag(
                            label: cert.isCertified ? 'CPR Certified' : 'Unverified CPR',
                            bg: cert.isCertified
                                ? const Color(0xFFECFDF5)
                                : const Color(0xFFFFFBEB),
                            fg: cert.isCertified ? AppColors.okEmerald : AppColors.warningAmber,
                          ),
                          _MiniTag(
                            label: '${profile.completedDrills} missions',
                            bg: Colors.white,
                            fg: AppColors.miku700,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 分组 1：账号与 CPR 证书（1:1 还原原版 Android ManageProfileFragment 4 项）
          const _SectionTitle('Account & Certification'),
          Card(
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.verified_rounded,
                  iconColor: AppColors.okEmerald,
                  title: 'CPR / BCLS Certificate',
                  subtitle: '${cert.certificateId} · Exp ${cert.expiryDate}',
                  onTap: _openEditCertSheet,
                ),
                const Divider(height: 1, indent: 54),
                _SettingsTile(
                  icon: Icons.mail_outline_rounded,
                  iconColor: AppColors.miku600,
                  title: 'Edit Email',
                  subtitle: profile.email,
                  onTap: _openEditEmailSheet,
                ),
                const Divider(height: 1, indent: 54),
                _SettingsTile(
                  icon: Icons.phone_android_rounded,
                  iconColor: AppColors.miku600,
                  title: 'Contact Number',
                  subtitle: '+65 ${profile.contactNumber} (OTP verified)',
                  onTap: _openEditContactSheet,
                ),
                const Divider(height: 1, indent: 54),
                _SettingsTile(
                  icon: Icons.lock_outline_rounded,
                  iconColor: AppColors.ink,
                  title: 'Change Password',
                  subtitle: 'Update login password',
                  onTap: _openChangePasswordSheet,
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 分组 2：400m 互助推送与 ICE 紧急联系人
          const _SectionTitle('Alerts & Emergency Contact'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Nearby Volunteer Alerts',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Receive high-priority distress notifications nearby',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    value: profile.alertsEnabled,
                    onChanged: (v) => controller.updateProfile(profile.copyWith(alertsEnabled: v)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Alert Radius',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.muted),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: 400, label: Text('400m')),
                        ButtonSegment(value: 800, label: Text('800m')),
                        ButtonSegment(value: 1000, label: Text('1 km')),
                      ],
                      selected: {profile.alertRadiusMeters},
                      onSelectionChanged: (sel) => controller.updateProfile(
                        profile.copyWith(alertRadiusMeters: sel.first),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final msg = await controller.sendNearbyAlertPush(delayed: true);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                      },
                      icon: const Icon(Icons.notifications_active_outlined, size: 18),
                      label: const Text('Send Test Notification (3s delay)'),
                    ),
                  ),
                  const Divider(height: 22),
                  _SettingsTile(
                    contentPadding: EdgeInsets.zero,
                    icon: Icons.contact_emergency_outlined,
                    iconColor: AppColors.emergencyCoral,
                    title: 'Emergency Contact (ICE)',
                    subtitle: '${profile.iceContactName} · +65 ${profile.iceContactPhone}',
                    onTap: _openIceContactSheet,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // 分组 3：显示与无障碍
          const _SectionTitle('Display & Accessibility'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<double>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: 1.0, label: Text('Normal')),
                        ButtonSegment(value: 1.12, label: Text('Large')),
                        ButtonSegment(value: 1.24, label: Text('XL')),
                      ],
                      selected: {controller.fontScale.value},
                      onSelectionChanged: (sel) => controller.setFontScale(sel.first),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'High Contrast Borders',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    value: controller.highContrast.value,
                    onChanged: controller.toggleHighContrast,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // 分组 4：About / Terms / Privacy（还原原版 AboutFragment）与重置
          const _SectionTitle('About & Legal'),
          Card(
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.info_outline_rounded,
                  iconColor: AppColors.miku600,
                  title: 'About sgsafety',
                  subtitle: 'Mission, open data & version 1.0.0',
                  onTap: () => _openAboutPage(0),
                ),
                const Divider(height: 1, indent: 54),
                _SettingsTile(
                  icon: Icons.description_outlined,
                  iconColor: AppColors.muted,
                  title: 'Terms of Use & Privacy Policy',
                  subtitle: 'Emergency disclaimer & local-first privacy',
                  onTap: () => _openAboutPage(1),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await controller.resetDemoData();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Demo profile, alerts & settings reset.')),
                    );
                  },
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: const Text('Reset Demo'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFFF1F4),
                    foregroundColor: AppColors.emergencyDark,
                  ),
                  onPressed: () async {
                    await controller.signOut();
                  },
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: const Text('Sign Out'),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: AppColors.miku700,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final EdgeInsetsGeometry? contentPadding;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: contentPadding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, color: AppColors.muted),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.subtle),
      onTap: onTap,
    );
  }
}

class _MiniTag extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _MiniTag({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}
