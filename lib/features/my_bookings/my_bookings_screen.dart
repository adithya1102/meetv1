import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../data/models/booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../shared/widgets/app_bar_widget.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/loading_shimmer.dart';
import '../../shared/widgets/primary_button.dart';

class MyBookingsScreen extends ConsumerStatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen> {
  late RealtimeChannel _bookingsChannel;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    final userId = ref.read(currentUserProvider)?.id;
    if (userId != null) {
      _bookingsChannel = Supabase.instance.client
          .channel('user-bookings-$userId')
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'bookings',
            filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'guest_id',
                value: userId),
            callback: (_) => ref.invalidate(userBookingsProvider),
          )
          .subscribe();
    }
  }

  @override
  void dispose() {
    _bookingsChannel.unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(userBookingsProvider);

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBarWidget(
        title: 'My Bookings',
        showBack: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Upcoming')),
                ButtonSegment(value: 1, label: Text('Past')),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => setState(() => _tab = s.first),
              style: ButtonStyle(
                textStyle: WidgetStatePropertyAll(AppTextStyles.caption),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
      body: bookingsAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: 4,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, __) => const LoadingShimmer(height: 96),
        ),
        error: (e, _) => ErrorState(
          message: 'Failed to load bookings',
          onRetry: () => ref.invalidate(userBookingsProvider),
        ),
        data: (all) {
          final filtered = _tab == 0
              ? all.where((b) => b.isUpcoming).toList()
              : all.where((b) => b.isPast).toList();

          if (filtered.isEmpty) {
            return EmptyState(
              message: AppStrings.noBookings,
              ctaLabel: 'Explore terraces',
              onCta: () {},
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => _BookingCard(
              booking: filtered[i],
              onTap: () => _showDetail(context, filtered[i]),
            ),
          );
        },
      ),
    );
  }

  void _showDetail(BuildContext context, BookingModel booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _BookingDetailSheet(
        booking: booking,
        onCancel: () async {
          Navigator.of(context).pop();
          await ref.read(bookingNotifierProvider.notifier).cancelBooking(booking.id);
          ref.invalidate(userBookingsProvider);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Booking cancelled')),
            );
          }
        },
        onReview: () {
          Navigator.of(context).pop();
          _showReviewDialog(context, booking);
        },
      ),
    );
  }

  void _showReviewDialog(BuildContext context, BookingModel booking) {
    int rating = 5;
    final commentCtrl = TextEditingController();
    final userId = ref.read(currentUserProvider)?.id;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Leave a review'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (i) => IconButton(
                    icon: Icon(
                      i < rating ? Icons.star : Icons.star_border,
                      color: kWarning,
                    ),
                    onPressed: () => setState(() => rating = i + 1),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                    hintText: 'Share your experience...'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                if (userId == null) return;
                await ref
                    .read(bookingNotifierProvider.notifier)
                    .submitReview(
                      bookingId: booking.id,
                      reviewerId: userId,
                      revieweeId: booking.terraceId,
                      rating: rating,
                      comment: commentCtrl.text,
                    );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Review submitted!')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: kGreen),
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;

  const _BookingCard({required this.booking, required this.onTap});

  Color get _statusColor {
    switch (booking.status) {
      case 'CONFIRMED':
        return kGreen;
      case 'ACTIVE':
        return kWarning;
      case 'COMPLETED':
        return kTextSecondary;
      case 'CANCELLED':
        return kError;
      default:
        return kTextSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: booking.terraceCoverPhoto != null
                  ? CachedNetworkImage(
                      imageUrl: booking.terraceCoverPhoto!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                          width: 60,
                          height: 60,
                          color: kBorder,
                          child: const Icon(Icons.landscape_outlined,
                              color: kTextSecondary)),
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      color: kBorder,
                      child: const Icon(Icons.landscape_outlined,
                          color: kTextSecondary)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.terraceName ?? 'Terrace',
                    style: AppTextStyles.labelMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('EEE, MMM d').format(booking.startTime),
                    style: AppTextStyles.caption,
                  ),
                  Text(
                    '${DateFormat('h:mm a').format(booking.startTime)} – ${DateFormat('h:mm a').format(booking.endTime)}',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                booking.status,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _statusColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingDetailSheet extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onCancel;
  final VoidCallback onReview;

  const _BookingDetailSheet({
    required this.booking,
    required this.onCancel,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      maxChildSize: 0.92,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: kBorder,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Text('Booking Details', style: AppTextStyles.title),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kBorder),
              ),
              child: Text(
                'ID: ${booking.shortId}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: kTextPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            _Row('Terrace', booking.terraceName ?? ''),
            _Row('Date', DateFormat('EEE, MMM d, yyyy').format(booking.startTime)),
            _Row('Time',
                '${DateFormat('h:mm a').format(booking.startTime)} – ${DateFormat('h:mm a').format(booking.endTime)}'),
            _Row('Guests', '${booking.guestCount}'),
            _Row('Status', booking.status),
            if (booking.totalCharged != null)
              _Row('Total', '₹${booking.totalCharged!.toInt()}'),
            const SizedBox(height: 24),
            if (booking.status == 'CONFIRMED')
              PrimaryButton(
                label: 'Cancel Booking',
                onPressed: onCancel,
                color: kError,
              ),
            if (booking.status == 'COMPLETED') ...[
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Leave a Review',
                onPressed: onReview,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label,
                style: AppTextStyles.caption
                    .copyWith(fontWeight: FontWeight.w500)),
          ),
          Expanded(child: Text(value, style: AppTextStyles.bodyPrimary)),
        ],
      ),
    );
  }
}
