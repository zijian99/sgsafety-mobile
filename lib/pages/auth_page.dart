import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sgsafety_mobile/controllers/app_controller.dart';
import 'package:sgsafety_mobile/theme/app_theme.dart';

/// 极简清爽登录 / 注册 / 找回密码页，采用柔灰填充输入框与滑动胶囊切换器
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final AppController controller = Get.find<AppController>();

  bool _isRegister = false;
  bool _obscurePwd = true;
  bool _submitting = false;
  String? _error;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _pwdCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _autoFillDemo() {
    setState(() {
      _isRegister = false;
      _error = null;
      _emailCtrl.text = 'volunteer@sgsafety.sg';
      _pwdCtrl.text = 'SafetyDemo2026!';
    });
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      String? err;
      if (_isRegister) {
        err = await controller.registerAccount(
          displayName: _nameCtrl.text,
          email: _emailCtrl.text,
          contactNumber: _phoneCtrl.text,
          password: _pwdCtrl.text,
          confirmPassword: _confirmCtrl.text,
        );
      } else {
        err = await controller.signIn(
          email: _emailCtrl.text,
          password: _pwdCtrl.text,
        );
      }
      if (err != null) {
        if (mounted) setState(() => _error = err);
      } else {
        _pwdCtrl.clear();
        _confirmCtrl.clear();
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _openForgotPasswordSheet() async {
    final resetCtrl = TextEditingController(text: _emailCtrl.text);
    String? sheetErr;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(22, 22, 22, MediaQuery.viewInsetsOf(ctx).bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Reset Password',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.ink),
              ),
              const SizedBox(height: 6),
              const Text(
                'Enter your registered email and we will send a recovery link.',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              _LabeledField(
                label: 'Email Address',
                child: TextField(
                  controller: resetCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(fontSize: 14, color: AppColors.ink),
                  decoration: InputDecoration(
                    hintText: 'volunteer@sgsafety.sg',
                    errorText: sheetErr,
                    prefixIcon: const Icon(Icons.mail_outline_rounded, size: 18),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final mail = resetCtrl.text.trim();
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(mail)) {
                      setSheet(() => sheetErr = 'Enter a valid email address.');
                      return;
                    }
                    Navigator.of(ctx).pop();
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('If this account exists, a reset link has been sent.'),
                      ),
                    );
                  },
                  child: const Text('Send Reset Link'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    resetCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.28, 1.0],
            colors: [Color(0xFFF0FCFE), Colors.white, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            children: [
              // 顶部品牌标识
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.miku300, AppColors.miku600],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 9),
                  const Text(
                    'sgsafety',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                      letterSpacing: -0.4,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 标题区 + 轻盈插画
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isRegister ? 'Create account' : 'Welcome back',
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isRegister
                              ? 'Join Singapore 400m AED & CPR volunteers.'
                              : 'Sign in for AED radar, 400m alerts & CPR tools.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Image.asset(AppAssets.authWelcome, height: 96, fit: BoxFit.contain),
                ],
              ),

              const SizedBox(height: 22),

              // 滑动胶囊切换器（替换默认带灰框的 SegmentedButton）
              _AuthModeTabs(
                isRegister: _isRegister,
                onChanged: (next) => setState(() {
                  _isRegister = next;
                  _error = null;
                }),
              ),

              const SizedBox(height: 22),

              // 表单本体（去掉双层外框，顶部清晰标签 + 柔灰填充输入）
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                child: Column(
                  key: ValueKey(_isRegister),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isRegister) ...[
                      _LabeledField(
                        label: 'Full Name',
                        child: TextField(
                          controller: _nameCtrl,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(fontSize: 14, color: AppColors.ink),
                          decoration: const InputDecoration(
                            hintText: 'Wei Ming Tan',
                            prefixIcon: Icon(Icons.person_outline_rounded, size: 18),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    _LabeledField(
                      label: 'Email',
                      child: TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(fontSize: 14, color: AppColors.ink),
                        decoration: const InputDecoration(
                          hintText: 'volunteer@sgsafety.sg',
                          prefixIcon: Icon(Icons.mail_outline_rounded, size: 18),
                        ),
                      ),
                    ),
                    if (_isRegister) ...[
                      const SizedBox(height: 14),
                      _LabeledField(
                        label: 'SG Mobile Number',
                        child: TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          maxLength: 8,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(fontSize: 14, color: AppColors.ink),
                          decoration: const InputDecoration(
                            counterText: '',
                            prefixText: '+65 ',
                            prefixStyle: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                            hintText: '91234567',
                            prefixIcon: Icon(Icons.phone_android_rounded, size: 18),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    _LabeledField(
                      label: _isRegister ? 'Password (8+ characters)' : 'Password',
                      trailing: !_isRegister
                          ? GestureDetector(
                              onTap: _openForgotPasswordSheet,
                              child: const Text(
                                'Forgot?',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.miku700,
                                ),
                              ),
                            )
                          : null,
                      child: TextField(
                        controller: _pwdCtrl,
                        obscureText: _obscurePwd,
                        maxLength: 128,
                        style: const TextStyle(fontSize: 14, color: AppColors.ink),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'Enter your password',
                          prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => _obscurePwd = !_obscurePwd),
                            icon: Icon(
                              _obscurePwd
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_isRegister) ...[
                      const SizedBox(height: 14),
                      _LabeledField(
                        label: 'Confirm Password',
                        child: TextField(
                          controller: _confirmCtrl,
                          obscureText: _obscurePwd,
                          maxLength: 128,
                          style: const TextStyle(fontSize: 14, color: AppColors.ink),
                          decoration: const InputDecoration(
                            counterText: '',
                            hintText: 'Re-enter your password',
                            prefixIcon: Icon(Icons.lock_reset_rounded, size: 18),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    if (_error != null) ...[
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1F4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFCDD9)),
                        ),
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.emergencyDark,
                          ),
                        ),
                      ),
                    ],
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        onPressed: _submitting ? null : _submit,
                        child: Text(
                          _submitting
                              ? 'Please wait…'
                              : (_isRegister ? 'Create Account' : 'Sign In'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 分割线 + 零门槛 Demo 快捷入口
              const Row(
                children: [
                  Expanded(child: Divider(color: Color(0xFFE2EBF0))),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'or try demo',
                      style: TextStyle(fontSize: 12, color: AppColors.subtle),
                    ),
                  ),
                  Expanded(child: Divider(color: Color(0xFFE2EBF0))),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _autoFillDemo,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFDCE7EE)),
                        foregroundColor: AppColors.ink,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      icon: const Icon(Icons.auto_fix_high_rounded, size: 16, color: AppColors.muted),
                      label: const Text('Auto-fill Demo'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: controller.signInAsDemo,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.miku50,
                        foregroundColor: AppColors.miku700,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      icon: const Icon(Icons.bolt_rounded, size: 16),
                      label: const Text('Quick Enter'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              const Text(
                'Demo session stays local on device. For real emergencies in Singapore, dial 995 (SCDF) or 999 (SPF).',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppColors.subtle, height: 1.45),
              ),
            ],
          ),
        ),
      ),
    ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget? trailing;
  final Widget child;

  const _LabeledField({
    required this.label,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _AuthModeTabs extends StatelessWidget {
  final bool isRegister;
  final ValueChanged<bool> onChanged;

  const _AuthModeTabs({
    required this.isRegister,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF4F7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: isRegister ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x120F172A),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(false),
                  child: Center(
                    child: Text(
                      'Sign In',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: !isRegister ? AppColors.ink : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(true),
                  child: Center(
                    child: Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isRegister ? AppColors.ink : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
