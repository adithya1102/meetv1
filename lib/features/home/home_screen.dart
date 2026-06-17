import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/listings_provider.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/loading_shimmer.dart';
import 'widgets/listing_card.dart';
import 'widgets/search_bar_widget.dart';
import 'widgets/filter_bottom_sheet.dart';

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

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final selectedPurpose = ref.watch(selectedPurposeProvider);
    final listingsAsync = ref.watch(listingsProvider(selectedPurpose));

    final firstName = user?.fullName?.split(' ').first ?? '';
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Scaffold(
      backgroundColor: kBg,
      body: RefreshIndicator(
        color: kGreen,
        onRefresh: () async =>
            ref.invalidate(listingsProvider(selectedPurpose)),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: kSurface,
              floating: true,
              snap: true,
              elevation: 0,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: kBorder),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    firstName.isNotEmpty ? '$greeting, $firstName' : 'Find your space',
                    style: AppTextStyles.title,
                  ),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 14, color: kTextSecondary),
                      const SizedBox(width: 2),
                      Text('Chennai ▾', style: AppTextStyles.caption),
                    ],
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined,
                      color: kTextPrimary),
                  onPressed: () {},
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: SearchBarWidget(
                  onTap: () => showModalBottomSheet(
                    context: context,
                    builder: (_) => const FilterBottomSheet(),
                    isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  scrollDirection: Axis.horizontal,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemCount: _purposes.length,
                  itemBuilder: (context, i) {
                    final p = _purposes[i];
                    final isSelected = selectedPurpose == p.$2;
                    return ChoiceChip(
                      label: Text(p.$1),
                      selected: isSelected,
                      onSelected: (_) => ref
                          .read(selectedPurposeProvider.notifier)
                          .state = p.$2,
                      selectedColor: kGreen.withOpacity(0.1),
                      labelStyle: TextStyle(
                        color: isSelected ? kGreen : kTextPrimary,
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      side: BorderSide(color: isSelected ? kGreen : kBorder),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    );
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            listingsAsync.when(
              loading: () => SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverMasonryGrid.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childCount: 6,
                  itemBuilder: (_, __) => const ListingCardShimmer(),
                ),
              ),
              error: (e, _) => SliverFillRemaining(
                child: ErrorState(
                  message: 'Failed to load terraces',
                  onRetry: () =>
                      ref.invalidate(listingsProvider(selectedPurpose)),
                ),
              ),
              data: (listings) => listings.isEmpty
                  ? const SliverFillRemaining(
                      child: EmptyState(message: 'No terraces available right now'),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverMasonryGrid.count(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childCount: listings.length,
                        itemBuilder: (_, i) => ListingCard(
                          terrace: listings[i],
                          onTap: () => context.push('/listing/${listings[i].id}'),
                        ),
                      ),
                    ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/host/onboarding'),
        backgroundColor: kPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.house_outlined),
        label: const Text('Host & Earn',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
