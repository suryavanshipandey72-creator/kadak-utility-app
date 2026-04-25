import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_container.dart';
import 'calculator_provider.dart';

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CalculatorProvider>(
      builder: (context, calc, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                _Header(calc: calc),
                if (calc.showHistory)
                  Expanded(child: _HistoryPanel(calc: calc))
                else ...[
                  _Display(calc: calc),
                  const Spacer(),
                  if (calc.isScientific) _ScientificRow(calc: calc),
                  _ButtonGrid(calc: calc),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Header ──────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final CalculatorProvider calc;
  const _Header({required this.calc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
              colors: [AppColors.neonPurple, AppColors.neonCyan],
            ).createShader(b),
            child: Text(
              'CALCULATOR',
              style: GoogleFonts.orbitron(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
                color: Colors.white,
              ),
            ),
          ),
          const Spacer(),
          // DEG / RAD
          _PillButton(
            label: calc.isDegrees ? 'DEG' : 'RAD',
            active: false,
            color: AppColors.neonOrange,
            onTap: calc.toggleAngleUnit,
          ),
          const SizedBox(width: 8),
          // SCI toggle
          _PillButton(
            label: 'SCI',
            active: calc.isScientific,
            color: AppColors.neonCyan,
            onTap: calc.toggleScientific,
          ),
          // History
          IconButton(
            icon: Icon(
              Icons.history_rounded,
              color: calc.showHistory
                  ? AppColors.neonPurple
                  : AppColors.textSecondary,
            ),
            onPressed: calc.toggleHistory,
          ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;
  const _PillButton(
      {required this.label,
      required this.active,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: active ? color.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? color : AppColors.glassStroke,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.orbitron(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: active ? color : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

// ─── Display ─────────────────────────────────────────────────────────────────

class _Display extends StatelessWidget {
  final CalculatorProvider calc;
  const _Display({required this.calc});

  @override
  Widget build(BuildContext context) {
    final textLen = calc.displayText.length;
    final mainSize = textLen > 18
        ? 22.0
        : textLen > 12
            ? 28.0
            : textLen > 8
                ? 34.0
                : 42.0;

    return GestureDetector(
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: calc.displayText));
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Copied!',
                style: GoogleFonts.spaceGrotesk(color: Colors.white)),
            backgroundColor: AppColors.neonPurple.withOpacity(0.8),
            duration: const Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        );
      },
      child: GlassContainer(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
        borderRadius: 24,
        glowColor:
            calc.hasError ? AppColors.error : AppColors.neonPurple,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Main expression / result
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, anim) =>
                  FadeTransition(opacity: anim, child: child),
              child: Text(
                calc.displayText,
                key: ValueKey(calc.displayText),
                style: GoogleFonts.orbitron(
                  fontSize: mainSize,
                  fontWeight: FontWeight.w400,
                  color: calc.hasError ? AppColors.error : AppColors.textPrimary,
                  height: 1.2,
                ),
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Live result preview
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              child: calc.liveResult.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        calc.liveResult,
                        key: ValueKey(calc.liveResult),
                        style: GoogleFonts.orbitron(
                          fontSize: 18,
                          color: AppColors.neonCyan.withOpacity(0.85),
                          fontWeight: FontWeight.w300,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('empty')),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── History Panel ───────────────────────────────────────────────────────────

class _HistoryPanel extends StatelessWidget {
  final CalculatorProvider calc;
  const _HistoryPanel({required this.calc});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Text('History',
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary)),
              const Spacer(),
              if (calc.history.isNotEmpty)
                TextButton(
                  onPressed: calc.clearHistory,
                  child: Text('Clear',
                      style: GoogleFonts.spaceGrotesk(
                          color: AppColors.neonPink, fontSize: 13)),
                ),
            ],
          ),
        ),
        Expanded(
          child: calc.history.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history_rounded,
                          size: 48, color: AppColors.textMuted),
                      const SizedBox(height: 12),
                      Text('No calculations yet',
                          style: GoogleFonts.spaceGrotesk(
                              color: AppColors.textMuted)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: calc.history.length,
                  itemBuilder: (_, i) {
                    final entry = calc.history[i];
                    return GestureDetector(
                      onTap: () =>
                          calc.reuseHistoryEntry(entry['result']!),
                      child: GlassContainer(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        borderRadius: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              entry['expression']!,
                              style: GoogleFonts.spaceGrotesk(
                                  fontSize: 14,
                                  color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '= ${entry['result']!}',
                              style: GoogleFonts.orbitron(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.neonCyan,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ─── Scientific Row ───────────────────────────────────────────────────────────

class _ScientificRow extends StatelessWidget {
  final CalculatorProvider calc;
  const _ScientificRow({required this.calc});

  @override
  Widget build(BuildContext context) {
    const row1 = ['sin', 'cos', 'tan', 'log', 'ln'];
    const row2 = ['sin⁻¹', 'cos⁻¹', 'tan⁻¹', '√', 'π'];
    const row3 = ['x²', 'xʸ', '10ˣ', 'eˣ', 'abs'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Column(
        children: [
          _buildSciRow(row1, context),
          const SizedBox(height: 5),
          _buildSciRow(row2, context),
          const SizedBox(height: 5),
          _buildSciRow(row3, context),
          const SizedBox(height: 5),
        ],
      ),
    );
  }

  Widget _buildSciRow(List<String> labels, BuildContext context) {
    return Row(
      children: labels.map((lbl) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: _CalcBtn(
              label: lbl,
              color: AppColors.neonCyan,
              height: 38,
              fontSize: 13,
              onTap: () => calc.onButton(lbl),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Button Grid ──────────────────────────────────────────────────────────────

class _ButtonGrid extends StatelessWidget {
  final CalculatorProvider calc;
  const _ButtonGrid({required this.calc});

  @override
  Widget build(BuildContext context) {
    final buttons = [
      // row 1
      _BtnDef('C', AppColors.neonPink, isText: true),
      _BtnDef('(', AppColors.neonCyan, isText: true),
      _BtnDef(')', AppColors.neonCyan, isText: true),
      _BtnDef('÷', AppColors.neonOrange, isText: true),
      // row 2
      _BtnDef('7', AppColors.glassWhite),
      _BtnDef('8', AppColors.glassWhite),
      _BtnDef('9', AppColors.glassWhite),
      _BtnDef('×', AppColors.neonOrange, isText: true),
      // row 3
      _BtnDef('4', AppColors.glassWhite),
      _BtnDef('5', AppColors.glassWhite),
      _BtnDef('6', AppColors.glassWhite),
      _BtnDef('-', AppColors.neonOrange, isText: true),
      // row 4
      _BtnDef('1', AppColors.glassWhite),
      _BtnDef('2', AppColors.glassWhite),
      _BtnDef('3', AppColors.glassWhite),
      _BtnDef('+', AppColors.neonOrange, isText: true),
      // row 5
      _BtnDef('+/-', AppColors.glassWhite),
      _BtnDef('0', AppColors.glassWhite),
      _BtnDef('.', AppColors.glassWhite),
      _BtnDef('=', AppColors.neonPurple, filled: true),
    ];

    // Replace C row item 2 with backspace
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Column(
        children: List.generate(5, (row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: List.generate(4, (col) {
                final idx = row * 4 + col;
                final def = buttons[idx];
                // Backspace icon for row0 col1
                if (row == 0 && col == 1) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _CalcBtn(
                        icon: Icons.backspace_outlined,
                        color: AppColors.neonCyan,
                        height: 68,
                        onTap: () => calc.onButton('⌫'),
                        onLongPress: calc.clearHistory,
                      ),
                    ),
                  );
                }
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _CalcBtn(
                      label: def.label,
                      color: def.label == 'C'
                          ? AppColors.neonPink
                          : def.color == AppColors.glassWhite
                              ? const Color(0xFF1E1E32)
                              : def.color,
                      textColor: def.label == 'C'
                          ? AppColors.neonPink
                          : def.color == AppColors.glassWhite
                              ? AppColors.textPrimary
                              : def.color,
                      height: 68,
                      filled: def.filled,
                      onTap: () => calc.onButton(def.label),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }
}

class _BtnDef {
  final String label;
  final Color color;
  final bool isText;
  final bool filled;
  const _BtnDef(this.label, this.color,
      {this.isText = false, this.filled = false});
}

// ─── Calc Button ──────────────────────────────────────────────────────────────

class _CalcBtn extends StatefulWidget {
  final String? label;
  final IconData? icon;
  final Color color;
  final Color? textColor;
  final double height;
  final double? fontSize;
  final bool filled;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const _CalcBtn({
    this.label,
    this.icon,
    required this.color,
    this.textColor,
    required this.height,
    this.fontSize,
    this.filled = false,
    this.onTap,
    this.onLongPress,
  });

  @override
  State<_CalcBtn> createState() => _CalcBtnState();
}

class _CalcBtnState extends State<_CalcBtn>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 80));
    _scale = Tween<double>(begin: 1.0, end: 0.9)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        _ctrl.forward();
        HapticFeedback.lightImpact();
      },
      onTapUp: (_) => _ctrl.reverse(),
      onTapCancel: () => _ctrl.reverse(),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress != null
          ? () {
              HapticFeedback.mediumImpact();
              widget.onLongPress!();
            }
          : null,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            gradient: widget.filled
                ? LinearGradient(
                    colors: [widget.color, widget.color.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [
                      widget.color.withOpacity(widget.color == const Color(0xFF1E1E32) ? 1.0 : 0.18),
                      widget.color.withOpacity(widget.color == const Color(0xFF1E1E32) ? 0.9 : 0.06),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: widget.filled
                  ? Colors.transparent
                  : widget.color.withOpacity(
                      widget.color == const Color(0xFF1E1E32) ? 0.1 : 0.35),
              width: 1,
            ),
            boxShadow: widget.filled
                ? [
                    BoxShadow(
                      color: widget.color.withOpacity(0.4),
                      blurRadius: 18,
                      spreadRadius: 0,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: widget.color == const Color(0xFF1E1E32)
                          ? Colors.black26
                          : widget.color.withOpacity(0.1),
                      blurRadius: 8,
                    ),
                  ],
          ),
          child: Center(
            child: widget.icon != null
                ? Icon(widget.icon,
                    color: widget.textColor ?? widget.color, size: 22)
                : Text(
                    widget.label!,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: widget.fontSize ?? 22,
                      fontWeight: FontWeight.w600,
                      color: widget.textColor ??
                          (widget.filled ? Colors.white : widget.color),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
