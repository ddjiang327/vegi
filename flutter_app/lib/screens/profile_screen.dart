import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/plant.dart';
import '../models/task.dart';
import '../models/harvest_record.dart';
import '../theme/app_theme.dart';
import 'harvest_records_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final plants = AppStore.instance.plants;
        final tasks = AppStore.instance.tasks;
        final name = AppStore.instance.userName;
        final harvests = AppStore.instance.harvestRecords;
        return _ProfileView(plants: plants, tasks: tasks, name: name, harvests: harvests);
      },
    );
  }
}

class _ProfileView extends StatelessWidget {
  final List<Plant> plants;
  final List<Task> tasks;
  final List<HarvestRecord> harvests;
  final String name;
  const _ProfileView(
      {required this.plants, required this.tasks, required this.name, required this.harvests});

  int get _growing =>
      plants.where((p) => p.status != PlantStatus.harvested).length;
  int get _harvested => harvests.length;
  int get _doneTasks => tasks.where((t) => t.isDone).length;
  int get _waterCount =>
      tasks.where((t) => t.type == TaskType.water && t.isDone).length;

  List<_Achievement> get _achievements => [
        _Achievement(
          emoji: '🌱',
          title: '新手园丁',
          desc: '添加第一棵植物',
          unlocked: plants.isNotEmpty,
        ),
        _Achievement(
          emoji: '💧',
          title: '浇水达人',
          desc: '完成5次浇水',
          unlocked: _waterCount >= 5,
        ),
        _Achievement(
          emoji: '🎉',
          title: '丰收时刻',
          desc: '完成第一次采收',
          unlocked: _harvested >= 1,
        ),
        _Achievement(
          emoji: '🌈',
          title: '多样种植',
          desc: '同时种3种蔬菜',
          unlocked: plants.length >= 3,
        ),
        _Achievement(
          emoji: '✅',
          title: '勤劳园丁',
          desc: '完成10个任务',
          unlocked: _doneTasks >= 10,
        ),
        _Achievement(
          emoji: '🏆',
          title: '园艺专家',
          desc: '种植5种以上蔬菜',
          unlocked: plants.length >= 5,
        ),
      ];

