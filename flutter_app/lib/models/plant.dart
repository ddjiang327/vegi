import 'package:flutter/material.dart';

enum PlantStatus { seedling, growing, flowering, harvesting, harvested }
enum WaterStatus { low, ok, plenty }

class Plant {
  final String id;
  final String name;
  final String emoji;
  final String? photoUrl;
  final String? assetImagePath;
  final PlantStatus status;
  final WaterStatus waterStatus;
  final int daysSincePlanted;
  final int totalDays;
  final int? daysToHarvest;
  final Color cardBgStart;
  final Color cardBgEnd;

  const Plant({
    required this.id,
    required this.name,
    required this.emoji,
    this.photoUrl,
    this.assetImagePath,
    required this.status,
    required this.waterStatus,
    required this.daysSincePlanted,
    required this.totalDays,
    this.daysToHarvest,
    required this.cardBgStart,
    required this.cardBgEnd,
  });

  double get progress => (daysSincePlanted / totalDays).clamp(0.0, 1.0);

  String get statusLabel {
    switch (status) {
      case PlantStatus.seedling:   return '幼苗';
      case PlantStatus.growing:    return '成长期';
      case PlantStatus.flowering:  return '开花期';
      case PlantStatus.harvesting: return '结果期';
      case PlantStatus.harvested:  return '已采收';
    }
  }

  String get waterLabel {
    switch (waterStatus) {
      case WaterStatus.low:    return '需要浇水';
      case WaterStatus.ok:     return '适中';
      case WaterStatus.plenty: return '充足';
    }
  }

  String? get harvestLabel {
    if (daysToHarvest == null) return null;
    if (daysToHarvest! <= 0) return '可以采收了！';
    return '${daysToHarvest!}天内';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'emoji': emoji,
    'photoUrl': photoUrl,
    'assetImagePath': assetImagePath,
    'status': status.name,
    'waterStatus': waterStatus.name,
    'daysSincePlanted': daysSincePlanted,
    'totalDays': totalDays,
    'daysToHarvest': daysToHarvest,
    'cardBgStart': cardBgStart.toARGB32(),
    'cardBgEnd': cardBgEnd.toARGB32(),
  };

  factory Plant.fromJson(Map<String, dynamic> j) => Plant(
    id: j['id'] as String,
    name: j['name'] as String,
    emoji: j['emoji'] as String,
    photoUrl: j['photoUrl'] as String?,
    assetImagePath: j['assetImagePath'] as String?,
    status: PlantStatus.values.byName(j['status'] as String),
    waterStatus: WaterStatus.values.byName(j['waterStatus'] as String),
    daysSincePlanted: j['daysSincePlanted'] as int,
    totalDays: j['totalDays'] as int,
    daysToHarvest: j['daysToHarvest'] as int?,
    cardBgStart: _colorFromInt(j['cardBgStart'] as int),
    cardBgEnd: _colorFromInt(j['cardBgEnd'] as int),
  );

  Plant copyWith({
    String? id,
    String? name,
    String? emoji,
    String? photoUrl,
    String? assetImagePath,
    PlantStatus? status,
    WaterStatus? waterStatus,
    int? daysSincePlanted,
    int? totalDays,
    int? daysToHarvest,
    Color? cardBgStart,
    Color? cardBgEnd,
  }) => Plant(
    id: id ?? this.id,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    photoUrl: photoUrl ?? this.photoUrl,
    assetImagePath: assetImagePath ?? this.assetImagePath,
    status: status ?? this.status,
    waterStatus: waterStatus ?? this.waterStatus,
    daysSincePlanted: daysSincePlanted ?? this.daysSincePlanted,
    totalDays: totalDays ?? this.totalDays,
    daysToHarvest: daysToHarvest ?? this.daysToHarvest,
    cardBgStart: cardBgStart ?? this.cardBgStart,
    cardBgEnd: cardBgEnd ?? this.cardBgEnd,
  );

  static Color _colorFromInt(int v) => Color.fromARGB(
    (v >> 24) & 0xFF,
    (v >> 16) & 0xFF,
    (v >> 8) & 0xFF,
    v & 0xFF,
  );
}
