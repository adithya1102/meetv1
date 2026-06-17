import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/extensions.dart';
import '../../data/models/terrace_model.dart';
import '../../providers/listings_provider.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/loading_shimmer.dart';
import '../../shared/widgets/primary_button.dart';
import 'widgets/photo_carousel.dart';
import 'widgets/amenity_chips.dart';
import 'widgets/light_window_card.dart';
import 'widgets/booking_calendar.dart';
import 'widgets/review_section.dart';

class ListingDetailScreen extends ConsumerStatefulWidget {
  final String terraceId;
  const ListingDetailScreen({super.key, required this.terraceId});

  @override
  ConsumerState<ListingDetailScreen> createState() =>
      _ListingDetailScreenState();
}

class _ListingDetailScreenState extends ConsumerState<ListingDetailScreen> {
  late RealtimeChannel _slotsChannel;
  SlotState? _selectedSlot;

  @override
  void initState() {
    super.initState();
    _slotsChannel = Supabase.instance.client
        .channel('terrace-slots-${widget.terraceId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'slot_holds',
          filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'terrace_id',
              value: widget.terraceId),
          callback: (_) => ref.invalidate(
              availableSlotsProvider(SlotQuery(
                  terraceId: widget.terraceId,
                  date: ref.read(selectedDateProvider(widget.terraceId))))),
        )
        .subscribe();
  }

  @override
  void dispose() {
    _slotsChannel.unsubscribe();
    super.dispose();
  }

  double _multiplier(int hour) {
    if (hour >= 16 && hour < 20) return 1.5;
    if (hour >= 7 && hour < 11) return 0.8;
    if (hour >= 20) return 1.2;
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {
    final terraceAsync = ref.watch(terraceDetailProvider(widget.terraceId));
    final selectedDate = ref.watch(selectedDateProvider(widget.terraceId));
    final slotsAsync = ref.watch(availableSlotsProvider(
        SlotQuery(terraceId: widget.terraceId, date: selectedDate)));
    final reviewsAsync = ref.watch(terraceReviewsProvider(widget.terraceId));

    return Scaffold(
      backgroundColor: kBg,
      body: terraceAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: kGreen)),
        error: (e, _) => ErrorState(
          message: 'Failed to load terrace',
          onRetry: () => ref.invalidate(terraceDetailProvider(widget.terraceId)),
        ),
        data: (terrace) => _Body(
          terrace: terrace,
          selectedDate: selectedDate,
          slotsAsync: slotsAsync,
          reviewsAsync: reviewsAsync,
          selectedSlot: _selectedSlot,
          onDateSelected: (d) {
            ref.read(selectedDateProvider(widget.terraceId).notifier).state = d;
            setState(() => _selectedSlot = null);
          },
          onSlotSelected: (s) => setState(() => _selectedSlot = s),
          multiplier: _multiplier,
          onBook: () {
            if (_selectedSlot == null) return;
            context.push('/booking/flow', extra: {
              'terraceId': terrace.id,
              'terraceName': terrace.title,
              'terraceCover': terrace.coverPhoto,
              'hostId': terrace.hostId,
              'startTime': _selectedSlot!.start.toIso8601String(),
              'endTime': _selectedSlot!.end.toIso8601String(),
              'rate': terrace.hourlyRate?.rate ?? 0,
              'maxCapacity': terrace.maxCapacity,
            });
          },
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final TerraceModel terrace;
  final DateTime selectedDate;
  final AsyncValue<List<SlotState>> slotsAsync;
  final AsyncValue<List<ReviewData>> reviewsAsync;
  final SlotState? selectedSlot;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<SlotState> onSlotSelected;
  final double Function(int) multiplier;
  final VoidCallback onBook;

  const _Body({
    required this.terrace,
    required this.selectedDate,
    required this.slotsAsync,
    required this.reviewsAsync,
    required this.selectedSlot,
    required this.onDateSelected,
    required this.onSlotSelected,
    required this.multiplier,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final rate = terrace.hourlyRate?.rate ?? 0;
    final mult = selectedSlot != null ? multiplier(selectedSlot!.start.hour) : 1.0;
    final timeCost = (rate * 2 * mult).round();
    const cleaning = 150;
    const utility = 50;
    const deposit = 500;
    final subtotal = timeCost + cleaning + utility;
    final platformFee = (subtotal * 0.18).round();
    final total = subtotal + platformFee + deposit;

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              backgroundColor: kSurface,
              leading: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_back, size: 18,
                      color: kTextPrimary),
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: PhotoCarousel(
                  photos: terrace.allPhotos,
                  creatorReady: terrace.creatorReady,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(terrace.title, style: AppTextStyles.headline),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: kTextSecondary),
                        const SizedBox(width: 4),
                        Text(
                          [
                            terrace.area,
                            if (terrace.floorLevel != null)
                              'Floor ${terrace.floorLevel}',
                            if (terrace.terraceDirection != null)
                              terrace.terraceDirection,
                          ].join(' · '),
                          style: AppTextStyles.body,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.people_outline,
                            size: 14, color: kTextSecondary),
                        const SizedBox(width: 4),
                        Text('Up to ${terrace.maxCapacity} people',
                            style: AppTextStyles.body),
                      ],
                    ),
                    if (terrace.lightData?.goldenHourStart != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '🌅 ${terrace.lightData!.goldenHourStart}–${terrace.lightData!.goldenHourEnd}',
                        style: AppTextStyles.body,
                      ),
                    ],
                    const SizedBox(height: 16),
                    AmenityChips(terrace: terrace),
                    if (terrace.creatorReady &&
                        terrace.lightData != null) ...[
                      const SizedBox(height: 16),
                      LightWindowCard(lightData: terrace.lightData!),
                    ],
                    const SizedBox(height: 24),
                    Text('Select a date', style: AppTextStyles.title),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: BookingCalendar(
                selectedDate: selectedDate,
                onDateSelected: onDateSelected,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text('Available slots', style: AppTextStyles.title),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverToBoxAdapter(
              child: slotsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: LoadingShimmer(height: 120),
                ),
                error: (e, _) => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text('Failed to load slots'),
                ),
                data: (slots) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: slots.map((s) {
                      final isSelected = selectedSlot?.start == s.start;
                      final label =
                          '${_fmt(s.start)}–${_fmt(s.end)}';
                      Color bg, fg, border;

                      switch (s.status) {
                        case SlotStatus.available:
                          bg = isSelected
                              ? kGreen
                              : kGreen.withOpacity(0.08);
                          fg = isSelected ? Colors.white : kGreen;
                          border = kGreen;
                        case SlotStatus.booked || SlotStatus.buffer:
                          bg = kError.withOpacity(0.08);
                          fg = kError;
                          border = kError.withOpacity(0.3);
                        case SlotStatus.active:
                          bg = kWarning.withOpacity(0.08);
                          fg = kWarning;
                          border = kWarning.withOpacity(0.3);
                        case SlotStatus.cutoff:
                          bg = kBg;
                          fg = kTextSecondary;
                          border = kBorder;
                      }

                      return GestureDetector(
                        onTap: s.status == SlotStatus.available
                            ? () => onSlotSelected(s)
                            : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: border),
                          ),
                          child: Text(label,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: fg)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            if (selectedSlot != null) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: _PricingCard(
                    timeCost: timeCost,
                    mult: mult,
                    cleaning: cleaning,
                    utility: utility,
                    deposit: deposit,
                    platformFee: platformFee,
                    total: total,
                  ),
                ),
              ),
            ],
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('House rules', style: AppTextStyles.title),
                    const SizedBox(height: 12),
                    if (terrace.permissions != null)
                      _RulesCard(permissions: terrace.permissions!),
                    const SizedBox(height: 24),
                    Text('Reviews', style: AppTextStyles.title),
                    const SizedBox(height: 12),
                    reviewsAsync.when(
                      loading: () => const LoadingShimmer(height: 80),
                      error: (_, __) =>
                          const Text('Failed to load reviews'),
                      data: (reviews) => ReviewSection(reviews: reviews),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: const BoxDecoration(
              color: kSurface,
              border: Border(top: BorderSide(color: kBorder)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        selectedSlot != null ? total.inr : '${rate.inr}/hr',
                        style: AppTextStyles.title,
                      ),
                      Text(
                        selectedSlot != null
                            ? 'total (incl. fees)'
                            : 'base rate',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: PrimaryButton(
                    label: selectedSlot != null
                        ? 'Book This Spot'
                        : 'Select a slot',
                    onPressed: selectedSlot != null ? onBook : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _fmt(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour < 12 ? 'AM' : 'PM';
    return '$h$period';
  }
}

class _PricingCard extends StatelessWidget {
  final int timeCost;
  final double mult;
  final int cleaning;
  final int utility;
  final int deposit;
  final int platformFee;
  final int total;

  const _PricingCard({
    required this.timeCost,
    required this.mult,
    required this.cleaning,
    required this.utility,
    required this.deposit,
    required this.platformFee,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        children: [
          _Row('Base (2hrs${mult != 1.0 ? " × ${mult}x" : ""})',
              timeCost.inr),
          _Row('Cleaning fee', cleaning.inr),
          _Row('Utility fee', utility.inr),
          _Row('Platform fee (18%)', platformFee.inr),
          const Divider(color: kBorder, height: 20),
          _Row('Security deposit', deposit.inr, isNote: true),
          const Divider(color: kBorder, height: 20),
          _Row('Total', total.inr, isBold: true),
          const SizedBox(height: 8),
          const Text(
            'Deposit returned 24hrs after booking ends',
            style: TextStyle(
                fontSize: 11, color: kTextSecondary),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final bool isNote;

  const _Row(this.label, this.value, {this.isBold = false, this.isNote = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: isNote ? kTextSecondary : kTextPrimary,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              color: kTextPrimary,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class _RulesCard extends StatelessWidget {
  final TerracePermissionsModel permissions;
  const _RulesCard({required this.permissions});

  @override
  Widget build(BuildContext context) {
    final rules = <_Rule>[
      _Rule(Icons.liquor_outlined, 'Alcohol',
          permissions.allowAlcohol, permissions.allowAlcohol),
      _Rule(Icons.smoking_rooms_outlined, 'Smoking',
          permissions.allowSmoking, permissions.allowSmoking),
      _Rule(Icons.music_note_outlined, 'Loud music',
          permissions.allowLoudMusic, permissions.allowLoudMusic),
      _Rule(Icons.lunch_dining_outlined, 'Outside food',
          permissions.allowOutsideFood, permissions.allowOutsideFood),
      _Rule(Icons.favorite_outline, 'Couples',
          permissions.allowCouples, permissions.allowCouples),
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: rules.map((r) => _RuleChip(rule: r)).toList(),
    );
  }
}

class _Rule {
  final IconData icon;
  final String label;
  final bool allowed;
  final bool _unused;
  _Rule(this.icon, this.label, this.allowed, this._unused);
}

class _RuleChip extends StatelessWidget {
  final _Rule rule;
  const _RuleChip({required this.rule});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: rule.allowed ? kGreen.withOpacity(0.08) : kError.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: rule.allowed ? kGreen.withOpacity(0.3) : kError.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(rule.icon,
              size: 14,
              color: rule.allowed ? kGreen : kError),
          const SizedBox(width: 4),
          Text(rule.label,
              style: TextStyle(
                  fontSize: 12,
                  color: rule.allowed ? kGreen : kError)),
          const SizedBox(width: 4),
          Icon(
            rule.allowed ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 12,
            color: rule.allowed ? kGreen : kError,
          ),
        ],
      ),
    );
  }
}
