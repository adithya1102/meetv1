import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/terrace_model.dart';

class ListingCard extends StatelessWidget {
  final TerraceModel terrace;
  final VoidCallback onTap;

  const ListingCard({super.key, required this.terrace, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final rate = terrace.hourlyRate?.rate;
    final light = terrace.lightData;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16)),
                  child: terrace.coverPhoto != null
                      ? CachedNetworkImage(
                          imageUrl: terrace.coverPhoto!,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                              height: 180, color: kBorder),
                          errorWidget: (_, __, ___) => Container(
                              height: 180,
                              color: kBorder,
                              child: const Icon(Icons.landscape_outlined,
                                  color: kTextSecondary, size: 48)),
                        )
                      : Container(
                          height: 180,
                          color: kBorder,
                          child: const Center(
                            child: Icon(Icons.landscape_outlined,
                                color: kTextSecondary, size: 48),
                          ),
                        ),
                ),
                if (terrace.creatorReady)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: kGreen,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('Creator Ready',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    terrace.title,
                    style: AppTextStyles.labelMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${terrace.area} · ${terrace.floorLevel != null ? "${terrace.floorLevel}F" : ""}',
                    style: AppTextStyles.caption,
                  ),
                  if (light?.goldenHourStart != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '🌅 ${light!.goldenHourStart}–${light.goldenHourEnd}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (rate != null)
                        Text(
                          '${(rate * 2).inr} for 2hrs',
                          style: AppTextStyles.labelMedium
                              .copyWith(color: kTextPrimary),
                        ),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 13, color: kWarning),
                          const SizedBox(width: 2),
                          Text('4.8', style: AppTextStyles.caption),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
