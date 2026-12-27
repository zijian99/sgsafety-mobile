import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sgsafety_mobile/theme/app_theme.dart';

class _CprStep {
  final String code;
  final String title;
  final String body;
  final String tip;

  const _CprStep({
    required this.code,
    required this.title,
    required this.body,
    required this.tip,
  });
}

const List<_CprStep> _steps = [
  _CprStep(
    code: '1 · Danger & Response',
    title: 'Check safety & tap shoulders',
    body: 'Confirm scene safety, tap shoulders firmly, shout "Are you OK?", and check normal breathing for up to 10 seconds.',
    tip: 'Occasional gasping is NOT normal breathing — treat as cardiac arrest.',
  ),
  _CprStep(
    code: '2 · Shout & 995',
    title: 'Dial 995 & send for AED',
    body: 'Put SCDF 995 on speakerphone, state building name and 6-digit Singapore postal code, and direct someone to grab the nearest 24h AED.',
    tip: 'Stay on speakerphone so SCDF dispatchers can count compressions with you.',
  ),
  _CprStep(
    code: '3 · Compressions',
    title: 'Push hard & fast (100–120/min)',
    body: 'Interlock hands at the lower half of the breastbone. Push 4–6 cm deep allowing full chest recoil between compressions.',
    tip: 'Use the 110 BPM visual metronome below to maintain a steady rhythm.',
  ),
  _CprStep(
    code: '4 · Attach AED',
    title: 'Power on & stick pads firmly',
    body: 'Bare and dry the chest, place pads on upper right chest and lower left side, and shout "Clear!" during rhythm analysis.',
    tip: 'An AED will only advise a shock when a shockable rhythm is detected.',
  ),
  _CprStep(
    code: '5 · Shock & Resume',
    title: 'Deliver shock & continue CPR',
    body: 'Confirm nobody is touching the casualty, press the flashing Shock button if advised, and resume compressions immediately.',
    tip: 'Do not remove AED pads until SCDF paramedics take over.',
  ),
];

class CprGuidePage extends StatefulWidget {
  const CprGuidePage({super.key});

  @override
  State<CprGuidePage> createState() => _CprGuidePageState();
}

class _CprGuidePageState extends State<CprGuidePage> {
  int _stepIdx = 0;
  bool _metronomeOn = false;
  bool _pulseBig = false;
  int _beatCount = 0;
  Timer? _beatTimer;

  @override
  void dispose() {
    _beatTimer?.cancel();
    super.dispose();
  }

  void _toggleMetronome() {
    if (_metronomeOn) {
      _beatTimer?.cancel();
      setState(() {
        _metronomeOn = false;
        _pulseBig = false;
      });
      return;
    }

    // 110 BPM = 每 545 ms 一次胸外按压节拍
    setState(() {
      _metronomeOn = true;
      _beatCount = 0;
    });
    _beatTimer = Timer.periodic(const Duration(milliseconds: 545), (_) {
      if (!mounted) return;
      setState(() {
        _beatCount++;
        _pulseBig = true;
      });
      Future.delayed(const Duration(milliseconds: 180), () {
        if (mounted) setState(() => _pulseBig = false);
      });
    });
  }

  void _showSafeHotlineNotice(String number, String agency) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$number ($agency) — Demo safety guard active. Dial manually on your phone in a real emergency.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_stepIdx];
    final progress = (_stepIdx + 1) / _steps.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        // 110 BPM 胸外按压视觉节拍器卡片
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE7FAFD), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.miku200),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _metronomeOn
                      ? (_pulseBig ? AppColors.emergencyCoral : AppColors.miku500)
                      : AppColors.miku100,
                ),
                child: Icon(
                  Icons.favorite_rounded,
                  color: _metronomeOn ? Colors.white : AppColors.miku700,
                  size: _pulseBig ? 34 : 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '110 BPM CPR Metronome',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _metronomeOn
                          ? 'Push on every pulse · $_beatCount compressions'
                          : 'Visual guide for SRFAC 100–120/min compressions',
                      style: const TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: _toggleMetronome,
                style: FilledButton.styleFrom(
                  backgroundColor: _metronomeOn ? AppColors.ink : AppColors.miku600,
                ),
                child: Text(_metronomeOn ? 'Stop' : 'Start'),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // 5 步互动 CPR 卡片
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      step.code,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.miku700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_stepIdx + 1} / ${_steps.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: AppColors.miku100,
                    color: AppColors.miku500,
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.05, 0),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey(step.code),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        step.body,
                        style: const TextStyle(fontSize: 14, color: AppColors.muted, height: 1.5),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Text(
                          step.tip,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _stepIdx > 0 ? () => setState(() => _stepIdx--) : null,
                        child: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed:
                            _stepIdx < _steps.length - 1 ? () => setState(() => _stepIdx++) : null,
                        child: const Text('Next Step'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 18),

        // 新加坡安全热线参考（防误拨，仅展示提示）
        const Text(
          'Singapore Emergency Hotlines',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.ink),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _HotlineCard(
                number: '995',
                label: 'SCDF Ambulance',
                color: AppColors.emergencyCoral,
                onTap: () => _showSafeHotlineNotice('995', 'SCDF Ambulance & Fire'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _HotlineCard(
                number: '999',
                label: 'Police (SPF)',
                color: AppColors.miku600,
                onTap: () => _showSafeHotlineNotice('999', 'Singapore Police Force'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _HotlineCard(
                number: '1777',
                label: 'Non-Urgent',
                color: AppColors.warningAmber,
                onTap: () => _showSafeHotlineNotice('1777', 'Non-Emergency Ambulance'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HotlineCard extends StatelessWidget {
  final String number;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _HotlineCard({
    required this.number,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          children: [
            Text(
              number,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
