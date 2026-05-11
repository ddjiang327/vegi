import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/plant.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import '../widgets/plant_card.dart';
import '../widgets/task_tile.dart';
import '../widgets/harvest_banner.dart';
import 'plant_detail_screen.dart';
import 'vegetable_catalog_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onViewGarden;
  const HomeScreen({super.key, this.onViewGarden});

  Plant? _nearestHarvestPlant(List<Plant> plants) {
    final harvesting = plants
        .where((p) => p.daysToHarvest != null && p.daysToHarvest! > 0)
        .toList()
      ..sort((a, b) => a.daysToHarvest!.compareTo(b.daysToHarvest!));
    return harvesting.isEmpty ? null : harvesting.first;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final plants = AppStore.instance.plants;
        final tasks = AppStore.instance.tasks;
        final pending = tasks.where((t) => !t.isDone).length;
        final harvestPlant = _nearestHarvestPlant(plants);

        return Scaffold(
          backgroundColor: AppColors.scaffold,
          body: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  _buildHeader(context, pending),
                  _buildSearchBar(),
                  _buildSeedStoreBanner(context),
                  _buildSectionHeader('我的菜园',
                      action: '查看全部', onAction: onViewGarden),
                  _buildPlantGrid(plants),
                  _buildSectionHeader('Community Insights'),
                  _buildCommunityCard(harvestPlant),
                  _buildSectionHeader('📋 今日待办'),
                  _buildTaskList(tasks),
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
              if (harvestPlant != null)
                Positioned(
                  bottom: 80,
                  left: 0,
                  right: 0,
                  child: HarvestBanner(plant: harvestPlant),
                ),
            ],
          ),
        );
      },
    );
  }

  static const _showcaseImages = [
    'assets/vegetables/番茄.png',
    'assets/vegetables/黄瓜.png',
    'assets/vegetables/生菜.png',
    'assets/vegetables/辣椒.png',
    'assets/vegetables/菠菜.png',
    'assets/vegetables/胡萝卜.png',
  ];

  SliverToBoxAdapter _buildSeedStoreBanner(BuildContext context) {
    return SliverToBoxAdapter(
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const VegetableCatalogScreen()),
        ),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          height: 88,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1B5E20).withAlpha(80),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // stacked veg images
              SizedBox(
                width: 148,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: List.generate(_showcaseImages.length, (i) {
                    return Positioned(
                      left: 12.0 + i * 22.0,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withAlpha(25),
                            border: Border.all(
                                color: Colors.white.withAlpha(60), width: 1.5),
                          ),
                          padding: const EdgeInsets.all(4),
                          child: Image.asset(_showcaseImages[i],
                              fit: BoxFit.contain),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              // text + button
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        '🌱 种子商店',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '蔬菜种植指南',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withAlpha(180),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '去逛逛 →',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildHeader(BuildContext context, int pending) {
    return SliverToBoxAdapter(
      child: Container(
        color: AppColors.card,
        padding: EdgeInsets.fromLTRB(
            20, MediaQuery.of(context).padding.top + 14, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🌿 阳台菜园',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: 2),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textHint),
                          children: [
                            const TextSpan(text: '今天有 '),
                            TextSpan(
                              text: '$pending',
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700),
                            ),
                            const TextSpan(text: ' 个任务'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 40, height: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppColors.primaryLight, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Text('🌱', style: TextStyle(fontSize: 20)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildSearchBar() {
    return SliverToBoxAdapter(
      child: Container(
        color: AppColors.card,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: TextField(
          readOnly: true,
          decoration: InputDecoration(
            hintText: '搜索蔬菜、小贴士...',
            prefixIcon: const Icon(Icons.search, color: AppColors.textHint, size: 20),
            filled: true,
            fillColor: AppColors.inputBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          ),
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildSectionHeader(String title,
      {String? action, VoidCallback? onAction}) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
            ),
            if (action != null)
              GestureDetector(
                onTap: onAction,
                child: Text(action,
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.primaryLight,
                        fontWeight: FontWeight.w500)),
              ),
          ],
        ),
      ),
    );
  }

  SliverPadding _buildPlantGrid(List<Plant> plants) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) => PlantCard(
            plant: plants[index],
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    PlantDetailScreen(plantId: plants[index].id),
              ),
            ),
          ),
          childCount: plants.length,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.78,
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildCommunityCard(Plant? harvest) {
    if (harvest == null) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Text(harvest.emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${harvest.name}快结果了！',
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 3),
                    Text('预计还有 ${harvest.daysToHarvest} 天可以采收',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textHint)),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: harvest.progress,
                        minHeight: 3,
                        backgroundColor: const Color(0xFFE8E8E8),
                        valueColor:
                            const AlwaysStoppedAnimation(AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildTaskList(List<Task> tasks) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: tasks.asMap().entries.map((entry) {
              final i = entry.key;
              final task = entry.value;
              return ClipRRect(
                borderRadius: BorderRadius.vertical(
                  top: i == 0 ? const Radius.circular(16) : Radius.zero,
                  bottom: i == tasks.length - 1
                      ? const Radius.circular(16)
                      : Radius.zero,
                ),
                child: TaskTile(
                  task: task,
                  onToggle: (val) => AppStore.instance.toggleTask(task.id, val),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
