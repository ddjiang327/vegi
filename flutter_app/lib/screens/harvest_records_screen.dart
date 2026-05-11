import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/harvest_record.dart';
import '../theme/app_theme.dart';

class HarvestRecordsScreen extends StatelessWidget {
  const HarvestRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppStore.instance,
      builder: (context, _) {
        final records = AppStore.instance.harvestRecords;
        return Scaffold(
          backgroundColor: AppColors.scaffold,
          appBar: AppBar(
            title: const Text('🎉 采收记录'),
            backgroundColor: AppColors.card,
            elevation: 0,
          ),
          body: records.isEmpty ? _buildEmpty() : _buildList(records),
        );
      },
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🌱', style: TextStyle(fontSize: 52)),
          SizedBox(height: 12),
          Text('还没有采收记录',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          SizedBox(height: 6),
          Text('把菜园里的植物标记为「已采收」\n就会出现在这里',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textHint)),
        ],
      ),
    );
  }

  Widget _buildList(List<HarvestRecord> records) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      itemCount: records.length,
      itemBuilder: (context, i) => _RecordCard(record: records[i]),
    );
  }
}

class _RecordCard extends StatelessWidget {
  final HarvestRecord record;
  const _RecordCard({required this.record});

  String _formatDate(DateTime dt) {
    return '${dt.year}年${dt.month}月${dt.day}日';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // image or emoji
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F8E9),
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.all(6),
            child: record.assetImagePath != null
                ? Image.asset(record.assetImagePath!, fit: BoxFit.contain)
                : Center(
                    child: Text(record.emoji,
                        style: const TextStyle(fontSize: 36))),
          ),
          const SizedBox(width: 14),
          // info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(record.name,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _badge('📅 种了${record.daysGrown}天',
                        const Color(0xFFE8F5E9), const Color(0xFF2E7D32)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '采收于 ${_formatDate(record.harvestedAt)}',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textHint),
                ),
              ],
            ),
          ),
          // trophy
          const Text('🏆', style: TextStyle(fontSize: 28)),
        ],
      ),
    );
  }

  Widget _badge(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}
