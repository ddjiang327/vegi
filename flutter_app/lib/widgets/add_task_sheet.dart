import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/plant.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';

class AddTaskSheet extends StatefulWidget {
  final DateTime date;
  const AddTaskSheet({super.key, required this.date});

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  Plant? _selectedPlant;
  TaskType _type = TaskType.water;
  final _titleCtrl = TextEditingController();

  static const _typeOptions = [
    (TaskType.water, '💧', '浇水'),
    (TaskType.fertilize, '🌿', '施肥'),
    (TaskType.check, '🔍', '检查'),
    (TaskType.harvest, '🌾', '采收'),
    (TaskType.other, '📋', '其他'),
  ];

  @override
  void initState() {
    super.initState();
    final plants = AppStore.instance.plants;
    if (plants.isNotEmpty) {
      _selectedPlant = plants.first;
      _updateTitle();
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  void _updateTitle() {
    if (_selectedPlant == null) return;
    final titles = {
      TaskType.water: '给${_selectedPlant!.name}浇水',
      TaskType.fertilize: '给${_selectedPlant!.name}施肥',
      TaskType.check: '检查${_selectedPlant!.name}',
      TaskType.harvest: '采收${_selectedPlant!.name}',
      TaskType.other: '${_selectedPlant!.name}待办',
    };
    _titleCtrl.text = titles[_type]!;
  }

  bool get _canSave =>
      _selectedPlant != null && _titleCtrl.text.trim().isNotEmpty;

  void _save() {
    if (!_canSave) return;
    final p = _selectedPlant!;
    AppStore.instance.addTask(Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      plantId: p.id,
      plantName: p.name,
      plantEmoji: p.emoji,
      type: _type,
      title: _titleCtrl.text.trim(),
      subtitle: '${p.name} · 第${p.daysSincePlanted}天',
      date: widget.date,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final plants = AppStore.instance.plants;
    final month = widget.date.month;
    final day = widget.date.day;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text('添加任务',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('$month月$day日',
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Plant selector
          if (plants.isEmpty)
            const Text('请先添加植物',
                style: TextStyle(color: AppColors.textHint))
          else ...[
            const Text('选择植物',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textHint)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: plants.map((p) {
                  final active = _selectedPlant?.id == p.id;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedPlant = p);
                      _updateTitle();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.primary
                            : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(p.emoji,
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(p.name,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: active
                                      ? Colors.white
                                      : AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Task type
            const Text('任务类型',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textHint)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _typeOptions.map((opt) {
                  final active = _type == opt.$1;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _type = opt.$1);
                      _updateTitle();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.primary
                            : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(opt.$2,
                              style: const TextStyle(fontSize: 14)),
                          const SizedBox(width: 5),
                          Text(opt.$3,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: active
                                      ? Colors.white
                                      : AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Title
            const Text('任务名称',
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textHint)),
            const SizedBox(height: 8),
            TextField(
              controller: _titleCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 20),

            // Save button
            SizedBox(
              width: double.infinity,
              child: AnimatedOpacity(
                opacity: _canSave ? 1.0 : 0.4,
                duration: const Duration(milliseconds: 200),
                child: ElevatedButton(
                  onPressed: _canSave ? _save : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text('保存任务',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
