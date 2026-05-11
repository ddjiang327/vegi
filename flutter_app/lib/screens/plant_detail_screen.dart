import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/plant.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import '../widgets/task_tile.dart';

class PlantDetailScreen extends StatelessWidget {
  final String plantId;
  const PlantDetailScreen({super.key, required this.plantId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final plant = AppStore.instance.plants
            .cast<Plant?>()
            .firstWhere((p) => p?.id == plantId, orElse: () => null);
        if (plant == null) {
          WidgetsBinding.instance.addPostFrameCallback(
              (_) => Navigator.pop(context));
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final tasks = AppStore.instance.tasks
            .where((t) => t.plantId == plantId)
            .toList();
        return _DetailView(plant: plant, tasks: tasks);
      },
    );
  }
}

class _DetailView extends StatelessWidget {
  final Plant plant;
  final List<Task> tasks;
  const _DetailView({required this.plant, required this.tasks});

  void _logAction(BuildContext context, TaskType type, String title) {
    AppStore.instance.addTask(Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      plantId: plant.id,
      plantName: plant.name,
      plantEmoji: plant.emoji,
      type: type,
      title: title,
      subtitle: '${plant.name} · 第${plant.daysSincePlanted}天',
      isDone: true,
    ));
    if (type == TaskType.water) {
      AppStore.instance.updatePlant(
          plant.copyWith(waterStatus: WaterStatus.plenty));
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('已记录：$title'),
      backgroundColor: AppColors.primaryDark,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('删除 ${plant.name}？'),
        content: const Text('删除后无法恢复，包括相关任务记录。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              AppStore.instance.removePlant(plant.id);
            },
            child: const Text('删除',
                style: TextStyle(color: AppColors.statusRed)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: CustomScrollView(
        slivers: [
          _buildHeader(context),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGrowthCard(),
                const SizedBox(height: 12),
                _buildQuickActions(context),
                const SizedBox(height: 24),
                _buildTaskSection(),
                const SizedBox(height: 24),
                _buildStatusEditor(context),
                const SizedBox(height: 24),
                _buildDeleteButton(context),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildHeader(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: plant.cardBgEnd,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back,
              color: AppColors.textPrimary, size: 20),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [plant.cardBgStart, plant.cardBgEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              if (plant.assetImagePath != null)
                Image.asset(plant.assetImagePath!,
                    width: 120, height: 120, fit: BoxFit.contain)
              else
                Text(plant.emoji,
                    style: const TextStyle(fontSize: 90)),
              const SizedBox(height: 10),
              Text(plant.name,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(plant.statusLabel,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrowthCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _StatChip(
                icon: '📅',
                label: '种植天数',
                value: '${plant.daysSincePlanted}天',
              ),
              const SizedBox(width: 8),
              _StatChip(
                icon: '🌾',
                label: plant.daysToHarvest != null ? '距采收' : '总周期',
                value: plant.daysToHarvest != null
                    ? (plant.daysToHarvest! <= 0
                        ? '可以采收！'
                        : '${plant.daysToHarvest}天')
                    : '${plant.totalDays}天',
                valueColor: plant.daysToHarvest != null &&
                        plant.daysToHarvest! <= 0
                    ? AppColors.statusOrange
                    : null,
              ),
              const SizedBox(width: 8),
              _StatChip(
                icon: '💧',
                label: '水分',
                value: plant.waterLabel,
                valueColor: plant.waterStatus == WaterStatus.low
                    ? AppColors.statusRed
                    : AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: plant.progress,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE8E8E8),
                    valueColor: AlwaysStoppedAnimation(
                      plant.progress >= 1.0
                          ? AppColors.statusOrange
                          : AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${(plant.progress * 100).toInt()}%',
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      (TaskType.water, '💧', '浇水', '更新水分'),
      (TaskType.fertilize, '🌿', '施肥', '记录施肥'),
      (TaskType.check, '🔍', '检查', '健康检查'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: actions.map((a) {
          final titles = {
            TaskType.water: '给${plant.name}浇水',
            TaskType.fertilize: '给${plant.name}施肥',
            TaskType.check: '检查${plant.name}',
          };
          return Expanded(
            child: GestureDetector(
              onTap: () => _logAction(context, a.$1, titles[a.$1]!),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(a.$2,
                        style: const TextStyle(fontSize: 26)),
                    const SizedBox(height: 4),
                    Text(a.$3,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 1),
                    Text(a.$4,
                        style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textHint)),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTaskSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Text('任务记录',
              style:
                  TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
        if (tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Text('✅', style: TextStyle(fontSize: 28)),
                  SizedBox(height: 6),
                  Text('暂无任务记录',
                      style: TextStyle(
                          fontSize: 14, color: AppColors.textHint)),
                ],
              ),
            ),
          )
        else
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: tasks
                  .asMap()
                  .entries
                  .map((e) => TaskTile(
                        task: e.value,
                        onToggle: (val) =>
                            AppStore.instance.toggleTask(e.value.id, val),
                      ))
                  .toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildStatusEditor(BuildContext context) {
    const statuses = [
      (PlantStatus.seedling, '🌱 幼苗'),
      (PlantStatus.growing, '🌿 成长期'),
      (PlantStatus.flowering, '🌸 开花期'),
      (PlantStatus.harvesting, '🍅 结果期'),
      (PlantStatus.harvested, '🎉 已采收'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('更新阶段',
              style:
                  TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: statuses.map((s) {
                final active = plant.status == s.$1;
                return GestureDetector(
                  onTap: () {
                    if (s.$1 == PlantStatus.harvested) {
                      AppStore.instance.harvestPlant(plant.id);
                    } else {
                      AppStore.instance
                          .updatePlant(plant.copyWith(status: s.$1));
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      s.$2,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: active
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeleteButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () => _confirmDelete(context),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5F5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFFCDD2)),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.delete_outline,
                  color: AppColors.statusRed, size: 18),
              SizedBox(width: 6),
              Text('删除植物',
                  style: TextStyle(
                      color: AppColors.statusRed,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.scaffold,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: AppColors.textHint)),
            const SizedBox(height: 1),
            Text(value,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: valueColor ?? AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}
