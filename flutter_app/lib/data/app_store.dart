import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/plant.dart';
import '../models/task.dart';
import '../models/harvest_record.dart';
import 'mock_data.dart';

class AppStore extends ChangeNotifier {
  static final AppStore instance = AppStore._();
  AppStore._();

  List<Plant> _plants = [];
  List<Task> _tasks = [];
  List<HarvestRecord> _harvestRecords = [];
  String _userName = 'David';

  List<Plant> get plants => List.unmodifiable(_plants);
  List<Task> get tasks => List.unmodifiable(_tasks);
  List<HarvestRecord> get harvestRecords => List.unmodifiable(_harvestRecords);
  String get userName => _userName;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final plantsStr = prefs.getString('plants');
    final tasksStr = prefs.getString('tasks');
    final harvestStr = prefs.getString('harvestRecords');
    _userName = prefs.getString('userName') ?? 'David';

    if (plantsStr == null) {
      _plants = List.from(mockPlants);
      _tasks = List.from(mockTasks);
      await _persist(prefs);
    } else {
      _plants = (jsonDecode(plantsStr) as List)
          .map((j) => Plant.fromJson(j as Map<String, dynamic>))
          .toList();
      _tasks = (jsonDecode(tasksStr ?? '[]') as List)
          .map((j) => Task.fromJson(j as Map<String, dynamic>))
          .toList();
      _harvestRecords = (jsonDecode(harvestStr ?? '[]') as List)
          .map((j) => HarvestRecord.fromJson(j as Map<String, dynamic>))
          .toList();
    }
    notifyListeners();
  }

  Future<void> _persist([SharedPreferences? prefs]) async {
    prefs ??= await SharedPreferences.getInstance();
    await prefs.setString(
        'plants', jsonEncode(_plants.map((p) => p.toJson()).toList()));
    await prefs.setString(
        'tasks', jsonEncode(_tasks.map((t) => t.toJson()).toList()));
    await prefs.setString('harvestRecords',
        jsonEncode(_harvestRecords.map((r) => r.toJson()).toList()));
    await prefs.setString('userName', _userName);
  }

  void setUserName(String name) {
    if (name.trim().isEmpty) return;
    _userName = name.trim();
    _persist();
    notifyListeners();
  }

  Future<void> resetData() async {
    _plants = List.from(mockPlants);
    _tasks = List.from(mockTasks);
    _harvestRecords = [];
    _userName = 'David';
    final prefs = await SharedPreferences.getInstance();
    await _persist(prefs);
    notifyListeners();
  }

  void addPlant(Plant plant) {
    _plants.add(plant);
    _persist();
    notifyListeners();
  }

  void updatePlant(Plant plant) {
    final i = _plants.indexWhere((p) => p.id == plant.id);
    if (i == -1) return;
    _plants[i] = plant;
    _persist();
    notifyListeners();
  }

  void harvestPlant(String plantId) {
    final plant = _plants.cast<Plant?>().firstWhere(
        (p) => p?.id == plantId, orElse: () => null);
    if (plant == null) return;
    _harvestRecords.insert(0, HarvestRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: plant.name,
      emoji: plant.emoji,
      assetImagePath: plant.assetImagePath,
      daysGrown: plant.daysSincePlanted,
      harvestedAt: DateTime.now(),
    ));
    _plants.removeWhere((p) => p.id == plantId);
    _tasks.removeWhere((t) => t.plantId == plantId);
    _persist();
    notifyListeners();
  }

  void removePlant(String id) {
    _plants.removeWhere((p) => p.id == id);
    _tasks.removeWhere((t) => t.plantId == id);
    _persist();
    notifyListeners();
  }

  void toggleTask(String id, bool done) {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i == -1) return;
    _tasks[i].isDone = done;
    _persist();
    notifyListeners();
  }

  void addTask(Task task) {
    _tasks.add(task);
    _persist();
    notifyListeners();
  }

  void removeTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _persist();
    notifyListeners();
  }
}
