import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../providers/host_provider.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/secondary_button.dart';

class Step6Photos extends ConsumerWidget {
  final VoidCallback onNext;
  final String userId;

  const Step6Photos({super.key, required this.onNext, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(hostOnboardingProvider);
    final notifier = ref.read(hostOnboardingProvider.notifier);
    final photos = state.uploadedPhotoUrls;
    final canProceed = photos.length >= 3;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add Photos', style: AppTextStyles.headline),
          const SizedBox(height: 4),
          Text('Add 4–8 photos. Minimum 3 to continue.',
              style: AppTextStyles.body),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.1,
            ),
            itemCount: photos.length + (photos.length < 8 ? 1 : 0),
            itemBuilder: (_, i) {
              if (i == photos.length) {
                return GestureDetector(
                  onTap: () => notifier.uploadPhoto(userId),
                  child: Container(
                    decoration: BoxDecoration(
                      color: kBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: kGreen.withOpacity(0.5),
                          style: BorderStyle.solid),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate_outlined,
                            color: kGreen, size: 32),
                        const SizedBox(height: 6),
                        Text('Add photo',
                            style: AppTextStyles.caption
                                .copyWith(color: kGreen)),
                      ],
                    ),
                  ),
                );
              }
              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: photos[i],
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          Container(color: kBorder),
                      errorWidget: (_, __, ___) =>
                          Container(color: kBorder),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () => notifier.removePhoto(photos[i]),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: kError,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 14),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          if (!canProceed)
            Text(
              'Add ${3 - photos.length} more photo${(3 - photos.length) > 1 ? 's' : ''} to continue',
              style: AppTextStyles.caption.copyWith(color: kWarning),
            ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Continue',
            onPressed: canProceed ? onNext : null,
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: "I'll add photos later",
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}
