import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/plant.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import '../widgets/task_tile.dart';
import '../widgets/add_task_sheet.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _currentMonth;
  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month, 1);
    _selectedDay = now.day;
  }

  DateTime get _selectedDate =>
      DateTime(_currentMonth.year, _currentMonth.month, _selectedDay);

  int get _daysInCurrentMonth =>
      DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;

  void _prevMonth() {
    setState(() {
      _currentMonth =
          DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
      final max = _daysInCurrentMonth;
      if (_selectedDay > max) _selectedDay = max;
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth =
          DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
      final max = _daysInCurrentMonth;
      if (_selectedDay > max) _selectedDay = max;
    });
  }

  Set<int> _daysWithTasks(List<Task> tasks) {
    return tasks
        .where((t) =>
            t.date.year == _currentMonth.year &&
            t.date.month == _currentMonth.month)
        .map((t) => t.date.day)
        .toSet();
  }

  List<Task> _tasksForDay(List<Task> tasks) {
    return tasks
        .where((t) =>
            t.date.year == _currentMonth.year &&
            t.date.month == _currentMonth.month &&
            t.date.day == _selectedDay)
        .toList();
  }

  void _openAddTask() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTaskSheet(date: _selectedDate),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final tasks = AppStore.instance.tasks;
        final plants = AppStore.instance.plants;
        final dotDays = _daysWithTasks(tasks);
        final dayTasks = _tasksForDay(tasks);

        return Scaffold(
          backgroundColor: AppColors.scaffold,
          appBar: AppBar(
            title: const Text('📅 种植日历'),
            actions: [
              TextButton(
                onPressed: _openAddTask,
                child: const Text('+ 添加',
                    style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          body: ListView(
            children: [
              _buildMonthNav(),
              _buildCalendarGrid(dotDays),
              const Divider(
                  height: 8, thickness: 8, color: Color(0xFFF3F4F6)),
              _buildDayTasks(dayTasks),
              const Divider(
                  height: 8, thickness: 8, color: Color(0xFFF3F4F6)),
              _buildMilestones(plants),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMonthNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: [
          _navBtn('‹', _prevMonth),
          Expanded(
            child: Center(
              child: Text(
                '${_currentMonth.year}年${_currentMonth.month}月',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          _navBtn('›', _nextMonth),
        ],
      ),
    );
  }

  Widget _navBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: Color(0xFFF5F5F5),
          shape: BoxShape.circle,
        ),
        child: Center(
            child: Text(label, style: const TextStyle(fontSize: 16))),
      ),
    );
  }

  Widget _buildCalendarGrid(Set<int> dotDays) {
    const weekLabels = ['日', '一', '二', '三', '四', '五', '六'];
    final firstWeekday = _currentMonth.weekday % 7; // Sun=0
    final daysInMonth = _daysInCurrentMonth;
    final now = DateTime.now();
    final isCurrentMonth = _currentMonth.year == now.year &&
        _currentMonth.month == now.month;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Column(
        children: [
          Row(
            children: weekLabels
                .map((d) => Expanded(
                      child: Center(
                        child: Text(d,
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textHint,
                                fontWeight: FontWeight.w500)),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: firstWeekday + daysInMonth,
            itemBuilder: (context, i) {
              if (i < firstWeekday) return const SizedBox.shrink();
              final day = i - firstWeekday + 1;
              final isToday = isCurrentMonth && day == now.day;
              final isSelected = day == _selectedDay;
              final hasDot = dotDays.contains(day);

              return GestureDetector(
                onTap: () => setState(() => _selectedDay = day),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isToday
                            ? AppColors.primary
                            : isSelected
                                ? AppColors.primarySurface
                                : Colors.transparent,
                      ),
                      child: Center(
                        child: Text(
                          '$day',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isToday
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: isToday
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    if (hasDot)
                      Positioned(
                        bottom: 3,
                        child: Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isToday
                                ? Colors.white
                                : AppColors.primaryLight,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDayTasks(List<Task> dayTasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${_currentMonth.month}月${_selectedDay}日的任务',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              GestureDetector(
                onTap: _openAddTask,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text('+ 添加',
                      style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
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
          child: dayTasks.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Column(
                      children: [
                        Text('🌿', style: TextStyle(fontSize: 28)),
                        SizedBox(height: 6),
                        Text('这天没有任务',
                            style: TextStyle(
                                fontSize: 14,
                                color: AppColors.textHint)),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: dayTasks
                      .map((t) => TaskTile(
                            task: t,
                            onToggle: (val) =>
                                AppStore.instance.toggleTask(t.id, val),
                          ))
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildMilestones(List<Plant> plants) {
    final now = DateTime.now();
    final upcoming = plants
        .where((p) => p.daysToHarvest != null)
        .toList()
      ..sort((a, b) => a.daysToHarvest!.compareTo(b.daysToHarvest!));

    if (upcoming.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Text('🌱 近期里程碑',
              style:
                  TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
        ...upcoming.take(4).map((p) {
          final days = p.daysToHarvest!;
          final date = now.add(Duration(days: days));
          final isLast = p == upcoming.take(4).last;

          String dateStr;
          if (days <= 0) {
            dateStr = '今天';
          } else if (days == 1) {
            dateStr = '明天';
          } else {
            dateStr =
                '${date.month}月${date.day}日（${days}天后）';
          }

          final Color dotColor;
          final String badge;
          final Color badgeBg;
          final Color badgeFg;

          if (days <= 0) {
            dotColor = AppColors.statusOrange;
            badge = '立即采收';
            badgeBg = AppColors.badgeTodoBg;
            badgeFg = AppColors.badgeTodoFg;
          } else if (days <= 3) {
            dotColor = AppColors.statusOrange;
            badge = '即将到来';
            badgeBg = AppColors.badgeTodoBg;
            badgeFg = AppColors.badgeTodoFg;
          } else {
            dotColor = AppColors.primary;
            badge = '采收';
            badgeBg = AppColors.badgeDoneBg;
            badgeFg = AppColors.badgeDoneFg;
          }

          return _MilestoneRow(
            dateStr: dateStr,
            text: '${p.emoji} ${p.name} — 可以开始采收',
            dotColor: dotColor,
            badge: badge,
            badgeBg: badgeBg,
            badgeFg: badgeFg,
            isLast: isLast,
          );
        }),
      ],
    );
  }
}

class _MilestoneRow extends StatelessWidget {
  final String dateStr;
  final String text;
  final Color dotColor;
  final String badge;
  final Color badgeBg;
  final Color badgeFg;
  final bool isLast;

  const _MilestoneRow({
    required this.dateStr,
    required this.text,
    required this.dotColor,
    required this.badge,
    required this.badgeBg,
    required this.badgeFg,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                      color: dotColor, shape: BoxShape.circle),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                        width: 2, color: const Color(0xFFE0E0E0)),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dateStr,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textHint)),
                    const SizedBox(height: 2),
                    Text(text,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(badge,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: badgeFg)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
