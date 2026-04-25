class AlarmModel {
  final String id;
  final int hour;
  final int minute;
  final String label;
  final bool isEnabled;
  final List<int> repeatDays; // 1=Mon … 7=Sun, empty = once
  final bool vibrate;
  final bool snoozeEnabled;

  const AlarmModel({
    required this.id,
    required this.hour,
    required this.minute,
    this.label = '',
    this.isEnabled = true,
    this.repeatDays = const [],
    this.vibrate = true,
    this.snoozeEnabled = true,
  });

  String get timeLabel {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    final period = hour < 12 ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  String get repeatLabel {
    if (repeatDays.isEmpty) return 'Once';
    if (repeatDays.length == 7) return 'Every day';
    if (repeatDays.length == 5 &&
        !repeatDays.contains(6) &&
        !repeatDays.contains(7)) return 'Weekdays';
    if (repeatDays.length == 2 &&
        repeatDays.contains(6) &&
        repeatDays.contains(7)) return 'Weekends';
    const names = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return repeatDays.map((d) => names[d]).join(', ');
  }

  AlarmModel copyWith({
    String? id,
    int? hour,
    int? minute,
    String? label,
    bool? isEnabled,
    List<int>? repeatDays,
    bool? vibrate,
    bool? snoozeEnabled,
  }) {
    return AlarmModel(
      id: id ?? this.id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      label: label ?? this.label,
      isEnabled: isEnabled ?? this.isEnabled,
      repeatDays: repeatDays ?? this.repeatDays,
      vibrate: vibrate ?? this.vibrate,
      snoozeEnabled: snoozeEnabled ?? this.snoozeEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'hour': hour,
        'minute': minute,
        'label': label,
        'isEnabled': isEnabled,
        'repeatDays': repeatDays,
        'vibrate': vibrate,
        'snoozeEnabled': snoozeEnabled,
      };

  factory AlarmModel.fromJson(Map<String, dynamic> j) => AlarmModel(
        id: j['id'] as String,
        hour: j['hour'] as int,
        minute: j['minute'] as int,
        label: j['label'] as String? ?? '',
        isEnabled: j['isEnabled'] as bool? ?? true,
        repeatDays: (j['repeatDays'] as List?)?.cast<int>() ?? [],
        vibrate: j['vibrate'] as bool? ?? true,
        snoozeEnabled: j['snoozeEnabled'] as bool? ?? true,
      );
}
