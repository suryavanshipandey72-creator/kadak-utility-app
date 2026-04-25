import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/glass_container.dart';
import 'calendar_provider.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _slideAnim = Tween<Offset>(
            begin: const Offset(0.08, 0), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _animateChange() {
    _slideCtrl.reset();
    _slideCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CalendarProvider>(
      builder: (_, cal, __) => Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(cal),
              _buildMonthNav(cal),
              const SizedBox(height: 8),
              _buildWeekdayRow(),
              const SizedBox(height: 4),
              SlideTransition(
                position: _slideAnim,
                child: _buildGrid(cal),
              ),
              const Divider(
                  color: AppColors.glassStroke, height: 24, indent: 16, endIndent: 16),
              Expanded(child: _buildNotesSection(cal, context)),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader(CalendarProvider cal) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 0),
      child: Row(
        children: [
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
              colors: [AppColors.neonBlue, AppColors.neonCyan],
            ).createShader(b),
            child: Text(
              'CALENDAR',
              style: GoogleFonts.orbitron(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
                color: Colors.white,
              ),
            ),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: () {
              HapticFeedback.lightImpact();
              cal.goToToday();
              _animateChange();
            },
            icon: const Icon(Icons.today_rounded,
                size: 16, color: AppColors.neonBlue),
            label: Text('Today',
                style: GoogleFonts.spaceGrotesk(
                    color: AppColors.neonBlue, fontSize: 13)),
            style: TextButton.styleFrom(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              backgroundColor: AppColors.neonBlue.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Month nav ─────────────────────────────────────────────────────────────

  Widget _buildMonthNav(CalendarProvider cal) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              cal.previousMonth();
              _animateChange();
            },
            icon: const Icon(Icons.chevron_left_rounded,
                color: AppColors.textSecondary, size: 28),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              Text(
                DateFormat('MMMM').format(cal.focusedMonth).toUpperCase(),
                style: GoogleFonts.orbitron(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: 2,
                ),
              ),
              Text(
                DateFormat('yyyy').format(cal.focusedMonth),
                style: GoogleFonts.orbitron(
                  fontSize: 13,
                  color: AppColors.neonBlue,
                  letterSpacing: 3,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              cal.nextMonth();
              _animateChange();
            },
            icon: const Icon(Icons.chevron_right_rounded,
                color: AppColors.textSecondary, size: 28),
          ),
        ],
      ),
    );
  }

  // ─── Weekday row ───────────────────────────────────────────────────────────

  Widget _buildWeekdayRow() {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: days.map((d) {
          final isWeekend = d == 'Sat' || d == 'Sun';
          return Expanded(
            child: Center(
              child: Text(
                d,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isWeekend
                      ? AppColors.neonPink.withOpacity(0.7)
                      : AppColors.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─── Calendar grid ─────────────────────────────────────────────────────────

  Widget _buildGrid(CalendarProvider cal) {
    final days = cal.gridDays;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          childAspectRatio: 1.0,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
        ),
        itemCount: 42,
        itemBuilder: (_, i) => _DayCell(
          day: days[i],
          isCurrentMonth: cal.isCurrentMonth(days[i]),
          isToday: cal.isToday(days[i]),
          isSelected: cal.isSelected(days[i]),
          hasNotes: cal.hasNotes(days[i]),
          onTap: () {
            HapticFeedback.lightImpact();
            cal.selectDay(days[i]);
            _animateChange();
          },
        ),
      ),
    );
  }

  // ─── Notes section ─────────────────────────────────────────────────────────

  Widget _buildNotesSection(CalendarProvider cal, BuildContext context) {
    final formatted =
        DateFormat('EEEE, d MMMM').format(cal.selectedDay);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(
            children: [
              Icon(Icons.notes_rounded,
                  size: 16, color: AppColors.neonBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  formatted,
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
        // Note input
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _noteCtrl,
                  style: GoogleFonts.spaceGrotesk(
                      color: AppColors.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Add a note for this day…',
                    hintStyle: GoogleFonts.spaceGrotesk(
                        color: AppColors.textMuted, fontSize: 13),
                    filled: true,
                    fillColor: AppColors.card,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.glassStroke)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppColors.glassStroke)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: AppColors.neonBlue, width: 1.5)),
                  ),
                  onSubmitted: (v) {
                    cal.addNote(v);
                    _noteCtrl.clear();
                  },
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  cal.addNote(_noteCtrl.text);
                  _noteCtrl.clear();
                  FocusScope.of(context).unfocus();
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [AppColors.neonBlue, AppColors.neonCyan]),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.neonBlue.withOpacity(0.35),
                          blurRadius: 12)
                    ],
                  ),
                  child: const Icon(Icons.add_rounded,
                      color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Notes list
        Expanded(
          child: cal.selectedNotes.isEmpty
              ? Center(
                  child: Text('No notes for this day',
                      style: GoogleFonts.spaceGrotesk(
                          color: AppColors.textMuted, fontSize: 13)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: cal.selectedNotes.length,
                  itemBuilder: (_, i) => _NoteCard(
                    text: cal.selectedNotes[i],
                    onDelete: () => cal.deleteNote(i),
                  ),
                ),
        ),
      ],
    );
  }
}

// ─── Day Cell ─────────────────────────────────────────────────────────────────

class _DayCell extends StatelessWidget {
  final DateTime day;
  final bool isCurrentMonth;
  final bool isToday;
  final bool isSelected;
  final bool hasNotes;
  final VoidCallback onTap;

  const _DayCell({
    required this.day,
    required this.isCurrentMonth,
    required this.isToday,
    required this.isSelected,
    required this.hasNotes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color? bg;
    Color textColor = isCurrentMonth ? AppColors.textPrimary : AppColors.textMuted;
    BoxDecoration? deco;

    if (isSelected && isToday) {
      deco = BoxDecoration(
        gradient: const LinearGradient(
            colors: [AppColors.neonBlue, AppColors.neonCyan]),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
              color: AppColors.neonBlue.withOpacity(0.5), blurRadius: 12)
        ],
      );
      textColor = Colors.white;
    } else if (isSelected) {
      deco = BoxDecoration(
        color: AppColors.neonBlue.withOpacity(0.25),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.neonBlue, width: 1.5),
      );
      textColor = AppColors.neonBlue;
    } else if (isToday) {
      deco = BoxDecoration(
        color: AppColors.neonCyan.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.neonCyan, width: 1),
      );
      textColor = AppColors.neonCyan;
    }

    final isWeekend = day.weekday == 6 || day.weekday == 7;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: deco,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: GoogleFonts.spaceGrotesk(
                fontSize: 13,
                fontWeight:
                    (isToday || isSelected) ? FontWeight.w700 : FontWeight.w400,
                color: isCurrentMonth && isWeekend && !isSelected && !isToday
                    ? AppColors.neonPink.withOpacity(0.8)
                    : textColor,
              ),
            ),
            if (hasNotes)
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : AppColors.neonBlue,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Note Card ────────────────────────────────────────────────────────────────

class _NoteCard extends StatelessWidget {
  final String text;
  final VoidCallback onDelete;
  const _NoteCard({required this.text, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(text + DateTime.now().toString()),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_rounded,
            color: AppColors.error, size: 18),
      ),
      child: GlassContainer(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        borderRadius: 12,
        child: Row(
          children: [
            Container(
              width: 3,
              height: 30,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [AppColors.neonBlue, AppColors.neonCyan],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text,
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 14, color: AppColors.textPrimary)),
            ),
            GestureDetector(
              onTap: onDelete,
              child: const Icon(Icons.close_rounded,
                  size: 16, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
