import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/plant.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import '../widgets/plant_card.dart';
import 'plant_detail_screen.dart';
import 'vegetable_catalog_screen.dart';

class GardenScreen extends StatefulWidget {
  const GardenScreen({super.key});

  @override
  State<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends State<GardenScreen> {
  int _filterIndex = 0;
  bool _isManaging = false;
  final filters = ['全部', '生长中', '待采收', '已采收'];

  List<Plant> _filtered(List<Plant> plants) {
    switch (_filterIndex) {
      case 1:
        return plants
            .where((p) =>
                p.status == PlantStatus.growing ||
                p.status == PlantStatus.flowering)
            .toList();
      case 2:
        return plants
            .where((p) => p.status == PlantStatus.harvesting)
            .toList();
      case 3:
        return plants
            .where((p) => p.status == PlantStatus.harvested)
            .toList();
      default:
        return plants;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final plants = AppStore.instance.plants;
        final filtered = _filtered(plants);
        return Scaffold(
          backgroundColor: AppColors.scaffold,
          appBar: AppBar(
            title: const Text('🌿 我的菜园'),
            actions: [
              TextButton(
                onPressed: () => setState(() => _isManaging = !_isManaging),
                child: Text(
                  _isManaging ? '完成' : '管理',
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          body: ListView(
            children: [
              _buildStats(plants),
              _buildFilterRow(plants),
              _buildGrid(filtered),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStats(List<Plant> plants) {
    final harvestedCount =
        plants.where((p) => p.status == PlantStatus.harvested).length;
    final waterCount = AppStore.instance.tasks
        .where((t) => t.type == TaskType.water && t.isDone)
        .length;
    final totalDays = plants.fold(0, (sum, p) => sum + p.daysSincePlanted);
    final growingCount =
        plants.where((p) => p.status != PlantStatus.harvested).length;
    final stats = [
      ('🌱', '$growingCount', '在种'),
      ('🎉', '$harvestedCount', '已采收'),
      ('💧', '$waterCount', '次浇水'),
      ('📅', '$totalDays', '种植天'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: stats
            .map((s) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(s.$1, style: const TextStyle(fontSize: 20)),
                        const SizedBox(height: 2),
                        Text(s.$2,
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDark)),
                        Text(s.$3,
                            style: const TextStyle(
                                fontSize: 10, color: AppColors.textHint)),
                      ],
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildFilterRow(List<Plant> plants) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Row(
        children: filters.asMap().entries.map((e) {
          final active = _filterIndex == e.key;
          return GestureDetector(
            onTap: () => setState(() => _filterIndex = e.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color:
                    active ? AppColors.primary : const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                e.key == 0 ? '${e.value} (${plants.length})' : e.value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : const Color(0xFF555555),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGrid(List<Plant> filtered) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.78,
        ),
        itemCount: filtered.length + 1,
        itemBuilder: (context, i) {
          if (i == filtered.length) return _buildAddButton();
          final plant = filtered[i];
          if (_isManaging) {
            return Stack(
              children: [
                PlantCard(plant: plant, onTap: () {}),
                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: () => AppStore.instance.removePlant(plant.id),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD32F2F),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close,
                          color: Colors.white, size: 15),
                    ),
                  ),
                ),
              ],
            );
          }
          return PlantCard(
            plant: plant,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PlantDetailScreen(plantId: plant.id),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddButton() {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const VegetableCatalogScreen()),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAFA),
          border: Border.all(color: const Color(0xFFC8E6C9), width: 2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('＋', style: TextStyle(fontSize: 32, color: Color(0xFFA5D6A7))),
            SizedBox(height: 6),
            Text('种新的菜',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF81C784))),
          ],
        ),
      ),
    );
  }
}
