import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:sgsafety_mobile/controllers/app_controller.dart';
import 'package:sgsafety_mobile/theme/app_theme.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AppController controller = Get.find<AppController>();

  Future<void> _openEditCertSheet() async {
    final current = controller.certificate.value;
    final idCtrl = TextEditingController(text: current.certificateId);
    final providerCtrl = TextEditingController(text: current.provider);
    final expiryCtrl = TextEditingController(text: current.expiryDate);
    var certified = current.isCertified;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.viewInsetsOf(ctx).bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Update CPR / BCLS Certificate',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('CPR + AED Certified Volunteer'),
                    value: certified,
                    onChanged: (v) => setSheetState(() => certified = v),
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
                    decoration: const InputDecoration(labelText: 'Expiry Date (YYYY-MM-DD)'),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        await controller.updateCertificate(
                          current.copyWith(
                            isCertified: certified,
                            certificateId: idCtrl.text.trim(),
                            provider: providerCtrl.text.trim(),
                            expiryDate: expiryCtrl.text.trim(),
                          ),
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                      child: const Text('Save Certificate'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    idCtrl.dispose();
    providerCtrl.dispose();
    expiryCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final profile = controller.userProfile.value;
      final cert = controller.certificate.value;

      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          // 个人资料卡片
          Container(
            padding: const EdgeInsets.all(18),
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
                Image.asset(AppAssets.roleCitizen, height: 84, fit: BoxFit.contain),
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
                        '${profile.district} · S${profile.postalCode}',
                        style: const TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: AppColors.miku200),
                        ),
                        child: Text(
                          '${profile.completedDrills} drills completed',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.miku700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // CPR 证书状态卡（还原原版 UpdateCPRActivity）
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_rounded, color: AppColors.okEmerald),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'CPR + AED Certification',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                      ),
                      TextButton(
                        onPressed: _openEditCertSheet,
                        child: const Text('Update'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(label: 'Status', value: cert.isCertified ? 'Verified Active' : 'Not Declared'),
                  _InfoRow(label: 'Certificate ID', value: cert.certificateId),
                  _InfoRow(label: 'Issued By', value: cert.provider),
                  _InfoRow(label: 'Valid Until', value: cert.expiryDate),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 无障碍与 Demo 重置设置
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Display & Demo Controls',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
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
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('High Contrast Borders'),
                    value: controller.highContrast.value,
                    onChanged: controller.toggleHighContrast,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await controller.resetDemoData();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Demo profile & settings reset.')),
                        );
                      },
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text('Reset Demo Data'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
