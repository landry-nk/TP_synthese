class DailyLog {
  const DailyLog({
    required this.date,
    this.sleepHours = 0,
    this.waterMl = 0,
  });

  final DateTime date;
  final double sleepHours;
  final int waterMl;

  DailyLog copyWith({DateTime? date, double? sleepHours, int? waterMl}) {
    return DailyLog(
      date: date ?? this.date,
      sleepHours: sleepHours ?? this.sleepHours,
      waterMl: waterMl ?? this.waterMl,
    );
  }

  Map<String, Object?> toMap() => {
    'date': _dateKey(date),
    'sleep_hours': sleepHours,
    'water_ml': waterMl,
  };

  factory DailyLog.fromMap(Map<String, Object?> map) => DailyLog(
    date: DateTime.parse(map['date']! as String),
    sleepHours: (map['sleep_hours']! as num).toDouble(),
    waterMl: map['water_ml']! as int,
  );
}

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
