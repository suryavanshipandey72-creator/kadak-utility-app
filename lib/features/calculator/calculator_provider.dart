import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalculatorProvider extends ChangeNotifier {
  // Raw expression (uses actual operators *, /)
  String _expr = '';
  // Display text (shows ×, ÷)
  String _displayText = '0';
  // Live preview result
  String _liveResult = '';
  List<Map<String, String>> _history = [];
  bool _isScientific = false;
  bool _justCalculated = false;
  bool _hasError = false;
  bool _showHistory = false;
  bool _isDegrees = true;

  String get displayText => _displayText;
  String get liveResult => _liveResult;
  List<Map<String, String>> get history => List.unmodifiable(_history);
  bool get isScientific => _isScientific;
  bool get hasError => _hasError;
  bool get showHistory => _showHistory;
  bool get isDegrees => _isDegrees;

  CalculatorProvider() {
    _loadHistory();
  }

  // ─── Public API ────────────────────────────────────────────────────────────

  void onButton(String val) {
    _hasError = false;
    switch (val) {
      case 'C':
        _clear();
        return;
      case '⌫':
        _backspace();
        return;
      case '=':
        _calculate();
        return;
      case '+/-':
        _negate();
        return;
    }

    if (_justCalculated) {
      if (_isOperatorChar(val)) {
        // continue chaining from last result
        _justCalculated = false;
      } else {
        // start fresh number
        _expr = '';
        _displayText = '0';
        _liveResult = '';
        _justCalculated = false;
      }
    }

    if (val.length > 1 || val == '(' || val == ')') {
      _appendFunc(val);
    } else {
      _appendChar(val);
    }
  }

  void toggleScientific() {
    _isScientific = !_isScientific;
    notifyListeners();
  }

  void toggleAngleUnit() {
    _isDegrees = !_isDegrees;
    notifyListeners();
  }

  void toggleHistory() {
    _showHistory = !_showHistory;
    notifyListeners();
  }

  void reuseHistoryEntry(String result) {
    _expr = result;
    _displayText = result;
    _liveResult = '';
    _justCalculated = true;
    _showHistory = false;
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    _saveHistory();
    notifyListeners();
  }

  // ─── Internal ──────────────────────────────────────────────────────────────

  bool _isOperatorChar(String v) =>
      v == '+' || v == '-' || v == '×' || v == '÷' || v == '^';

  void _appendChar(String ch) {
    // Replace display operators with real ones for raw expr
    final raw = ch == '×'
        ? '*'
        : ch == '÷'
            ? '/'
            : ch;

    // Guard: no two operators in a row (allow minus after another op for negation)
    if (_isOperatorChar(ch) && _expr.isNotEmpty) {
      final last = _expr[_expr.length - 1];
      final lastIsOp = last == '+' || last == '-' || last == '*' || last == '/';
      if (lastIsOp && ch != '-') {
        _expr = _expr.substring(0, _expr.length - 1);
      }
    }

    // Guard: multiple decimals in same number segment
    if (ch == '.') {
      final parts = _expr.split(RegExp(r'[\+\-\*\/\%\^]'));
      if (parts.isNotEmpty && parts.last.contains('.')) return;
    }

    if (_expr == '0' && ch != '.' && !_isOperatorChar(ch)) {
      _expr = raw;
    } else {
      _expr += raw;
    }

    _displayText = _toDisplay(_expr);
    _liveEval();
    notifyListeners();
  }

  void _appendFunc(String func) {
    switch (func) {
      case 'sin':
        _expr += 'sin(';
      case 'cos':
        _expr += 'cos(';
      case 'tan':
        _expr += 'tan(';
      case 'sin⁻¹':
        _expr += 'asin(';
      case 'cos⁻¹':
        _expr += 'acos(';
      case 'tan⁻¹':
        _expr += 'atan(';
      case 'log':
        _expr += 'log(';
      case 'ln':
        _expr += 'ln(';
      case '√':
        _expr += 'sqrt(';
      case 'abs':
        _expr += 'abs(';
      case '(':
        _expr += '(';
      case ')':
        _expr += ')';
      case 'π':
        _expr += '3.14159265358979323846';
      case 'e':
        _expr += '2.71828182845904523536';
      case 'x²':
        _expr += '^2';
      case 'xʸ':
        _expr += '^';
      case '10ˣ':
        _expr += '10^(';
      case 'eˣ':
        _expr += '2.71828182845904523536^(';
      case '%':
        _expr += '%';
    }
    _displayText = _toDisplay(_expr);
    _liveEval();
    notifyListeners();
  }

  void _negate() {
    if (_expr.isEmpty) return;
    if (_expr.startsWith('-')) {
      _expr = _expr.substring(1);
    } else {
      _expr = '-$_expr';
    }
    _displayText = _toDisplay(_expr);
    notifyListeners();
  }

  void _clear() {
    _expr = '';
    _displayText = '0';
    _liveResult = '';
    _hasError = false;
    _justCalculated = false;
    notifyListeners();
  }

  void _backspace() {
    if (_justCalculated) {
      _clear();
      return;
    }
    if (_expr.isEmpty) return;

    // Remove multi-char function suffixes
    for (final fn in [
      'asin(',
      'acos(',
      'atan(',
      'sin(',
      'cos(',
      'tan(',
      'sqrt(',
      'log(',
      'ln(',
      'abs(',
    ]) {
      if (_expr.endsWith(fn)) {
        _expr = _expr.substring(0, _expr.length - fn.length);
        _displayText = _expr.isEmpty ? '0' : _toDisplay(_expr);
        _liveEval();
        notifyListeners();
        return;
      }
    }
    _expr = _expr.substring(0, _expr.length - 1);
    _displayText = _expr.isEmpty ? '0' : _toDisplay(_expr);
    _hasError = false;
    _liveEval();
    notifyListeners();
  }

  void _liveEval() {
    if (_expr.isEmpty) {
      _liveResult = '';
      return;
    }
    try {
      final r = _eval(_expr);
      if (r != null && r.isFinite) {
        final formatted = _fmt(r);
        // Only show if different from current display
        if (formatted != _displayText) {
          _liveResult = '= $formatted';
        } else {
          _liveResult = '';
        }
      } else {
        _liveResult = '';
      }
    } catch (_) {
      _liveResult = '';
    }
  }

  void _calculate() {
    if (_expr.isEmpty) return;
    try {
      final r = _eval(_expr);
      if (r == null) {
        _hasError = true;
        _liveResult = 'Error';
        notifyListeners();
        return;
      }
      if (r.isNaN) {
        _hasError = true;
        _liveResult = 'Math Error';
        notifyListeners();
        return;
      }
      if (r.isInfinite) {
        _hasError = true;
        _liveResult = r > 0 ? '+∞' : '-∞';
        notifyListeners();
        return;
      }
      final result = _fmt(r);
      _history.insert(0, {
        'expression': _toDisplay(_expr),
        'result': result,
      });
      if (_history.length > 30) _history.removeLast();
      _saveHistory();

      _displayText = result;
      _expr = r.toString();
      _liveResult = '';
      _justCalculated = true;
      _hasError = false;
    } catch (_) {
      _hasError = true;
      _liveResult = 'Error';
    }
    notifyListeners();
  }

  String _fmt(double v) {
    if (v == v.truncateToDouble() && v.abs() < 1e15) {
      return v.toInt().toString();
    }
    String s = v.toStringAsFixed(10);
    s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return s;
  }

  String _toDisplay(String raw) => raw
      .replaceAll('*', '×')
      .replaceAll('/', '÷')
      .replaceAll('3.14159265358979323846', 'π')
      .replaceAll('2.71828182845904523536', 'e');

  double? _eval(String expr) {
    try {
      return _Parser(expr.trim(), _isDegrees).parse();
    } catch (_) {
      return null;
    }
  }

  // ─── Persistence ───────────────────────────────────────────────────────────

  Future<void> _loadHistory() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('calc_history');
    if (raw != null) {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      _history = list.map((e) => {
        'expression': e['expression'] as String,
        'result': e['result'] as String,
      }).toList();
      notifyListeners();
    }
  }

  Future<void> _saveHistory() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('calc_history', jsonEncode(_history));
  }
}

