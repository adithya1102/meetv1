import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../providers/host_provider.dart';
import '../../../shared/widgets/primary_button.dart';

const _areas = [
  'Nanganallur', 'Adambakkam', 'Chromepet', 'Pammal',
  'Pallikaranai', 'Velachery', 'Perungudi', 'Medavakkam',
  'Tambaram', 'West Mambalam', 'T Nagar', 'Mylapore', 'Other'
];

const _floors = ['Ground', '1st', '2nd', '3rd', '4th', 'Higher'];
const _floorValues = [0, 1, 2, 3, 4, 5];
const _directions = [('N', 'NORTH'), ('S', 'SOUTH'), ('E', 'EAST'), ('W', 'WEST')];
const _sizes = ['<300 sqft', '300-500', '500-800', '800+'];

class Step2PropertyDetails extends ConsumerWidget {
  final VoidCallback onNext;
  const Step2PropertyDetails({super.key, required this.onNext});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(hostOnboardingProvider);
    final notifier = ref.read(hostOnboardingProvider.notifier);

    bool canProceed = state.area.isNotEmpty && state.addressLine.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Property Details', style: AppTextStyles.headline),
          const SizedBox(height: 4),
          Text('Tell us about your terrace location',
              style: AppTextStyles.body),
          const SizedBox(height: 24),
          Text('City', style: AppTextStyles.labelMedium),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: kBorder),
              borderRadius: BorderRadius.circular(12),
              color: kSurface,
            ),
            child: Row(
              children: [
                const Icon(Icons.location_city_outlined,
                    color: kTextSecondary, size: 18),
                const SizedBox(width: 8),
                Text('Chennai',
                    style: AppTextStyles.bodyPrimary),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Area', style: AppTextStyles.labelMedium),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: state.area.isEmpty ? null : state.area,
            hint: Text('Select area', style: AppTextStyles.body),
            decoration: const InputDecoration(),
            items: _areas
                .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                .toList(),
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(area: v ?? '')),
          ),
          const SizedBox(height: 16),
          Text('Address', style: AppTextStyles.labelMedium),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: state.addressLine,
            decoration: const InputDecoration(
                hintText: 'Door no., street, landmark'),
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(addressLine: v)),
          ),
          const SizedBox(height: 16),
          Text('Floor level', style: AppTextStyles.labelMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              _floors.length,
              (i) {
                final isSelected = state.floorLevel == _floorValues[i];
                return GestureDetector(
                  onTap: () => notifier.update(
                      (s) => s.copyWith(floorLevel: _floorValues[i])),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? kGreen.withOpacity(0.1)
                          : kSurface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: isSelected ? kGreen : kBorder),
                    ),
                    child: Text(
                      _floors[i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: isSelected ? kGreen : kTextPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Text('Terrace direction', style: AppTextStyles.labelMedium),
          const SizedBox(height: 10),
          Row(
            children: _directions.map((d) {
              final isSelected = state.terraceDirection == d.$2;
              return Expanded(
                child: GestureDetector(
                  onTap: () => notifier
                      .update((s) => s.copyWith(terraceDirection: d.$2)),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? kGreen.withOpacity(0.1)
                          : kSurface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: isSelected ? kGreen : kBorder),
                    ),
                    child: Column(
                      children: [
                        Text(
                          d.$1,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? kGreen : kTextPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text('Size', style: AppTextStyles.labelMedium),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: _sizes
                .map((s) => ButtonSegment(value: s, label: Text(s)))
                .toList(),
            selected: {state.sizeCategory},
            onSelectionChanged: (sel) => notifier
                .update((s) => s.copyWith(sizeCategory: sel.first)),
          ),
          const SizedBox(height: 16),
          Text('Max capacity', style: AppTextStyles.labelMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              IconButton(
                onPressed: state.maxCapacity > 2
                    ? () => notifier.update(
                        (s) => s.copyWith(maxCapacity: s.maxCapacity - 2))
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
                color: kGreen,
              ),
              Text('${state.maxCapacity} people',
                  style: AppTextStyles.bodyPrimary),
              IconButton(
                onPressed: state.maxCapacity < 50
                    ? () => notifier.update(
                        (s) => s.copyWith(maxCapacity: s.maxCapacity + 2))
                    : null,
                icon: const Icon(Icons.add_circle_outline),
                color: kGreen,
              ),
            ],
          ),
          const SizedBox(height: 32),
          PrimaryButton(
            label: 'Continue',
            onPressed: canProceed ? onNext : null,
          ),
        ],
      ),
    );
  }
}
