import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_colors.dart';

class LoadingShimmer extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const LoadingShimmer({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: kBorder,
      highlightColor: kBg,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: kBorder,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class ListingCardShimmer extends StatelessWidget {
  const ListingCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: kBorder,
      highlightColor: kBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: kBorder,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 8),
          Container(height: 16, width: 180, decoration: BoxDecoration(
            color: kBorder, borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 6),
          Container(height: 12, width: 120, decoration: BoxDecoration(
            color: kBorder, borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 6),
          Container(height: 12, width: 90, decoration: BoxDecoration(
            color: kBorder, borderRadius: BorderRadius.circular(4))),
        ],
      ),
    );
  }
}