// ─── Recursive descent parser ────────────────────────────────────────────────

class _Parser {
  final String _s;
  int _i = 0;
  final bool _deg;

  _Parser(this._s, this._deg);

  double parse() {
    final v = _expr();
    _ws();
    if (_i != _s.length) throw FormatException('Unexpected char at $_i');
    return v;
  }

  double _expr() {
    var v = _term();
    _ws();
    while (_i < _s.length) {
      if (_s[_i] == '+') {
        _i++;
        v += _term();
      } else if (_s[_i] == '-') {
        _i++;
        v -= _term();
      } else {
        break;
      }
      _ws();
    }
    return v;
  }

  double _term() {
    var v = _power();
    _ws();
    while (_i < _s.length) {
      final c = _s[_i];
      if (c == '*') {
        _i++;
        v *= _power();
      } else if (c == '/') {
        _i++;
        final d = _power();
        if (d == 0) throw const FormatException('Division by zero');
        v /= d;
      } else if (c == '%') {
        _i++;
        final d = _power();
        v = v % d;
      } else {
        break;
      }
      _ws();
    }
    return v;
  }

  double _power() {
    var v = _unary();
    _ws();
    if (_i < _s.length && _s[_i] == '^') {
      _i++;
      final exp = _unary();
      v = math.pow(v, exp).toDouble();
    }
    return v;
  }

