import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../data/vegetable_catalog.dart';
import '../models/plant.dart';
import '../theme/app_theme.dart';

class VegetableCatalogScreen extends StatefulWidget {
  const VegetableCatalogScreen({super.key});

  @override
  State<VegetableCatalogScreen> createState() => _VegetableCatalogScreenState();
}

class _VegetableCatalogScreenState extends State<VegetableCatalogScreen> {
  int _catIndex = 0;

  List<VegetableInfo> get _filtered {
    if (_catIndex == 0) return vegetableCatalog;
    final cat = vegCategories[_catIndex];
    return vegetableCatalog.where((v) => v.category == cat).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        title: const Text('🌿 蔬菜百科'),
        backgroundColor: AppColors.card,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(child: _buildGrid()),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      color: AppColors.card,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          children: vegCategories.asMap().entries.map((e) {
            final active = _catIndex == e.key;
            return GestureDetector(
              onTap: () => setState(() => _catIndex = e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : const Color(0xFFF0F0F0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  e.value,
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
      ),
    );
  }

  Widget _buildGrid() {
    final items = _filtered;
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.82,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) => _VegCard(
        veg: items[i],
        onTap: () => _showDetail(items[i]),
      ),
    );
  }

  void _showDetail(VegetableInfo veg) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetailSheet(veg: veg),
    );
  }
}

// ──────────────────────────────────────────────────────────
// Vegetable card in the grid
// ──────────────────────────────────────────────────────────

class _VegCard extends StatelessWidget {
  final VegetableInfo veg;
  final VoidCallback onTap;

  const _VegCard({required this.veg, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = cardColors(veg);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.$1, colors.$2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: colors.$2.withAlpha(100),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (veg.imagePath != null)
              Image.asset(veg.imagePath!, width: 62, height: 62, fit: BoxFit.contain)
            else
              Text(veg.emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(height: 6),
            Text(
              veg.name,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1B5E20),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              veg.growthDays,
              style: const TextStyle(fontSize: 10, color: Color(0xFF558B2F)),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────
// Detail bottom sheet
// ──────────────────────────────────────────────────────────

class _DetailSheet extends StatefulWidget {
  final VegetableInfo veg;
  const _DetailSheet({required this.veg});

  @override
  State<_DetailSheet> createState() => _DetailSheetState();
}

class _DetailSheetState extends State<_DetailSheet> {
  int _daysSincePlanted = 0;
  bool _added = false;

  void _addToGarden() {
    final colors = cardColors(widget.veg);
    AppStore.instance.addPlant(Plant(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: widget.veg.name,
      emoji: widget.veg.emoji,
      assetImagePath: widget.veg.imagePath,
      status: PlantStatus.seedling,
      waterStatus: WaterStatus.ok,
      daysSincePlanted: _daysSincePlanted,
      totalDays: widget.veg.totalDays,
      cardBgStart: colors.$1,
      cardBgEnd: colors.$2,
    ));
    setState(() => _added = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final veg = widget.veg;
    final colors = cardColors(veg);

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      minChildSize: 0.5,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF8F8F8),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          controller: controller,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          children: [
            // drag handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10, bottom: 4),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDDDDD),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // colored header
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.$1, colors.$2],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  if (veg.imagePath != null)
                    Image.asset(veg.imagePath!, width: 100, height: 100, fit: BoxFit.contain)
                  else
                    Text(veg.emoji, style: const TextStyle(fontSize: 64)),
                  const SizedBox(height: 8),
                  Text(
                    veg.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(160),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      veg.category,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // info card
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(13),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _infoRow('🗓', '种植周期', veg.growthDays, isFirst: true),
                  _divider(),
                  _infoRow('💧', '水分需求', veg.waterNeeds),
                  _divider(),
                  _infoRow('☀️', '光照需求', veg.lightNeeds),
                  _divider(),
                  _infoRow('🪴', '种植方法', veg.plantingMethod),
                  _divider(),
                  _infoRow('⚠️', '注意事项', veg.notes, isLast: true),
                ],
              ),
            ),
            // watering schedule
            if (veg.waterSchedule != null)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(13),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
                      child: Text('💧 浇水参考',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1B5E20))),
                    ),
                    _waterRow('喜水类型', veg.waterSchedule!.waterType, isFirst: true),
                    _waterDivider(),
                    _waterRow('🌸 春秋', veg.waterSchedule!.springAutumn),
                    _waterDivider(),
                    _waterRow('☀️ 夏天', veg.waterSchedule!.summer),
                    _waterDivider(),
                    _waterRow('❄️ 冬天', veg.waterSchedule!.winter),
                    _waterDivider(),
                    _waterRow('📌 特别注意', veg.waterSchedule!.note, isLast: true, highlight: true),
                  ],
                ),
              ),
            // days stepper
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Text('已种植天数',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF333333))),
                  const Spacer(),
                  _stepBtn(Icons.remove,
                      () => setState(() => _daysSincePlanted = (_daysSincePlanted - 1).clamp(0, 999))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      '$_daysSincePlanted天',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primaryDark),
                    ),
                  ),
                  _stepBtn(Icons.add,
                      () => setState(() => _daysSincePlanted = (_daysSincePlanted + 1).clamp(0, 999))),
                ],
              ),
            ),
            // add button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: GestureDetector(
                onTap: _added ? null : _addToGarden,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 54,
                  decoration: BoxDecoration(
                    color: _added ? const Color(0xFF66BB6A) : AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withAlpha(77),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _added ? '✅ 已加入菜园！' : '＋ 加入我的菜园',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String icon, String label, String value,
      {bool isFirst = false, bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, isFirst ? 16 : 12, 16, isLast ? 16 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 10),
          SizedBox(
            width: 64,
            child: Text(label,
                style: const TextStyle(fontSize: 13, color: Color(0xFF888888), fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontSize: 13, color: Color(0xFF222222), fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 42, color: Color(0xFFF0F0F0));

  Widget _waterRow(String label, String value,
      {bool isFirst = false, bool isLast = false, bool highlight = false}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, isFirst ? 0 : 10, 16, isLast ? 14 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(label,
                style: const TextStyle(fontSize: 12, color: Color(0xFF888888), fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: highlight ? FontWeight.w600 : FontWeight.w500,
                  color: highlight ? const Color(0xFF1565C0) : const Color(0xFF222222),
                )),
          ),
        ],
      ),
    );
  }

  Widget _waterDivider() => const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF5F5F5));

  Widget _stepBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.primarySurface,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: AppColors.primary),
      ),
    );
  }
}
