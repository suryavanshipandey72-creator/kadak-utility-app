import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_container.dart';
import 'alarm_model.dart';
import 'alarm_provider.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _clockCtrl;

  @override
  void initState() {
    super.initState();
    // Tick every second to redraw the clock
    _clockCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 1))
      ..repeat();
  }

  @override
  void dispose() {
    _clockCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AlarmProvider>(
      builder: (_, alarm, __) => Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildClock(),
              const SizedBox(height: 8),
              _buildListHeader(alarm),
              Expanded(child: _buildAlarmList(alarm, context)),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openEditor(context, null),
          backgroundColor: AppColors.neonPink,
          elevation: 0,
          icon: const Icon(Icons.add, color: Colors.white),
          label: Text('New Alarm',
              style: GoogleFonts.spaceGrotesk(
                  fontWeight: FontWeight.w700, color: Colors.white)),
        ),
      ),
    );
  }

  // ─── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
              colors: [AppColors.neonPink, AppColors.neonOrange],
            ).createShader(b),
            child: Text(
              'ALARM',
              style: GoogleFonts.orbitron(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Analog clock ──────────────────────────────────────────────────────────

  Widget _buildClock() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: AnimatedBuilder(
        animation: _clockCtrl,
        builder: (_, __) {
          final now = DateTime.now();
          return Column(
            children: [
              SizedBox(
                width: 180,
                height: 180,
                child: CustomPaint(painter: _ClockFacePainter(now)),
              ),
              const SizedBox(height: 10),
              Text(
                DateFormat('EEEE, d MMMM y').format(now),
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('hh:mm:ss a').format(now),
                style: GoogleFonts.orbitron(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.neonPink,
                    letterSpacing: 2),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─── List header ───────────────────────────────────────────────────────────

  Widget _buildListHeader(AlarmProvider alarm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Row(
        children: [
          Text('My Alarms',
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.neonPink.withOpacity(0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('${alarm.alarms.length}',
                style: GoogleFonts.orbitron(
                    fontSize: 11,
                    color: AppColors.neonPink,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  // ─── Alarm list ────────────────────────────────────────────────────────────

  Widget _buildAlarmList(AlarmProvider alarm, BuildContext context) {
    if (alarm.alarms.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.alarm_off_rounded, size: 64, color: AppColors.textMuted),
            const SizedBox(height: 16),
            Text('No alarms set',
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 16, color: AppColors.textMuted)),
            const SizedBox(height: 8),
            Text('Tap + to add an alarm',
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 13, color: AppColors.textMuted)),
            const SizedBox(height: 100),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: alarm.alarms.length,
      itemBuilder: (_, i) {
        final a = alarm.alarms[i];
        return _AlarmCard(
          alarm: a,
          onToggle: () => alarm.toggleAlarm(a.id),
          onDelete: () => alarm.deleteAlarm(a.id),
          onEdit: () => _openEditor(context, a),
        );
      },
    );
  }

  // ─── Bottom-sheet editor ───────────────────────────────────────────────────

  void _openEditor(BuildContext context, AlarmModel? existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AlarmEditor(
        existing: existing,
        onSave: (model) {
          final provider = context.read<AlarmProvider>();
          if (existing == null) {
            provider.addAlarm(model);
          } else {
            provider.updateAlarm(model);
          }
        },
      ),
    );
  }
}

// ─── Alarm Card ───────────────────────────────────────────────────────────────

class _AlarmCard extends StatelessWidget {
  final AlarmModel alarm;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _AlarmCard({
    required this.alarm,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(alarm.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.error.withOpacity(0.3)),
        ),
        child: const Icon(Icons.delete_rounded, color: AppColors.error),
      ),
      child: GestureDetector(
        onTap: onEdit,
        child: GlassContainer(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(18),
          borderRadius: 20,
          glowColor:
              alarm.isEnabled ? AppColors.neonPink.withOpacity(0.4) : null,
          gradientColors: alarm.isEnabled
              ? [
                  AppColors.neonPink.withOpacity(0.08),
                  Colors.white.withOpacity(0.02),
                ]
              : null,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (alarm.label.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(alarm.label,
                            style: GoogleFonts.spaceGrotesk(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500)),
                      ),
                    Text(
                      alarm.timeLabel,
                      style: GoogleFonts.orbitron(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: alarm.isEnabled
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          alarm.repeatDays.isEmpty
                              ? Icons.alarm_rounded
                              : Icons.repeat_rounded,
                          size: 13,
                          color: alarm.isEnabled
                              ? AppColors.neonPink
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(alarm.repeatLabel,
                            style: GoogleFonts.spaceGrotesk(
                                fontSize: 12,
                                color: alarm.isEnabled
                                    ? AppColors.neonPink
                                    : AppColors.textMuted)),
                        if (alarm.vibrate) ...[
                          const SizedBox(width: 10),
                          Icon(Icons.vibration_rounded,
                              size: 13,
                              color: alarm.isEnabled
                                  ? AppColors.textSecondary
                                  : AppColors.textMuted),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Switch(
                value: alarm.isEnabled,
                onChanged: (_) {
                  HapticFeedback.lightImpact();
                  onToggle();
                },
                activeColor: AppColors.neonPink,
                activeTrackColor: AppColors.neonPink.withOpacity(0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Alarm Editor ─────────────────────────────────────────────────────────────

class _AlarmEditor extends StatefulWidget {
  final AlarmModel? existing;
  final ValueChanged<AlarmModel> onSave;
  const _AlarmEditor({this.existing, required this.onSave});

  @override
  State<_AlarmEditor> createState() => _AlarmEditorState();
}

class _AlarmEditorState extends State<_AlarmEditor> {
  late int _hour;
  late int _minute;
  late String _label;
  late List<int> _repeatDays;
  late bool _vibrate;
  late bool _snooze;
  late TextEditingController _labelCtrl;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _hour = e?.hour ?? TimeOfDay.now().hour;
    _minute = e?.minute ?? TimeOfDay.now().minute;
    _label = e?.label ?? '';
    _repeatDays = List.from(e?.repeatDays ?? []);
    _vibrate = e?.vibrate ?? true;
    _snooze = e?.snoozeEnabled ?? true;
    _labelCtrl = TextEditingController(text: _label);
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border:
            Border(top: BorderSide(color: AppColors.glassStroke, width: 1)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.glassStroke,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.existing == null ? 'New Alarm' : 'Edit Alarm',
              style: GoogleFonts.orbitron(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 24),
            // Big time display — tap to pick
            GestureDetector(
              onTap: _pickTime,
              child: GlassContainer(
                padding: const EdgeInsets.symmetric(
                    vertical: 16, horizontal: 20),
                borderRadius: 16,
                glowColor: AppColors.neonPink,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}',
                      style: GoogleFonts.orbitron(
                        fontSize: 52,
                        fontWeight: FontWeight.w700,
                        color: AppColors.neonPink,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _hour < 12 ? 'AM' : 'PM',
                      style: GoogleFonts.orbitron(
                          fontSize: 20,
                          color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Label
            TextField(
              controller: _labelCtrl,
              onChanged: (v) => _label = v,
              style:
                  GoogleFonts.spaceGrotesk(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Label (optional)',
                hintStyle: GoogleFonts.spaceGrotesk(
                    color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.glassStroke)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.glassStroke)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                        color: AppColors.neonPink, width: 1.5)),
                prefixIcon: const Icon(Icons.label_outline_rounded,
                    color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 20),
            Text('Repeat',
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            _buildRepeatPicker(),
            const SizedBox(height: 20),
            _buildOption(Icons.vibration_rounded, 'Vibrate', _vibrate,
                (v) => setState(() => _vibrate = v)),
            _buildOption(Icons.snooze_rounded, 'Snooze (5 min)', _snooze,
                (v) => setState(() => _snooze = v)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.neonPink,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                onPressed: _save,
                child: Text(
                  widget.existing == null ? 'Set Alarm' : 'Update Alarm',
                  style: GoogleFonts.orbitron(
                      fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRepeatPicker() {
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const dayNums = [1, 2, 3, 4, 5, 6, 7];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final selected = _repeatDays.contains(dayNums[i]);
        return GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() {
              selected
                  ? _repeatDays.remove(dayNums[i])
                  : _repeatDays.add(dayNums[i]);
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  selected ? AppColors.neonPink : AppColors.card,
              border: Border.all(
                  color: selected
                      ? AppColors.neonPink
                      : AppColors.glassStroke),
              boxShadow: selected
                  ? [
                      BoxShadow(
                          color: AppColors.neonPink.withOpacity(0.4),
                          blurRadius: 8)
                    ]
                  : null,
            ),
            child: Center(
              child: Text(labels[i],
                  style: GoogleFonts.orbitron(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? Colors.white
                          : AppColors.textSecondary)),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildOption(IconData icon, String label, bool value,
      ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Text(label,
              style: GoogleFonts.spaceGrotesk(
                  color: AppColors.textPrimary, fontSize: 15)),
          const Spacer(),
          Switch(
            value: value,
            onChanged: (v) {
              HapticFeedback.lightImpact();
              onChanged(v);
            },
            activeColor: AppColors.neonPink,
            activeTrackColor: AppColors.neonPink.withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
    );
    if (picked != null) setState(() {
      _hour = picked.hour;
      _minute = picked.minute;
    });
  }

  void _save() {
    HapticFeedback.mediumImpact();
    widget.onSave(AlarmModel(
      id: widget.existing?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      hour: _hour,
      minute: _minute,
      label: _label,
      repeatDays: List.from(_repeatDays),
      vibrate: _vibrate,
      snoozeEnabled: _snooze,
    ));
    Navigator.pop(context);
  }
}

// ─── Clock face painter ───────────────────────────────────────────────────────

class _ClockFacePainter extends CustomPainter {
  final DateTime now;
  const _ClockFacePainter(this.now);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 4;

    // Face background
    canvas.drawCircle(c, r,
        Paint()
          ..color = AppColors.card
          ..style = PaintingStyle.fill);
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = AppColors.neonPink.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);

    // Hour ticks + numbers
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (int i = 0; i < 12; i++) {
      final angle = (i / 12) * 2 * math.pi - math.pi / 2;
      final outer =
          Offset(c.dx + r * math.cos(angle), c.dy + r * math.sin(angle));
      final inner = Offset(c.dx + (r - 10) * math.cos(angle),
          c.dy + (r - 10) * math.sin(angle));
      canvas.drawLine(
          inner,
          outer,
          Paint()
            ..color = AppColors.textMuted
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round);

      // Number
      const nums = ['12','1','2','3','4','5','6','7','8','9','10','11'];
      tp.text = TextSpan(
        text: nums[i],
        style: const TextStyle(
            color: AppColors.textSecondary, fontSize: 9),
      );
      tp.layout();
      tp.paint(
          canvas,
          Offset(c.dx + (r - 26) * math.cos(angle) - tp.width / 2,
              c.dy + (r - 26) * math.sin(angle) - tp.height / 2));
    }

    // Hour hand
    final hAngle =
        ((now.hour % 12 + now.minute / 60) / 12) * 2 * math.pi - math.pi / 2;
    _hand(canvas, c, hAngle, r * 0.5, 4, AppColors.textPrimary);

    // Minute hand
    final mAngle =
        ((now.minute + now.second / 60) / 60) * 2 * math.pi - math.pi / 2;
    _hand(canvas, c, mAngle, r * 0.72, 2.5, AppColors.neonPink);

    // Second hand
    final sAngle =
        (now.second / 60) * 2 * math.pi - math.pi / 2;
    _hand(canvas, c, sAngle, r * 0.82, 1.5, AppColors.neonCyan);

    // Centre
    canvas.drawCircle(c, 5, Paint()..color = AppColors.neonPink);
    canvas.drawCircle(c, 2.5, Paint()..color = Colors.white);
  }

  void _hand(Canvas canvas, Offset c, double angle, double len, double w,
      Color col) {
    final end =
        Offset(c.dx + len * math.cos(angle), c.dy + len * math.sin(angle));
    final p = Paint()
      ..color = col
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c, end, p);
  }

  @override
  bool shouldRepaint(_ClockFacePainter old) => old.now.second != now.second;
}
