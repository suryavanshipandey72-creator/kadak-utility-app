import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_container.dart';
import '../../core/widgets/neon_button.dart';
import 'timer_provider.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TimerProvider>(
      builder: (_, timer, __) => Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              Expanded(child: _buildTimerDial(timer, context)),
              _buildPresets(timer),
              const SizedBox(height: 16),
              _buildControls(timer, context),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
              colors: [AppColors.neonCyan, AppColors.neonPurple],
            ).createShader(b),
            child: Text(
              'TIMER',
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

  Widget _buildTimerDial(TimerProvider timer, BuildContext context) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow ring
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 290,
            height: 290,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _ringColor(timer).withOpacity(0.12),
                  blurRadius: 50,
                  spreadRadius: 20,
                ),
              ],
            ),
          ),
          // Progress arc
          SizedBox(
            width: 270,
            height: 270,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: timer.progress),
              duration: const Duration(milliseconds: 500),
              builder: (_, value, __) => CustomPaint(
                painter: _ArcPainter(
                  progress: value,
                  color: _ringColor(timer),
                  isFinished: timer.isFinished,
                ),
              ),
            ),
          ),
          // Inner glass disk
          GlassContainer(
            width: 210,
            height: 210,
            borderRadius: 105,
            blur: 16,
            glowColor: _ringColor(timer).withOpacity(0.5),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Time
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Text(
                      timer.isIdle && timer.totalSeconds == 0
                          ? '00:00'
                          : timer.displayTime,
                      key: ValueKey(timer.displayTime),
                      style: GoogleFonts.orbitron(
                        fontSize: timer.displayTime.length > 5 ? 34 : 44,
                        fontWeight: FontWeight.w700,
                        color: timer.isFinished
                            ? AppColors.neonGreen
                            : AppColors.textPrimary,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _stateLabel(timer),
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 12,
                      letterSpacing: 3,
                      color: _ringColor(timer).withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // +/- second buttons on sides
          if (!timer.isIdle)
            Positioned(
              right: 8,
              child: _QuickAddBtn('+30s', () => timer.addSeconds(30)),
            ),
          if (!timer.isIdle)
            Positioned(
              left: 8,
              child: _QuickAddBtn('-10s', () => timer.addSeconds(-10)),
            ),
        ],
      ),
    );
  }

  Color _ringColor(TimerProvider t) {
    if (t.isFinished) return AppColors.neonGreen;
    if (t.isPaused) return AppColors.neonOrange;
    return AppColors.neonCyan;
  }

  String _stateLabel(TimerProvider t) {
    switch (t.state) {
      case TimerState.running:
        return 'RUNNING';
      case TimerState.paused:
        return 'PAUSED';
      case TimerState.finished:
        return 'DONE ✓';
      case TimerState.idle:
        return t.totalSeconds > 0 ? 'READY' : 'SET TIME';
    }
  }

  Widget _buildPresets(TimerProvider timer) {
    const presets = [1, 5, 10, 15, 20, 30];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text('QUICK SET',
                style: GoogleFonts.orbitron(
                    fontSize: 11,
                    letterSpacing: 2.5,
                    color: AppColors.textSecondary)),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets.map((m) {
              final selected =
                  timer.totalSeconds == m * 60 && timer.isIdle;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  timer.setPreset(m);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: selected
                        ? const LinearGradient(
                            colors: [
                              AppColors.neonCyan,
                              AppColors.neonPurple
                            ],
                          )
                        : null,
                    color: selected ? null : AppColors.card,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: selected
                          ? Colors.transparent
                          : AppColors.glassStroke,
                      width: 1,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: AppColors.neonCyan.withOpacity(0.3),
                              blurRadius: 12,
                            )
                          ]
                        : null,
                  ),
                  child: Text(
                    m < 60 ? '${m}m' : '${m ~/ 60}h',
                    style: GoogleFonts.orbitron(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(TimerProvider timer, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Reset
          NeonButton(
            icon: Icons.refresh_rounded,
            color: AppColors.neonOrange,
            width: 64,
            height: 64,
            borderRadius: 20,
            onTap: timer.reset,
          ),
          const SizedBox(width: 20),
          // Play / Pause — large central button
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              if (timer.isRunning) {
                timer.pause();
              } else if (timer.isPaused) {
                timer.resume();
              } else {
                timer.start();
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: timer.isRunning
                      ? [AppColors.neonOrange, AppColors.neonPink]
                      : [AppColors.neonCyan, AppColors.neonPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (timer.isRunning
                            ? AppColors.neonOrange
                            : AppColors.neonCyan)
                        .withOpacity(0.45),
                    blurRadius: 28,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Icon(
                timer.isRunning
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 44,
              ),
            ),
          ),
          const SizedBox(width: 20),
          // Custom time
          NeonButton(
            icon: Icons.edit_rounded,
            color: AppColors.neonPurple,
            width: 64,
            height: 64,
            borderRadius: 20,
            onTap: () => _showCustomDialog(context, timer),
          ),
        ],
      ),
    );
  }

  void _showCustomDialog(BuildContext context, TimerProvider timer) {
    int h = 0, m = 0, s = 0;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Custom Timer',
              style: GoogleFonts.orbitron(
                  color: AppColors.textPrimary, fontSize: 16)),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TimeSpinner(
                  label: 'HH',
                  value: h,
                  max: 23,
                  onChanged: (v) => setState(() => h = v)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(':',
                    style: GoogleFonts.orbitron(
                        fontSize: 28, color: AppColors.neonCyan)),
              ),
              _TimeSpinner(
                  label: 'MM',
                  value: m,
                  max: 59,
                  onChanged: (v) => setState(() => m = v)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(':',
                    style: GoogleFonts.orbitron(
                        fontSize: 28, color: AppColors.neonCyan)),
              ),
              _TimeSpinner(
                  label: 'SS',
                  value: s,
                  max: 59,
                  onChanged: (v) => setState(() => s = v)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel',
                  style: GoogleFonts.spaceGrotesk(
                      color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neonCyan,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                timer.setCustomTime(h, m, s);
                Navigator.pop(ctx);
              },
              child: Text('Set',
                  style: GoogleFonts.orbitron(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Arc painter ─────────────────────────────────────────────────────────────

class _ArcPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool isFinished;

  const _ArcPainter(
      {required this.progress,
      required this.color,
      required this.isFinished});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Background track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.glassStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8,
    );

    if (progress <= 0) return;

    // Gradient arc
    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: -math.pi / 2 + 2 * math.pi * progress,
      colors: isFinished
          ? [AppColors.neonGreen, AppColors.neonCyan]
          : [color, AppColors.neonPurple],
      tileMode: TileMode.clamp,
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint,
    );

    // Glow dot at tip
    final angle = -math.pi / 2 + 2 * math.pi * progress;
    final tipX = center.dx + radius * math.cos(angle);
    final tipY = center.dy + radius * math.sin(angle);
    canvas.drawCircle(
      Offset(tipX, tipY),
      6,
      Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      Offset(tipX, tipY),
      4,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress || old.color != color;
}

// ─── Quick add button ─────────────────────────────────────────────────────────

class _QuickAddBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickAddBtn(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.glassStroke),
        ),
        child: Text(label,
            style: GoogleFonts.orbitron(
                fontSize: 11,
                color: AppColors.neonCyan,
                fontWeight: FontWeight.w600)),
      ),
    );
  }
}

// ─── Time spinner ─────────────────────────────────────────────────────────────

class _TimeSpinner extends StatelessWidget {
  final String label;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  const _TimeSpinner(
      {required this.label,
      required this.value,
      required this.max,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label,
            style: GoogleFonts.orbitron(
                fontSize: 10, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        SizedBox(
          width: 62,
          height: 110,
          child: ListWheelScrollView.useDelegate(
            itemExtent: 40,
            perspective: 0.003,
            diameterRatio: 1.4,
            onSelectedItemChanged: onChanged,
            physics: const FixedExtentScrollPhysics(),
            childDelegate: ListWheelChildBuilderDelegate(
              builder: (_, i) => Center(
                child: Text(
                  i.toString().padLeft(2, '0'),
                  style: GoogleFonts.orbitron(
                    fontSize: 22,
                    color: i == value
                        ? AppColors.neonCyan
                        : AppColors.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              childCount: max + 1,
            ),
          ),
        ),
      ],
    );
  }
}
