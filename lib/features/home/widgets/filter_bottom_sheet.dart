import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../providers/listings_provider.dart';
import '../../../shared/widgets/primary_button.dart';

const _purposes = [
  ('All', null),
  ('Photography', 'PHOTOGRAPHY'),
  ('Reels', 'REELS_CONTENT'),
  ('Events', 'BIRTHDAY'),
  ('Games', 'SPORTS_GAMES'),
  ('Couples', 'COUPLE_DATE'),
  ('Dining', 'FOOD_DINING'),
  ('Other', 'OTHER'),
];

class FilterBottomSheet extends ConsumerWidget {
  const FilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedPurposeProvider);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: kBorder, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Text('Filter by purpose', style: AppTextStyles.title),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _purposes.map((p) {
              final isSelected = selected == p.$2;
              return ChoiceChip(
                label: Text(p.$1),
                selected: isSelected,
                onSelected: (_) =>
                    ref.read(selectedPurposeProvider.notifier).state = p.$2,
                selectedColor: kGreen.withOpacity(0.1),
                labelStyle: TextStyle(
                  color: isSelected ? kGreen : kTextPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                side: BorderSide(color: isSelected ? kGreen : kBorder),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Apply',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
