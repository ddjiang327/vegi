import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/plant.dart';
import '../theme/app_theme.dart';

class AddPlantScreen extends StatefulWidget {
  const AddPlantScreen({super.key});

  @override
  State<AddPlantScreen> createState() => _AddPlantScreenState();
}

class _AddPlantScreenState extends State<AddPlantScreen> {
  static const _emojis = [
    '🍅', '🥬', '🌿', '🌶', '🥒', '🧅', '🧄', '🥕',
    '🌽', '🫑', '🍆', '🍓', '🫐', '🥦', '🫛', '🌱',
    '🪴', '🍋', '🍊', '🌺', '🌸', '🌻',
  ];

  static const _emojiColors = <String, (Color, Color)>{
    '🍅': (Color(0xFFFFF8E1), Color(0xFFFFE082)),
    '🥬': (Color(0xFFF1F8E9), Color(0xFFDCEDC8)),
    '🌿': (Color(0xFFE8F5E9), Color(0xFFC8E6C9)),
    '🌶': (Color(0xFFFBE9E7), Color(0xFFFFCCBC)),
    '🥒': (Color(0xFFE8F5E9), Color(0xFFC8E6C9)),
    '🧅': (Color(0xFFFFF8E1), Color(0xFFFFE082)),
    '🧄': (Color(0xFFFAFAF0), Color(0xFFF0EEDD)),
    '🥕': (Color(0xFFFFF3E0), Color(0xFFFFCC80)),
    '🌽': (Color(0xFFFFFDE7), Color(0xFFFFEE58)),
    '🫑': (Color(0xFFE8F5E9), Color(0xFFA5D6A7)),
    '🍆': (Color(0xFFF3E5F5), Color(0xFFCE93D8)),
    '🍓': (Color(0xFFFCE4EC), Color(0xFFF48FB1)),
    '🫐': (Color(0xFFEDE7F6), Color(0xFFB39DDB)),
    '🥦': (Color(0xFFE8F5E9), Color(0xFFA5D6A7)),
    '🫛': (Color(0xFFF1F8E9), Color(0xFFDCEDC8)),
    '🌱': (Color(0xFFE8F5E9), Color(0xFFC8E6C9)),
    '🪴': (Color(0xFFF1F8E9), Color(0xFFDCEDC8)),
  };

  static const _defaultColors = (Color(0xFFE8F5E9), Color(0xFFC8E6C9));

  String _emoji = '🌱';
  final _nameCtrl = TextEditingController();
  PlantStatus _status = PlantStatus.seedling;
  int _daysSincePlanted = 0;
  int _totalDays = 60;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  bool get _canSave => _nameCtrl.text.trim().isNotEmpty;

  (Color, Color) get _colors => _emojiColors[_emoji] ?? _defaultColors;

  void _save() {
    if (!_canSave) return;
    final c = _colors;
    AppStore.instance.addPlant(Plant(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      emoji: _emoji,
      status: _status,
      waterStatus: WaterStatus.ok,
      daysSincePlanted: _daysSincePlanted,
      totalDays: _totalDays,
      cardBgStart: c.$1,
      cardBgEnd: c.$2,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors;
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
        ),
        leadingWidth: 64,
        title: const Text('添加植物'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: AnimatedOpacity(
              opacity: _canSave ? 1.0 : 0.35,
              duration: const Duration(milliseconds: 200),
              child: GestureDetector(
                onTap: _canSave ? _save : null,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('保存',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 48),
        children: [
          // Preview card
          _buildPreview(c),
          // Emoji picker
          _buildSection('选择蔬菜', _buildEmojiPicker()),
          // Name
          _buildSection('植物名称', _buildNameField()),
          // Status
          _buildSection('当前阶段', _buildStatusPicker()),
          // Days
          _buildSection('种植信息', _buildDaysFields()),
        ],
      ),
    );
  }

  Widget _buildPreview((Color, Color) c) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      height: 160,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c.$1, c.$2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: c.$2.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Text(_emoji, style: const TextStyle(fontSize: 72)),
      ),
    );
  }

  Widget _buildSection(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textHint,
                  letterSpacing: 0.3)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _buildEmojiPicker() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _emojis.map((e) {
          final selected = e == _emoji;
          return GestureDetector(
            onTap: () => setState(() => _emoji = e),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: selected ? AppColors.primarySurface : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: selected
                    ? Border.all(color: AppColors.primary, width: 2)
                    : null,
              ),
              child: Center(
                child: Text(e, style: const TextStyle(fontSize: 24)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildNameField() {
    return TextField(
      controller: _nameCtrl,
      onChanged: (_) => setState(() {}),
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        hintText: '例如：小番茄、罗勒、生菜…',
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildStatusPicker() {
    const statuses = [
      (PlantStatus.seedling, '🌱 幼苗'),
      (PlantStatus.growing, '🌿 成长期'),
      (PlantStatus.flowering, '🌸 开花期'),
      (PlantStatus.harvesting, '🍅 结果期'),
      (PlantStatus.harvested, '🎉 已采收'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: statuses.map((s) {
          final active = _status == s.$1;
          return GestureDetector(
            onTap: () => setState(() => _status = s.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(right: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.card,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                s.$2,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: active ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDaysFields() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _DaysField(
              label: '已种植天数',
              value: _daysSincePlanted,
              onChanged: (v) => setState(() => _daysSincePlanted = v),
            ),
          ),
          Container(
            width: 1,
            height: 50,
            color: const Color(0xFFF0F0F0),
            margin: const EdgeInsets.symmetric(horizontal: 16),
          ),
          Expanded(
            child: _DaysField(
              label: '总生长周期',
              value: _totalDays,
              onChanged: (v) => setState(() => _totalDays = v),
            ),
          ),
        ],
      ),
    );
  }
}

class _DaysField extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  const _DaysField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _stepBtn(
              icon: Icons.remove,
              color: const Color(0xFFF5F5F5),
              iconColor: AppColors.textSecondary,
              onTap: () => onChanged((value - 1).clamp(0, 999)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                '$value天',
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary),
              ),
            ),
            _stepBtn(
              icon: Icons.add,
              color: AppColors.primarySurface,
              iconColor: AppColors.primary,
              onTap: () => onChanged((value + 1).clamp(0, 999)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _stepBtn({
    required IconData icon,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: iconColor),
      ),
    );
  }
}
