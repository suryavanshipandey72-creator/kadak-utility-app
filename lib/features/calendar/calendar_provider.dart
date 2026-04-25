import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalendarProvider extends ChangeNotifier {
  DateTime _focusedMonth = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  // key: "yyyy-MM-dd", value: list of note strings
  Map<String, List<String>> _notes = {};

  DateTime get focusedMonth => _focusedMonth;
  DateTime get selectedDay => _selectedDay;

  List<String> get selectedNotes {
    final key = _dateKey(_selectedDay);
    return List.unmodifiable(_notes[key] ?? []);
  }

  // All days that have notes (for dot indicators)
  bool hasNotes(DateTime day) => (_notes[_dateKey(day)] ?? []).isNotEmpty;

  CalendarProvider() {
    _loadNotes();
  }

  // ─── Navigation ────────────────────────────────────────────────────────────

  void previousMonth() {
    _focusedMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month - 1, 1);
    notifyListeners();
  }

  void nextMonth() {
    _focusedMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 1);
    notifyListeners();
  }

  void goToToday() {
    _focusedMonth = DateTime.now();
    _selectedDay = DateTime.now();
    notifyListeners();
  }

  void selectDay(DateTime day) {
    _selectedDay = day;
    // If tapped day is in a different month, navigate there
    if (day.month != _focusedMonth.month ||
        day.year != _focusedMonth.year) {
      _focusedMonth = DateTime(day.year, day.month, 1);
    }
    notifyListeners();
  }

  // ─── Notes ─────────────────────────────────────────────────────────────────

  void addNote(String text) {
    if (text.trim().isEmpty) return;
    final key = _dateKey(_selectedDay);
    _notes[key] = [...(_notes[key] ?? []), text.trim()];
    _saveNotes();
    notifyListeners();
  }

  void deleteNote(int index) {
    final key = _dateKey(_selectedDay);
    if (_notes[key] == null) return;
    _notes[key]!.removeAt(index);
    if (_notes[key]!.isEmpty) _notes.remove(key);
    _saveNotes();
    notifyListeners();
  }

  // ─── Calendar grid helpers ─────────────────────────────────────────────────

  /// Returns the days to display in the grid for [_focusedMonth].
  /// Always 6 rows × 7 cols = 42 cells, starting from Monday.
  List<DateTime> get gridDays {
    final first = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    // Monday = 1, Sunday = 7; offset so grid starts on Monday
    int startOffset = first.weekday - 1; // 0 = already Monday
    final gridStart = first.subtract(Duration(days: startOffset));
    return List.generate(42, (i) => gridStart.add(Duration(days: i)));
  }

  bool isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  bool isSelected(DateTime d) =>
      d.year == _selectedDay.year &&
      d.month == _selectedDay.month &&
      d.day == _selectedDay.day;

  bool isCurrentMonth(DateTime d) => d.month == _focusedMonth.month;

  // ─── Persistence ───────────────────────────────────────────────────────────

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _loadNotes() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('calendar_notes');
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _notes = decoded.map(
          (k, v) => MapEntry(k, (v as List).cast<String>()));
      notifyListeners();
    }
  }

  Future<void> _saveNotes() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('calendar_notes', jsonEncode(_notes));
  }
}
