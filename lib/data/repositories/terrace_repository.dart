import '../models/terrace_model.dart';
import '../models/review_model.dart';
import '../supabase_client.dart';

class TerraceRepository {
  static const _selectFull = '''
    *,
    terrace_rates(*),
    terrace_permissions(*),
    terrace_light_data(*)
  ''';

  Future<List<TerraceModel>> getListings({
    String city = 'Chennai',
    String? purpose,
    int page = 0,
    int pageSize = 12,
  }) async {
    var query = supabase
        .from('terraces')
        .select(_selectFull)
        .eq('is_active', true)
        .eq('verification', 'APPROVED')
        .eq('city', city)
        .range(page * pageSize, (page + 1) * pageSize - 1);

    final data = await query;
    return (data as List).map((e) => TerraceModel.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<TerraceModel> getTerrace(String id) async {
    final data = await supabase
        .from('terraces')
        .select(_selectFull)
        .eq('id', id)
        .single();
    return TerraceModel.fromMap(data);
  }

  Future<List<ReviewModel>> getReviews(String terraceId) async {
    final bookingIds = await supabase
        .from('bookings')
        .select('id')
        .eq('terrace_id', terraceId);

    if ((bookingIds as List).isEmpty) return [];

    final ids = bookingIds.map((b) => b['id'] as String).toList();
    final reviews = await supabase
        .from('reviews')
        .select('*, reviewer:reviewer_id(full_name, profile_photo_url)')
        .inFilter('booking_id', ids)
        .order('review_type', ascending: false)
        .order('created_at', ascending: false);

    return (reviews as List)
        .map((e) => ReviewModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getBookingsForDate(
      String terraceId, DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    final data = await supabase
        .from('bookings')
        .select('start_time, end_time, status')
        .eq('terrace_id', terraceId)
        .inFilter('status', ['CONFIRMED', 'ACTIVE'])
        .gte('start_time', start.toIso8601String())
        .lt('start_time', end.toIso8601String());
    return List<Map<String, dynamic>>.from(data as List);
  }

  Future<List<Map<String, dynamic>>> getActiveSlotHolds(String terraceId) async {
    final data = await supabase
        .from('slot_holds')
        .select('start_time, end_time, status')
        .eq('terrace_id', terraceId)
        .eq('status', 'ACTIVE')
        .gte('held_until', DateTime.now().toIso8601String());
    return List<Map<String, dynamic>>.from(data as List);
  }

  Future<String> createTerrace({
    required String hostId,
    required String area,
    required String addressLine,
    required int maxCapacity,
    required int floorLevel,
    required String terraceDirection,
    required List<String> photos,
    required int rate,
    required Map<String, dynamic> permissions,
  }) async {
    final terrace = await supabase
        .from('terraces')
        .insert({
          'host_id': hostId,
          'title': 'My Terrace - $area',
          'area': area,
          'city': 'Chennai',
          'address_line': addressLine,
          'access_category': 'INDIVIDUAL_HOUSE',
          'max_capacity': maxCapacity,
          'verification': 'PENDING_REVIEW',
          'is_active': false,
          'creator_ready': false,
          'floor_level': floorLevel,
          'terrace_direction': terraceDirection,
          'noise_environment': 'MODERATE',
          'photos': photos,
        })
        .select()
        .single();

    final terraceId = terrace['id'] as String;

    await Future.wait([
      supabase.from('terrace_permissions').insert({
        'terrace_id': terraceId,
        ...permissions,
      }),
      supabase.from('terrace_rates').insert({
        'terrace_id': terraceId,
        'duration_type': 'HOURLY',
        'rate': rate,
      }),
    ]);

    return terraceId;
  }
}