  void _editName(BuildContext context) {
    final ctrl = TextEditingController(text: name);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('修改昵称'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: '输入你的名字'),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              AppStore.instance.setUserName(ctrl.text);
              Navigator.pop(context);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('重置所有数据？'),
        content: const Text('这将删除所有植物、任务记录，恢复到初始示例数据。此操作无法撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              AppStore.instance.resetData();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('数据已重置'),
                behavior: SnackBarBehavior.floating,
              ));
            },
            child: const Text('重置',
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
      body: ListView(
        children: [
          _buildHeader(context),
          _buildStats(),
          const SizedBox(height: 20),
          _buildAchievements(),
          const SizedBox(height: 20),
          _buildSettings(context),
          const SizedBox(height: 20),
          _buildDangerZone(context),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final maxDays = plants.isEmpty
        ? 0
        : plants.map((p) => p.daysSincePlanted).reduce(
            (a, b) => a > b ? a : b);

    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 20, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF43A047)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          // Avatar
          GestureDetector(
            onTap: () => _editName(context),
            child: Stack(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.2),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.5), width: 2),
                  ),
                  child: Center(
                    child: Text(initial,
                        style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.edit,
                        size: 13, color: AppColors.primaryDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _editName(context),
            child: Text(name,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
          ),
          const SizedBox(height: 4),
          Text(
            plants.isEmpty
                ? '还没有种植任何植物'
                : '种植 ${plants.length} 种蔬菜 · 最长 $maxDays 天',
            style: TextStyle(
                fontSize: 13, color: Colors.white.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    final stats = [
      ('🌱', '$_growing', '在种'),
      ('🎉', '$_harvested', '已采收'),
      ('✅', '$_doneTasks', '完成任务'),
      ('💧', '$_waterCount', '浇水次数'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: stats
            .map((s) => Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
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
                        Text(s.$1,
                            style: const TextStyle(fontSize: 20)),
                        const SizedBox(height: 2),
                        Text(s.$2,
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDark)),
                        Text(s.$3,
                            style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textHint)),
                      ],
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildAchievements() {
    final achievements = _achievements;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('成就徽章',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              Text(
                '${achievements.where((a) => a.unlocked).length}/${achievements.length}',
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textHint),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.0,
            children: achievements
                .map((a) => _AchievementCard(achievement: a))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSettings(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('设置',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _SettingsRow(
                  icon: '🎉',
                  label: '采收记录',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$_harvested次',
                          style: const TextStyle(
                              fontSize: 14, color: AppColors.textHint)),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right,
                          color: AppColors.textHint, size: 18),
                    ],
                  ),
                  onTap: (context) => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const HarvestRecordsScreen())),
                ),
                const Divider(height: 1, indent: 52),
                _SettingsRow(
                  icon: '🔔',
                  label: '浇水提醒',
                  trailing: Switch(
                    value: true,
                    onChanged: (_) {},
                    activeColor: AppColors.primary,
                  ),
                ),
                const Divider(height: 1, indent: 52),
                _SettingsRow(
                  icon: '⏰',
                  label: '提醒时间',
                  trailing: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('08:00',
                          style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textHint)),
                      SizedBox(width: 4),
                      Icon(Icons.chevron_right,
                          color: AppColors.textHint, size: 18),
                    ],
                  ),
                ),
                const Divider(height: 1, indent: 52),
                _SettingsRow(
                  icon: '🌙',
                  label: '深色模式',
                  trailing: Switch(
                    value: false,
                    onChanged: (_) {},
                    activeColor: AppColors.primary,
                  ),
                ),
                const Divider(height: 1, indent: 52),
                _SettingsRow(
                  icon: 'ℹ️',
                  label: '关于',
                  trailing: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('v1.0.0',
                          style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textHint)),
                      SizedBox(width: 4),
                      Icon(Icons.chevron_right,
                          color: AppColors.textHint, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDangerZone(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () => _confirmReset(context),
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
              Icon(Icons.refresh,
                  color: AppColors.statusRed, size: 18),
              SizedBox(width: 6),
              Text('重置所有数据',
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

class _Achievement {
  final String emoji;
  final String title;
  final String desc;
  final bool unlocked;
  const _Achievement({
    required this.emoji,
    required this.title,
    required this.desc,
    required this.unlocked,
  });
}

class _AchievementCard extends StatelessWidget {
  final _Achievement achievement;
  const _AchievementCard({required this.achievement});

  @override
  Widget build(BuildContext context) {
    final unlocked = achievement.unlocked;
    return Container(
      decoration: BoxDecoration(
        color: unlocked ? AppColors.card : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(14),
        border: unlocked
            ? Border.all(color: AppColors.primaryBorder)
            : null,
        boxShadow: unlocked
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ColorFiltered(
            colorFilter: unlocked
                ? const ColorFilter.mode(
                    Colors.transparent, BlendMode.multiply)
                : const ColorFilter.matrix([
                    0.2126, 0.7152, 0.0722, 0, 0,
                    0.2126, 0.7152, 0.0722, 0, 0,
                    0.2126, 0.7152, 0.0722, 0, 0,
                    0,      0,      0,      1, 0,
                  ]),
            child: Text(achievement.emoji,
                style: TextStyle(
                    fontSize: unlocked ? 28 : 24,
                    color: unlocked ? null : Colors.grey)),
          ),
          const SizedBox(height: 5),
          Text(achievement.title,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: unlocked
                      ? AppColors.textPrimary
                      : AppColors.textHint)),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(achievement.desc,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 9,
                    color: unlocked
                        ? AppColors.textSecondary
                        : AppColors.textHint)),
          ),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final String icon;
  final String label;
  final Widget trailing;
  final void Function(BuildContext)? onTap;
  const _SettingsRow(
      {required this.icon,
      required this.label,
      required this.trailing,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap != null ? () => onTap!(context) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textPrimary)),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