  double _unary() {
    _ws();
    if (_i < _s.length && _s[_i] == '-') {
      _i++;
      return -_primary();
    }
    if (_i < _s.length && _s[_i] == '+') {
      _i++;
      return _primary();
    }
    return _primary();
  }

  double _primary() {
    _ws();
    if (_i >= _s.length) throw const FormatException('Unexpected end');

    // Parenthesised expression
    if (_s[_i] == '(') {
      _i++;
      final v = _expr();
      _ws();
      if (_i < _s.length && _s[_i] == ')') _i++;
      return v;
    }

    // Named functions
    final funcs = <String, double Function(double)>{
      'sin':  (x) => math.sin(_deg ? x * math.pi / 180 : x),
      'cos':  (x) => math.cos(_deg ? x * math.pi / 180 : x),
      'tan':  (x) => math.tan(_deg ? x * math.pi / 180 : x),
      'asin': (x) => (_deg ? math.asin(x) * 180 / math.pi : math.asin(x)),
      'acos': (x) => (_deg ? math.acos(x) * 180 / math.pi : math.acos(x)),
      'atan': (x) => (_deg ? math.atan(x) * 180 / math.pi : math.atan(x)),
      'sqrt': math.sqrt,
      'log':  (x) => math.log(x) / math.ln10,
      'ln':   math.log,
      'abs':  (x) => x.abs(),
      'ceil': (x) => x.ceilToDouble(),
      'floor':(x) => x.floorToDouble(),
    };

    for (final entry in funcs.entries) {
      final name = entry.key;
      if (_s.substring(_i).startsWith('$name(')) {
        _i += name.length + 1;
        final arg = _expr();
        _ws();
        if (_i < _s.length && _s[_i] == ')') _i++;
        return entry.value(arg);
      }
    }

    return _number();
  }

  double _number() {
    _ws();
    final start = _i;
    if (_i < _s.length && _s[_i] == '.') _i++;
    while (_i < _s.length &&
        ((_s.codeUnitAt(_i) >= 48 && _s.codeUnitAt(_i) <= 57) ||
            _s[_i] == '.')) {
      if (_s[_i] == '.' && _s.substring(start, _i).contains('.')) break;
      _i++;
    }
    // scientific notation
    if (_i < _s.length && _s[_i] == 'e') {
      final ni = _i + 1;
      if (ni < _s.length &&
          (RegExp(r'[0-9+\-]').hasMatch(_s[ni]))) {
        _i++;
        if (_i < _s.length && (_s[_i] == '+' || _s[_i] == '-')) _i++;
        while (_i < _s.length &&
            _s.codeUnitAt(_i) >= 48 &&
            _s.codeUnitAt(_i) <= 57) {
          _i++;
        }
      }
    }
    if (start == _i) throw FormatException('Expected number at $_i');
    return double.parse(_s.substring(start, _i));
  }

  void _ws() {
    while (_i < _s.length && _s[_i] == ' ') {
      _i++;
    }
  }
}
