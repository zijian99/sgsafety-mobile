import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sgsafety_mobile/controllers/app_controller.dart';
import 'package:sgsafety_mobile/theme/app_theme.dart';

/// 还原原版 LoginActivity + Register + ForgetPasswordActivity，配初音水蓝清爽视觉与一键 Demo 登入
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
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.viewInsetsOf(ctx).bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Reset Password',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              const Text(
                'Enter your registered email and we will send a recovery link.',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: resetCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  errorText: sheetErr,
                ),
              ),
              const SizedBox(height: 16),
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE7FAFD), Color(0xFFF5FCFE), Colors.white],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
            children: [
              // 顶部品牌与漂浮欢迎 Chibi
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.miku300, AppColors.miku600],
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'sgsafety',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                      letterSpacing: -0.4,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isRegister ? 'Join the 400m network' : 'Welcome back',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isRegister
                              ? 'Register your volunteer profile and CPR readiness in seconds.'
                              : 'Sign in for Singapore AED radar, 400m alerts & CPR tools.',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Image.asset(AppAssets.authWelcome, height: 112, fit: BoxFit.contain),
                ],
              ),

              const SizedBox(height: 18),

              // Sign In / Create Account 切换胶囊
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: false, label: Text('Sign In')),
                    ButtonSegment(value: true, label: Text('Create Account')),
                  ],
                  selected: {_isRegister},
                  onSelectionChanged: (sel) => setState(() {
                    _isRegister = sel.first;
                    _error = null;
                  }),
                ),
              ),

              const SizedBox(height: 16),

              // 表单卡片
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Column(
                      key: ValueKey(_isRegister),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_isRegister) ...[
                          TextField(
                            controller: _nameCtrl,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            hintText: 'volunteer@sgsafety.sg',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                        ),
                        if (_isRegister) ...[
                          const SizedBox(height: 12),
                          TextField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            maxLength: 8,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              counterText: '',
                              prefixText: '+65 ',
                              labelText: 'SG Mobile Number',
                              prefixIcon: Icon(Icons.phone_android_rounded),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TextField(
                          controller: _pwdCtrl,
                          obscureText: _obscurePwd,
                          maxLength: 128,
                          decoration: InputDecoration(
                            counterText: '',
                            labelText: _isRegister ? 'Password (8+ chars)' : 'Password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => _obscurePwd = !_obscurePwd),
                              icon: Icon(
                                _obscurePwd
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        if (_isRegister) ...[
                          const SizedBox(height: 12),
                          TextField(
                            controller: _confirmCtrl,
                            obscureText: _obscurePwd,
                            maxLength: 128,
                            decoration: const InputDecoration(
                              counterText: '',
                              labelText: 'Confirm Password',
                              prefixIcon: Icon(Icons.lock_reset_rounded),
                            ),
                          ),
                        ],
                        if (!_isRegister) ...[
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _openForgotPasswordSheet,
                              child: const Text(
                                'Forgot password?',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ] else
                          const SizedBox(height: 14),
                        if (_error != null) ...[
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(10),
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
                          child: FilledButton(
                            onPressed: _submitting ? null : _submit,
                            child: Text(
                              _submitting
                                  ? 'Please wait…'
                                  : (_isRegister ? 'Create Volunteer Account' : 'Sign In'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // 零门槛体验：一键填入 Demo 凭证或直接以 Demo 志愿者进入
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _autoFillDemo,
                      icon: const Icon(Icons.auto_fix_high_rounded, size: 17),
                      label: const Text('Auto-fill Demo'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: controller.signInAsDemo,
                      icon: const Icon(Icons.bolt_rounded, size: 17),
                      label: const Text('Quick Enter'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Text(
                'Demo credentials stay stored locally on device. For real emergencies in Singapore, dial 995 (SCDF) or 999 (SPF).',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppColors.subtle, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
