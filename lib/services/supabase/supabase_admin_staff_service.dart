import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_auth_service.dart';

class SupabaseAdminStaffService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ============================================
  // TIME SLOTS MANAGEMENT
  // ============================================

  /// Fetch all time slots untuk field tertentu
  static Future<List<Map<String, dynamic>>> fetchTimeSlots({
    required String fieldId,
  }) async {
    try {
      if (kDebugMode) {
        print('🔍 [FetchTimeSlots] Loading time slots for field: $fieldId');
      }

      final response = await _client
          .from('time_slots')
          .select()
          .eq('field_id', fieldId)
          .order('start_time', ascending: true);

      if (kDebugMode) {
        print(
          '✅ [FetchTimeSlots] Found ${(response as List).length} time slots',
        );
      }
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      if (kDebugMode) print('❌ [FetchTimeSlots] Error: $e');
      throw Exception('Failed to fetch time slots: $e');
    }
  }

  /// Create new time slot (admin only)
  static Future<String> createTimeSlot({
    required String fieldId,
    required String startTime,
    required String endTime,
    required int pricePerHour,
    bool isAvailable = true,
    String? specialUsername,
    int? specialPrice,
    bool silentDuplicateError = false,
  }) async {
    try {
      final currentUserIsAdmin = await SupabaseAuthService.isAdmin();
      if (!currentUserIsAdmin) {
        throw Exception('Only admins can create time slots');
      }

      final data = {
        'field_id': fieldId,
        'start_time': startTime,
        'end_time': endTime,
        'price_per_hour': pricePerHour,
        'is_available': isAvailable,
        'special_username': specialUsername,
        'special_price': specialPrice,
        'created_at': DateTime.now().toIso8601String(),
      };

      final response = await _client
          .from('time_slots')
          .insert(data)
          .select()
          .single();

      if (kDebugMode) {
        print('✅ [CreateTimeSlot] Time slot created: ${response['id']}');
      }
      return response['id'] as String;
    } catch (e) {
      final errorStr = e.toString();
      final isDuplicateError =
          errorStr.contains('duplicate key') ||
          errorStr.contains('23505') ||
          errorStr.contains('unique constraint') ||
          errorStr.contains('time_slots_unique_field_time');

      if (!silentDuplicateError || !isDuplicateError) {
        if (kDebugMode) {
          print('❌ [CreateTimeSlot] Error: $e');
        }
      }

      throw Exception('Failed to create time slot: $e');
    }
  }

  /// Update time slot (admin only)
  static Future<void> updateTimeSlot({
    required String timeSlotId,
    String? startTime,
    String? endTime,
    int? pricePerHour,
    bool? isAvailable,
    String? specialUsername,
    int? specialPrice,
  }) async {
    try {
      final currentUserIsAdmin = await SupabaseAuthService.isAdmin();
      if (!currentUserIsAdmin) {
        throw Exception('Only admins can update time slots');
      }

      final data = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (startTime != null) data['start_time'] = startTime;
      if (endTime != null) data['end_time'] = endTime;
      if (pricePerHour != null) data['price_per_hour'] = pricePerHour;
      if (isAvailable != null) data['is_available'] = isAvailable;
      if (specialUsername != null) data['special_username'] = specialUsername;
      if (specialPrice != null) data['special_price'] = specialPrice;

      await _client.from('time_slots').update(data).eq('id', timeSlotId);

      if (kDebugMode) {
        print('✅ [UpdateTimeSlot] Time slot updated: $timeSlotId');
      }
    } catch (e) {
      if (kDebugMode) print('❌ [UpdateTimeSlot] Error: $e');
      throw Exception('Failed to update time slot: $e');
    }
  }

  /// Delete time slot (admin only)
  static Future<void> deleteTimeSlot(String timeSlotId) async {
    try {
      final currentUserIsAdmin = await SupabaseAuthService.isAdmin();
      if (!currentUserIsAdmin) {
        throw Exception('Only admins can delete time slots');
      }

      await _client.from('time_slots').delete().eq('id', timeSlotId);

      if (kDebugMode) {
        print('✅ [DeleteTimeSlot] Time slot deleted: $timeSlotId');
      }
    } catch (e) {
      if (kDebugMode) print('❌ [DeleteTimeSlot] Error: $e');
      throw Exception('Failed to delete time slot: $e');
    }
  }

  /// Clean up all ADMIN_BLOCK bookings (admin only)
  static Future<void> cleanupAdminBlocks() async {
    try {
      final currentUserIsAdmin = await SupabaseAuthService.isAdmin();
      if (!currentUserIsAdmin) {
        throw Exception('Only admins can cleanup admin blocks');
      }

      await _client.from('bookings').delete().eq('notes', 'ADMIN_BLOCK');

      if (kDebugMode) {
        print(
          '✅ [CleanupAdminBlocks] All ADMIN_BLOCK bookings deleted successfully',
        );
      }
    } catch (e) {
      if (kDebugMode) print('❌ [CleanupAdminBlocks] Error: $e');
      throw Exception('Failed to cleanup admin blocks: $e');
    }
  }

  /// Get time slots untuk user tertentu (termasuk harga khusus)
  static Future<List<Map<String, dynamic>>> getTimeSlotsForUser({
    required String fieldId,
    String? username,
  }) async {
    try {
      if (kDebugMode) {
        print(
          '🔍 [GetTimeSlotsForUser] Loading for field: $fieldId, user: $username',
        );
      }

      final timeSlots = await fetchTimeSlots(fieldId: fieldId);

      if (username != null) {
        for (var slot in timeSlots) {
          final specialUsername = slot['special_username'] as String?;
          final specialPrice = slot['special_price'] as int?;

          if (specialUsername != null &&
              specialUsername.toLowerCase() == username.toLowerCase() &&
              specialPrice != null) {
            slot['effective_price'] = specialPrice;
            slot['is_special_price'] = true;
            if (kDebugMode) {
              print(
                '💰 [GetTimeSlotsForUser] Special price for $username: $specialPrice',
              );
            }
          } else {
            slot['effective_price'] = slot['price_per_hour'];
            slot['is_special_price'] = false;
          }
        }
      } else {
        for (var slot in timeSlots) {
          slot['effective_price'] = slot['price_per_hour'];
          slot['is_special_price'] = false;
        }
      }

      if (kDebugMode) {
        print('✅ [GetTimeSlotsForUser] Loaded ${timeSlots.length} time slots');
      }
      return timeSlots;
    } catch (e) {
      if (kDebugMode) print('❌ [GetTimeSlotsForUser] Error: $e');
      throw Exception('Failed to get time slots for user: $e');
    }
  }

  // ============================================
  // REVIEWS MANAGEMENT
  // ============================================

  /// Create a new review for a booking
  static Future<void> createReview({
    required String bookingId,
    required int rating,
    String? comment,
  }) async {
    try {
      final user = SupabaseAuthService.currentUser;
      if (user == null) {
        throw Exception('User must be logged in to create a review');
      }

      if (kDebugMode) {
        print('📝 [CreateReview] Creating review for booking: $bookingId');
      }
      if (kDebugMode) {
        print(
          '📝 [CreateReview] Rating: $rating, Comment: ${comment != null ? "Yes" : "No"}',
        );
      }

      if (rating < 1 || rating > 5) {
        throw Exception('Rating must be between 1 and 5');
      }

      final bookingData = await _client
          .from('bookings')
          .select('id, user_id, status, field_id')
          .eq('id', bookingId)
          .single();

      if (bookingData['user_id'] != user.id) {
        throw Exception('You can only review your own bookings');
      }

      if (bookingData['status'] != 'completed') {
        throw Exception('You can only review completed bookings');
      }

      final existingReview = await _client
          .from('reviews')
          .select('id')
          .eq('booking_id', bookingId)
          .limit(1);

      if (existingReview.isNotEmpty) {
        throw Exception('You have already reviewed this booking');
      }

      final fieldId = bookingData['field_id'] as String;

      try {
        await _client.from('reviews').insert({
          'booking_id': bookingId,
          'user_id': user.id,
          'venue_id': fieldId,
          'rating': rating,
          'comment': comment,
        });
        if (kDebugMode) print('✅ [CreateReview] Review created successfully');
      } on PostgrestException catch (e) {
        if (kDebugMode) {
          print('❌ [CreateReview] PostgrestException: ${e.message}');
          print('❌ [CreateReview] Code: ${e.code}, Details: ${e.details}');
        }

        if (e.code == '42501') {
          throw Exception(
            'Database permission error: RLS policy not configured.\n'
            'Please contact administrator to enable review submissions.',
          );
        }

        throw Exception('Database error: ${e.message}');
      }
    } catch (e) {
      if (kDebugMode) print('❌ [CreateReview] Error: $e');
      throw Exception('Failed to create review: $e');
    }
  }

  /// Update venue rating based on all reviews
  static Future<void> _updateVenueRating(String venueId) async {
    try {
      if (kDebugMode) {
        print(
          '📊 [UpdateVenueRating] Skipping venue rating update (no venues table)',
        );
        print('   Venue ID: $venueId');
      }

      final reviews = await fetchReviewsByVenueId(venueId: venueId);

      if (reviews.isEmpty) {
        if (kDebugMode) {
          print('ℹ️  [UpdateVenueRating] No reviews found for this venue');
        }
      } else {
        final totalRating = reviews.fold<int>(
          0,
          (sum, review) => sum + (review['rating'] as int),
        );
        final averageRating = totalRating / reviews.length;
        if (kDebugMode) {
          print(
            'ℹ️  [UpdateVenueRating] Venue has rating: ${averageRating.toStringAsFixed(2)} from ${reviews.length} reviews',
          );
          print('   Note: Rating not persisted (no venues table)');
        }
      }
    } catch (e) {
      if (kDebugMode) print('❌ [UpdateVenueRating] Error: $e');
    }
  }

  /// Fetch review for a specific booking
  static Future<Map<String, dynamic>?> fetchReviewByBookingId({
    required String bookingId,
  }) async {
    try {
      if (kDebugMode) {
        print(
          '📝 [FetchReviewByBookingId] Fetching review for booking: $bookingId',
        );
      }

      final response = await _client
          .from('reviews')
          .select()
          .eq('booking_id', bookingId)
          .limit(1);

      if (response.isEmpty) {
        if (kDebugMode) {
          print(
            'ℹ️ [FetchReviewByBookingId] No review found for booking: $bookingId',
          );
        }
        return null;
      }

      final review = (response as List).first as Map<String, dynamic>;
      if (kDebugMode) {
        print(
          '✅ [FetchReviewByBookingId] Review found: Rating ${review['rating']}',
        );
      }
      return review;
    } catch (e) {
      if (kDebugMode) print('❌ [FetchReviewByBookingId] Error: $e');
      return null;
    }
  }

  /// Update an existing review
  static Future<void> updateReview({
    required String reviewId,
    required int rating,
    String? comment,
  }) async {
    try {
      final user = SupabaseAuthService.currentUser;
      if (user == null) {
        throw Exception('User must be logged in to update a review');
      }

      if (kDebugMode) print('📝 [UpdateReview] Updating review: $reviewId');

      if (rating < 1 || rating > 5) {
        throw Exception('Rating must be between 1 and 5');
      }

      String? venueId;
      try {
        final reviewData = await _client
            .from('reviews')
            .select('bookings(venue_id)')
            .eq('id', reviewId)
            .single();
        venueId =
            (reviewData['bookings'] as Map<String, dynamic>?)?['venue_id']
                as String?;
      } catch (e) {
        if (kDebugMode) print('⚠️ [UpdateReview] Could not fetch venue_id: $e');
      }

      await _client
          .from('reviews')
          .update({
            'rating': rating,
            'comment': comment,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', reviewId)
          .eq('user_id', user.id);

      if (kDebugMode) print('✅ [UpdateReview] Review updated successfully');

      if (venueId != null) {
        await _updateVenueRating(venueId);
      }
    } catch (e) {
      if (kDebugMode) print('❌ [UpdateReview] Error: $e');
      throw Exception('Failed to update review: $e');
    }
  }

  /// Delete a review
  static Future<void> deleteReview({required String reviewId}) async {
    try {
      final user = SupabaseAuthService.currentUser;
      if (user == null) {
        throw Exception('User must be logged in to delete a review');
      }

      if (kDebugMode) print('📝 [DeleteReview] Deleting review: $reviewId');

      String? venueId;
      try {
        final reviewData = await _client
            .from('reviews')
            .select('bookings(venue_id)')
            .eq('id', reviewId)
            .single();
        venueId =
            (reviewData['bookings'] as Map<String, dynamic>?)?['venue_id']
                as String?;
      } catch (e) {
        if (kDebugMode) print('⚠️ [DeleteReview] Could not fetch venue_id: $e');
      }

      await _client
          .from('reviews')
          .delete()
          .eq('id', reviewId)
          .eq('user_id', user.id);

      if (kDebugMode) print('✅ [DeleteReview] Review deleted successfully');

      if (venueId != null) {
        await _updateVenueRating(venueId);
      }
    } catch (e) {
      if (kDebugMode) print('❌ [DeleteReview] Error: $e');
      throw Exception('Failed to delete review: $e');
    }
  }

  /// Fetch all reviews with booking details for admin
  static Future<List<Map<String, dynamic>>>
  fetchAllReviewsWithBookings() async {
    try {
      if (kDebugMode) {
        print(
          '📝 [FetchAllReviewsWithBookings] Fetching all reviews with booking details',
        );
      }

      final response = await _client
          .from('reviews')
          .select('''
            *,
            bookings!inner(
              booking_id,
              booking_date,
              user_id,
              field_id,
              venue_id,
              profiles!inner(full_name)
            )
          ''')
          .order('created_at', ascending: false);

      final fieldsResponse = await _client
          .from('fields')
          .select('id, venue_name, area');
      final fieldsMap = <String, Map<String, dynamic>>{};
      for (final field in fieldsResponse as List) {
        fieldsMap[field['id'] as String] = field as Map<String, dynamic>;
      }

      final reviews = (response as List).map((review) {
        final booking = review['bookings'] as Map<String, dynamic>?;
        final profile = booking?['profiles'] as Map<String, dynamic>?;
        final fieldId = booking?['field_id'] as String?;
        final field = fieldId != null ? fieldsMap[fieldId] : null;

        return {
          'id': review['id'],
          'booking_id': booking?['booking_id'],
          'user_id': review['user_id'],
          'rating': review['rating'],
          'comment': review['comment'],
          'created_at': review['created_at'],
          'updated_at': review['updated_at'],
          'user_name': profile?['full_name'],
          'venue_name': field?['venue_name'],
          'field_area': field?['area'],
          'booking_date': booking?['booking_date'],
        };
      }).toList();

      if (kDebugMode) {
        print(
          '✅ [FetchAllReviewsWithBookings] Fetched ${reviews.length} reviews',
        );
      }
      return reviews;
    } catch (e) {
      if (kDebugMode) print('❌ [FetchAllReviewsWithBookings] Error: $e');
      return [];
    }
  }

  /// Fetch reviews by venue ID
  static Future<List<Map<String, dynamic>>> fetchReviewsByVenueId({
    required String venueId,
  }) async {
    try {
      if (kDebugMode) print('🔍 [FetchReviewsByVenueId] ===== START =====');
      if (kDebugMode) {
        print(
          '📝 [FetchReviewsByVenueId] Fetching reviews for venue: $venueId',
        );
      }

      if (venueId.trim().isEmpty) {
        if (kDebugMode) {
          print('❌ [FetchReviewsByVenueId] Invalid venueId: empty string');
        }
        return [];
      }

      var response = await _client
          .from('reviews')
          .select('''
            id,
            user_id,
            booking_id,
            rating,
            comment,
            created_at,
            profiles!reviews_user_id_fkey(full_name, avatar_url),
            bookings!inner(venue_id)
          ''')
          .eq('bookings.venue_id', venueId.toString())
          .order('created_at', ascending: false);

      if (kDebugMode) {
        print(
          '📝 [FetchReviewsByVenueId] Strategy 1 (venue_id): Found ${response.length} reviews',
        );
      }

      if (response.isEmpty) {
        if (kDebugMode) {
          print(
            '⚠️ [FetchReviewsByVenueId] Strategy 1 failed, trying Strategy 2 (field_id)...',
          );
        }

        final fieldsResponse = await _client
            .from('fields')
            .select('id')
            .eq('venue_id', venueId.toString());

        final fieldIds = (fieldsResponse as List)
            .map((field) => field['id'] as String)
            .toList();

        if (fieldIds.isEmpty) {
          if (kDebugMode) {
            print('❌ [FetchReviewsByVenueId] No fields found for venue');
            print('🔍 [FetchReviewsByVenueId] ===== END (No Fields) =====');
          }
          return [];
        }

        response = await _client
            .from('reviews')
            .select('''
              id,
              user_id,
              booking_id,
              rating,
              comment,
              created_at,
              profiles!reviews_user_id_fkey(full_name, avatar_url),
              bookings!inner(field_id)
            ''')
            .inFilter('bookings.field_id', fieldIds)
            .order('created_at', ascending: false);

        if (kDebugMode) {
          print(
            '📝 [FetchReviewsByVenueId] Strategy 2 (field_id): Found ${response.length} reviews',
          );
        }
      }

      if (response.isEmpty) {
        if (kDebugMode) {
          print(
            '❌ [FetchReviewsByVenueId] No reviews found for venue $venueId',
          );
          print('🔍 [FetchReviewsByVenueId] ===== END (No Reviews) =====');
        }
        return [];
      }

      final reviews = (response as List).map((review) {
        final profile = review['profiles'] as Map<String, dynamic>?;

        return {
          'id': review['id'],
          'user_id': review['user_id'],
          'booking_id': review['booking_id'],
          'rating': review['rating'],
          'comment': review['comment'],
          'created_at': review['created_at'],
          'user_name': profile?['full_name'] ?? 'User',
          'user_avatar': profile?['avatar_url'],
        };
      }).toList();

      if (kDebugMode) {
        print(
          '✅ [FetchReviewsByVenueId] Fetched ${reviews.length} reviews for venue $venueId',
        );
        print('🔍 [FetchReviewsByVenueId] ===== END (Success) =====');
      }
      return reviews;
    } catch (e, stackTrace) {
      if (kDebugMode) print('❌ [FetchReviewsByVenueId] Error: $e');
      if (kDebugMode) print('❌ [FetchReviewsByVenueId] Stack: $stackTrace');
      if (kDebugMode) {
        print('🔍 [FetchReviewsByVenueId] ===== END (Error) =====');
      }
      return [];
    }
  }

  /// Fetch reviews by venue name (FALLBACK when venue_id is not available)
  static Future<List<Map<String, dynamic>>> fetchReviewsByVenueName({
    required String venueName,
  }) async {
    try {
      if (kDebugMode) print('🔍 [FetchReviewsByVenueName] ===== START =====');

      final fieldsResponse = await _client
          .from('fields')
          .select('id')
          .ilike('venue_name', '%$venueName%');

      final fieldIds = (fieldsResponse as List)
          .map((field) => field['id'] as String)
          .toList();

      if (fieldIds.isEmpty) {
        if (kDebugMode) {
          print(
            '❌ [FetchReviewsByVenueName] No fields found for venue "$venueName"',
          );
          print('🔍 [FetchReviewsByVenueName] ===== END (No Fields) =====');
        }
        return [];
      }

      final response = await _client
          .from('reviews')
          .select('''
            id,
            user_id,
            booking_id,
            rating,
            comment,
            created_at,
            profiles!reviews_user_id_fkey(full_name, avatar_url),
            bookings!inner(field_id)
          ''')
          .inFilter('bookings.field_id', fieldIds)
          .order('created_at', ascending: false);

      final reviews = (response as List).map((review) {
        final profile = review['profiles'] as Map<String, dynamic>?;

        return {
          'id': review['id'],
          'user_id': review['user_id'],
          'booking_id': review['booking_id'],
          'rating': review['rating'],
          'comment': review['comment'],
          'created_at': review['created_at'],
          'user_name': profile?['full_name'] ?? 'User',
          'user_avatar': profile?['avatar_url'],
        };
      }).toList();

      if (kDebugMode) {
        print(
          '✅ [FetchReviewsByVenueName] Fetched ${reviews.length} reviews for venue "$venueName"',
        );
        print('🔍 [FetchReviewsByVenueName] ===== END (Success) =====');
      }
      return reviews;
    } catch (e, stackTrace) {
      if (kDebugMode) print('❌ [FetchReviewsByVenueName] Error: $e');
      if (kDebugMode) print('❌ [FetchReviewsByVenueName] Stack: $stackTrace');
      if (kDebugMode) {
        print('🔍 [FetchReviewsByVenueName] ===== END (Error) =====');
      }
      return [];
    }
  }

  /// Stream reviews for a venue with real-time updates.
  static Stream<List<Map<String, dynamic>>> streamReviewsByVenueId({
    required String venueId,
    bool debugMode = false,
  }) async* {
    if (kDebugMode) {
      print('🔍 [StreamReviewsByVenueId] Starting stream for venue: $venueId');
    }

    if (venueId.trim().isEmpty) {
      if (kDebugMode) {
        print('❌ [StreamReviewsByVenueId] Invalid venueId: empty string');
      }
      yield [];
      return;
    }

    try {
      await for (final _
          in _client
              .from('reviews')
              .stream(primaryKey: ['id'])
              .order('created_at', ascending: false)) {
        try {
          final allReviews = await _client
              .from('reviews')
              .select('id, booking_id, user_id, rating, comment, created_at')
              .order('created_at', ascending: false);

          if (allReviews.isEmpty) {
            yield [];
            continue;
          }

          final bookingIds = allReviews
              .map((r) => r['booking_id'] as String?)
              .where((id) => id != null && id.isNotEmpty)
              .cast<String>()
              .toSet()
              .toList();

          if (bookingIds.isEmpty) {
            yield [];
            continue;
          }

          final bookings = await _client
              .from('bookings')
              .select('id, venue_id, field_id')
              .inFilter('id', bookingIds);

          final bookingMap = <String, Map<String, dynamic>>{
            for (final b in bookings) b['id'] as String: b,
          };

          final venueReviews = allReviews.where((r) {
            final b = bookingMap[r['booking_id'] as String? ?? ''];
            if (b == null) return false;
            return b['venue_id'] == venueId || b['field_id'] == venueId;
          }).toList();

          if (venueReviews.isEmpty) {
            yield [];
            continue;
          }

          final userIds = venueReviews
              .map((r) => r['user_id'] as String? ?? '')
              .where((id) => id.isNotEmpty)
              .toSet()
              .toList();

          final profiles = await _client
              .from('profiles')
              .select('id, full_name, avatar_url')
              .inFilter('id', userIds);

          final profileMap = <String, Map<String, dynamic>>{
            for (final p in profiles) p['id'] as String: p,
          };

          final reviewsWithProfiles = venueReviews.map((review) {
            final profile = profileMap[review['user_id'] as String? ?? ''];
            return <String, dynamic>{
              'id': review['id'],
              'user_id': review['user_id'],
              'booking_id': review['booking_id'],
              'rating': review['rating'],
              'comment': review['comment'],
              'created_at': review['created_at'],
              'user_name': profile?['full_name'] as String? ?? 'User',
              'user_avatar': profile?['avatar_url'],
            };
          }).toList();

          if (kDebugMode) {
            print(
              '✅ [StreamReviewsByVenueId] Yielding ${reviewsWithProfiles.length} reviews',
            );
          }

          yield reviewsWithProfiles;
        } catch (e) {
          if (kDebugMode) {
            print(
              '❌ [StreamReviewsByVenueId] Error processing stream update: $e',
            );
          }
          yield [];
        }
      }
    } catch (e) {
      if (kDebugMode) print('❌ [StreamReviewsByVenueId] Stream error: $e');
      yield [];
    }
  }
}
