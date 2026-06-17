import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/extensions.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../shared/widgets/app_bar_widget.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/secondary_button.dart';

class BookingConfirmScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> params;
  const BookingConfirmScreen({super.key, required this.params});

  @override
  ConsumerState<BookingConfirmScreen> createState() =>
      _BookingConfirmScreenState();
}

class _BookingConfirmScreenState
    extends ConsumerState<BookingConfirmScreen> {
  bool _isCreating = false;

  DateTime get _start =>
      DateTime.parse(widget.params['startTime'] as String);
  DateTime get _end =>
      DateTime.parse(widget.params['endTime'] as String);

  Future<void> _confirmBooking() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isCreating = true);
    try {
      final booking =
          await ref.read(bookingNotifierProvider.notifier).createBooking(
                guestId: user.id,
                terraceId: widget.params['terraceId'] as String,
                startTime: _start,
                endTime: _end,
                purpose: widget.params['purpose'] as String,
                guestCount: widget.params['guestCount'] as int,
                ratePerUnit: widget.params['rate'] as int,
                hostId: widget.params['hostId'] as String,
              );

      if (mounted) {
        context.go('/booking/success', extra: {
          'bookingId': booking.id,
          'terraceName': widget.params['terraceName'],
          'startTime': widget.params['startTime'],
          'endTime': widget.params['endTime'],
          'total': widget.params['totalCharged'],
        });
      }
    } catch (e) {
      if (mounted) {
        final msg = e.toString().contains('SLOT_TAKEN')
            ? AppStrings.slotTaken
            : e.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: kError),
        );
        if (e.toString().contains('SLOT_TAKEN')) {
          context.pop();
        }
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = (widget.params['totalCharged'] as num?)?.toDouble() ?? 0;

    return Scaffold(
      backgroundColor: kBg,
      appBar: const AppBarWidget(title: 'Confirm Booking'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SummaryCard(
              terraceName: widget.params['terraceName'] as String? ?? '',
              cover: widget.params['terraceCover'] as String?,
              start: _start,
              end: _end,
              guestCount: widget.params['guestCount'] as int? ?? 1,
              purpose: widget.params['purpose'] as String? ?? '',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kGreen.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kGreen.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.store_mall_directory_outlined,
                      color: kGreen, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Pay ${total.toInt().inr} at the venue on arrival. No online payment needed.',
                      style: AppTextStyles.body
                          .copyWith(color: kTextPrimary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Confirm Booking (Pay at Venue)',
              onPressed: _confirmBooking,
              isLoading: _isCreating,
            ),
            const SizedBox(height: 12),
            SecondaryButton(
              label: 'Go Back',
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String terraceName;
  final String? cover;
  final DateTime start;
  final DateTime end;
  final int guestCount;
  final String purpose;

  const _SummaryCard({
    required this.terraceName,
    this.cover,
    required this.start,
    required this.end,
    required this.guestCount,
    required this.purpose,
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
          _Row(Icons.house_outlined, 'Terrace', terraceName),
          _Row(
            Icons.calendar_today_outlined,
            'Date',
            DateFormat('EEE, MMM d, yyyy').format(start),
          ),
          _Row(
            Icons.access_time_outlined,
            'Time',
            '${DateFormat('h:mm a').format(start)} – ${DateFormat('h:mm a').format(end)}',
          ),
          _Row(Icons.people_outline, 'Guests', '$guestCount'),
          _Row(
            Icons.category_outlined,
            'Purpose',
            purpose.replaceAll('_', ' ').toLowerCase(),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Row(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: kTextSecondary),
          const SizedBox(width: 10),
          Text('$label: ',
              style: AppTextStyles.caption
                  .copyWith(fontWeight: FontWeight.w500)),
          Expanded(
              child: Text(value,
                  style: AppTextStyles.bodyPrimary)),
        ],
      ),
    );
  }
}
