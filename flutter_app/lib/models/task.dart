enum TaskType { water, fertilize, check, harvest, other }

class Task {
  final String id;
  final String plantId;
  final String plantName;
  final String plantEmoji;
  final TaskType type;
  final String title;
  final String subtitle;
  final DateTime date;
  bool isDone;

  Task({
    required this.id,
    required this.plantId,
    required this.plantName,
    required this.plantEmoji,
    required this.type,
    required this.title,
    required this.subtitle,
    DateTime? date,
    this.isDone = false,
  }) : date = date ?? DateTime.now();

  String get typeEmoji {
    switch (type) {
      case TaskType.water:     return '💧';
      case TaskType.fertilize: return '🌿';
      case TaskType.check:     return '🔍';
      case TaskType.harvest:   return '🌾';
      case TaskType.other:     return '📋';
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'plantId': plantId,
    'plantName': plantName,
    'plantEmoji': plantEmoji,
    'type': type.name,
    'title': title,
    'subtitle': subtitle,
    'date': date.toIso8601String(),
    'isDone': isDone,
  };

  factory Task.fromJson(Map<String, dynamic> j) => Task(
    id: j['id'] as String,
    plantId: j['plantId'] as String,
    plantName: j['plantName'] as String,
    plantEmoji: j['plantEmoji'] as String,
    type: TaskType.values.byName(j['type'] as String),
    title: j['title'] as String,
    subtitle: j['subtitle'] as String,
    date: j['date'] != null ? DateTime.parse(j['date'] as String) : DateTime.now(),
    isDone: j['isDone'] as bool? ?? false,
  );
}
