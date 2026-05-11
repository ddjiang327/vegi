class HarvestRecord {
  final String id;
  final String name;
  final String emoji;
  final String? assetImagePath;
  final int daysGrown;
  final DateTime harvestedAt;

  const HarvestRecord({
    required this.id,
    required this.name,
    required this.emoji,
    this.assetImagePath,
    required this.daysGrown,
    required this.harvestedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'emoji': emoji,
    'assetImagePath': assetImagePath,
    'daysGrown': daysGrown,
    'harvestedAt': harvestedAt.toIso8601String(),
  };

  factory HarvestRecord.fromJson(Map<String, dynamic> j) => HarvestRecord(
    id: j['id'] as String,
    name: j['name'] as String,
    emoji: j['emoji'] as String,
    assetImagePath: j['assetImagePath'] as String?,
    daysGrown: j['daysGrown'] as int,
    harvestedAt: DateTime.parse(j['harvestedAt'] as String),
  );
}
