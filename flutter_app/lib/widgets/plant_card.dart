import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/plant.dart';
import '../theme/app_theme.dart';

class PlantCard extends StatelessWidget {
  final Plant plant;
  final VoidCallback? onTap;

  const PlantCard({super.key, required this.plant, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPhoto(),
            _buildInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: Container(
            height: 130,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [plant.cardBgStart, plant.cardBgEnd],
              ),
            ),
            child: plant.assetImagePath != null
                ? Padding(
                    padding: const EdgeInsets.all(10),
                    child: Image.asset(plant.assetImagePath!, fit: BoxFit.contain,
                        width: double.infinity, height: double.infinity),
                  )
                : plant.photoUrl != null
                    ? CachedNetworkImage(
                        imageUrl: plant.photoUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => _emojiPlaceholder(),
                        placeholder: (_, __) => _emojiPlaceholder(),
                      )
                    : _emojiPlaceholder(),
          ),
        ),
        Positioned(
          top: 8, right: 8,
          child: Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.favorite_border, size: 15, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _emojiPlaceholder() {
    return Center(
      child: Text(plant.emoji, style: const TextStyle(fontSize: 52)),
    );
  }

  Widget _buildInfo() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(plant.name,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          // Water status
          _StatRow(
            dotColor: AppColors.statusBlue,
            label: '水：',
            value: plant.waterLabel,
            valueColor: plant.waterStatus == WaterStatus.low
                ? AppColors.statusRed
                : AppColors.primary,
          ),
          const SizedBox(height: 3),
          // Harvest or health
          if (plant.daysToHarvest != null)
            _StatRow(
              dotColor: AppColors.statusOrange,
              label: '收获：',
              value: plant.harvestLabel!,
              valueColor: AppColors.statusOrange,
            )
          else
            _StatRow(
              dotColor: AppColors.statusGreen,
              label: '健康：',
              value: plant.statusLabel,
              valueColor: AppColors.primary,
            ),
          const SizedBox(height: 7),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: plant.progress,
              minHeight: 3,
              backgroundColor: const Color(0xFFE8E8E8),
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final Color dotColor;
  final String label;
  final String value;
  final Color valueColor;

  const _StatRow({
    required this.dotColor,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        Text(value,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: valueColor)),
      ],
    );
  }
}
