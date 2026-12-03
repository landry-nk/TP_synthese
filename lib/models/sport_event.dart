enum EventType { entrainement, match, ecole }

class SportEvent {
  const SportEvent({
    required this.id,
    required this.title,
    required this.type,
    required this.startsAt,
    this.location = '',
    this.notes = '',
  });

  final int id;
  final String title;
  final EventType type;
  final DateTime startsAt;
  final String location;
  final String notes;

  SportEvent copyWith({
    int? id,
    String? title,
    EventType? type,
    DateTime? startsAt,
    String? location,
    String? notes,
  }) {
    return SportEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      startsAt: startsAt ?? this.startsAt,
      location: location ?? this.location,
      notes: notes ?? this.notes,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id == 0 ? null : id,
    'title': title,
    'type': type.name,
    'starts_at': startsAt.toIso8601String(),
    'location': location,
    'notes': notes,
  };

  factory SportEvent.fromMap(Map<String, Object?> map) {
    final typeName = map['type']! as String;
    final type = EventType.values.firstWhere(
      (value) => value.name == typeName,
      orElse: () => throw FormatException('Type d’événement inconnu: $typeName'),
    );
    return SportEvent(
      id: map['id']! as int,
      title: map['title']! as String,
      type: type,
      startsAt: DateTime.parse(map['starts_at']! as String),
      location: map['location'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
    );
  }
}
