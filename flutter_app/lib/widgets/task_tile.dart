import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final ValueChanged<bool> onToggle;

  const TaskTile({super.key, required this.task, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF5F5F5), width: 1)),
      ),
      child: Row(
        children: [
          _CheckCircle(isDone: task.isDone, onTap: () => onToggle(!task.isDone)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: task.isDone ? AppColors.textHint : AppColors.textPrimary,
                    decoration: task.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${task.plantEmoji} ${task.subtitle}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _StatusBadge(isDone: task.isDone),
        ],
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  final bool isDone;
  final VoidCallback onTap;

  const _CheckCircle({required this.isDone, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 26, height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDone ? AppColors.primary : Colors.transparent,
          border: Border.all(
            color: isDone ? AppColors.primary : const Color(0xFFE0E0E0),
            width: 2,
          ),
        ),
        child: isDone
            ? const Icon(Icons.check, size: 14, color: Colors.white)
            : null,
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isDone;
  const _StatusBadge({required this.isDone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: isDone ? AppColors.badgeDoneBg : AppColors.badgeTodoBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isDone ? '完成' : '待办',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isDone ? AppColors.badgeDoneFg : AppColors.badgeTodoFg,
        ),
      ),
    );
  }
}
