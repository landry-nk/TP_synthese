class PlayerGoal {
  const PlayerGoal({
    required this.id,
    required this.title,
    required this.currentValue,
    required this.targetValue,
    required this.unit,
    required this.dueDate,
  });

  final int id;
  final String title;
  final double currentValue;
  final double targetValue;
  final String unit;
  final DateTime dueDate;

  double get progress {
    if (targetValue <= 0) return 0;
    return (currentValue / targetValue).clamp(0, 1).toDouble();
  }

  PlayerGoal copyWith({
    int? id,
    String? title,
    double? currentValue,
    double? targetValue,
    String? unit,
    DateTime? dueDate,
  }) {
    return PlayerGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      currentValue: currentValue ?? this.currentValue,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id == 0 ? null : id,
    'title': title,
    'current_value': currentValue,
    'target_value': targetValue,
    'unit': unit,
    'due_date': dueDate.toIso8601String(),
  };

  factory PlayerGoal.fromMap(Map<String, Object?> map) => PlayerGoal(
    id: map['id']! as int,
    title: map['title']! as String,
    currentValue: (map['current_value']! as num).toDouble(),
    targetValue: (map['target_value']! as num).toDouble(),
    unit: map['unit']! as String,
    dueDate: DateTime.parse(map['due_date']! as String),
  );
}
