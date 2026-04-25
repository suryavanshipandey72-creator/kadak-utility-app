import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum TimerState { idle, running, paused, finished }

class TimerProvider extends ChangeNotifier {
  TimerState _state = TimerState.idle;
  int _totalSeconds = 0;
  int _remainingSeconds = 0;
  Timer? _ticker;

  TimerState get state => _state;
  int get totalSeconds => _totalSeconds;
  int get remainingSeconds => _remainingSeconds;
  double get progress =>
      _totalSeconds == 0 ? 0.0 : 1.0 - (_remainingSeconds / _totalSeconds);
  bool get isRunning => _state == TimerState.running;
  bool get isPaused => _state == TimerState.paused;
  bool get isFinished => _state == TimerState.finished;
  bool get isIdle => _state == TimerState.idle;

  String get displayTime {
    final s = _remainingSeconds;
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    if (h > 0) {
      return '${_pad(h)}:${_pad(m)}:${_pad(sec)}';
    }
    return '${_pad(m)}:${_pad(sec)}';
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  // ─── Actions ───────────────────────────────────────────────────────────────

  void setPreset(int minutes) {
    _stop();
    _totalSeconds = minutes * 60;
    _remainingSeconds = _totalSeconds;
    _state = TimerState.idle;
    notifyListeners();
  }

  void setCustomTime(int hours, int minutes, int seconds) {
    _stop();
    _totalSeconds = hours * 3600 + minutes * 60 + seconds;
    _remainingSeconds = _totalSeconds;
    _state = TimerState.idle;
    notifyListeners();
  }

  void start() {
    if (_totalSeconds == 0) return;
    if (_state == TimerState.idle || _state == TimerState.finished) {
      _remainingSeconds = _totalSeconds;
    }
    _state = TimerState.running;
    _ticker = Timer.periodic(const Duration(seconds: 1), _tick);
    notifyListeners();
  }

  void pause() {
    if (_state != TimerState.running) return;
    _ticker?.cancel();
    _state = TimerState.paused;
    notifyListeners();
  }

  void resume() {
    if (_state != TimerState.paused) return;
    _state = TimerState.running;
    _ticker = Timer.periodic(const Duration(seconds: 1), _tick);
    notifyListeners();
  }

  void reset() {
    _stop();
    _remainingSeconds = _totalSeconds;
    _state = TimerState.idle;
    notifyListeners();
  }

  void addSeconds(int s) {
    _remainingSeconds = (_remainingSeconds + s).clamp(0, 99 * 3600);
    if (_totalSeconds < _remainingSeconds) _totalSeconds = _remainingSeconds;
    notifyListeners();
  }

  // ─── Internal ──────────────────────────────────────────────────────────────

  void _tick(Timer _) {
    if (_remainingSeconds <= 0) {
      _stop();
      _state = TimerState.finished;
      _onFinish();
      notifyListeners();
      return;
    }
    _remainingSeconds--;
    notifyListeners();
  }

  void _stop() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _onFinish() {
    // Haptic + system alert sound
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 400),
        () => HapticFeedback.heavyImpact());
    Future.delayed(const Duration(milliseconds: 800),
        () => HapticFeedback.heavyImpact());
    SystemSound.play(SystemSoundType.alert);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
