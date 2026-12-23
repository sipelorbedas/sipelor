import 'dart:math';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/booking.dart';
import '../../utils/secure_logger.dart';
import '../notification_helper.dart';
import 'supabase_auth_service.dart';

class SupabaseBookingService {
  static SupabaseClient get _client => Supabase.instance.client;

  // Generate unique booking ID
  static Future<String> generateBookingId() async {
    const int maxAttempts = 5;

    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        final now = DateTime.now();
        final datePart =
            '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';

        final random = Random();
        const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
        final randomCode = List.generate(
          4,
          (index) => chars[random.nextInt(chars.length)],
        ).join();

        final bookingId = 'SJH-$datePart-$randomCode';

        final existing = await _client
            .from('bookings')
            .select('id')
            .eq('booking_id', bookingId)
            .maybeSingle();

        if (existing == null) {
          return bookingId;
        }
      } catch (e) {
        if (attempt == maxAttempts - 1) {
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          return 'SJH-${timestamp.toString()}';
        }
      }
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'SJH-${timestamp.toString()}';
  }

  // Create booking
  static Future<Booking> createBooking({
    required String fieldId,
    required String venueId,
    required DateTime bookingDate,
    required String startTime,
    required String endTime,
    required int durationHours,
    required int totalAmount,
    String? notes,
    int discountPercentage = 0,
    String? opdId,
    String bookingType = 'regular',
  }) async {
    try {
      final user = SupabaseAuthService.currentUser;
      if (user == null) {
        throw Exception('User must be logged in to create booking');
      }

      SecureLogger.info('[CreateBooking] Creating booking for field: $fieldId');

      final bookingId = await generateBookingId();
      if (bookingId.isEmpty) {
        throw Exception('Failed to generate booking ID');
      }

      final dateString = bookingDate.toIso8601String().split('T')[0];

      // Check slot conflict via RPC
      bool blockedByRpc = false;
      try {
        final rpcResult = await _client.rpc(
          'get_blocked_slots',
          params: {'p_field_id': fieldId, 'p_date': dateString},
        );
        if (rpcResult != null && rpcResult is List) {
          blockedByRpc = true;
          for (final row in rpcResult) {
            final data = row as Map<String, dynamic>;
            final status = data['status'] as String? ?? '';
            final hasProof = data['has_payment_proof'] as bool? ?? false;
            if (status == 'confirmed' || (status == 'pending' && hasProof)) {
              final rStart = normalizeTimeStr(data['start_time']);
              final rEnd = normalizeTimeStr(data['end_time']);
              if (timeOverlaps(startTime, endTime, rStart, rEnd)) {
                throw Exception(
                  'Jadwal ini sudah dipesan. Silakan pilih waktu lain.',
                );
              }
            }
          }
        }
      } catch (rpcErr) {
        if (rpcErr.toString().contains('Jadwal ini sudah dipesan')) rethrow;
      }

      // Direct query fallback
      if (!blockedByRpc) {
        final existingBookings = await _client
            .from('bookings')
            .select('id, start_time, end_time, status, booking_id')
            .eq('field_id', fieldId)
            .eq('booking_date', dateString)
            .inFilter('status', ['pending', 'confirmed']);

        for (final booking in existingBookings) {
          final bookingStatus = booking['status'] as String;
          final existingBookingId = booking['id'] as String;
          final hasProof = await checkPaymentProofExists(existingBookingId);

          if (bookingStatus == 'confirmed' ||
              (bookingStatus == 'pending' && hasProof)) {
            final existingStart = normalizeTimeStr(booking['start_time']);
            final existingEnd = normalizeTimeStr(booking['end_time']);
            if (timeOverlaps(startTime, endTime, existingStart, existingEnd)) {
              throw Exception(
                'Jadwal ini sudah dipesan. Silakan pilih waktu lain.',
              );
            }
          }
        }
      }

      final isOpdFree = bookingType != 'regular' && discountPercentage >= 100;
      final discountAmount = (totalAmount * discountPercentage / 100).round();

      Map<String, dynamic> response;
      if (bookingType == 'regular' && opdId == null && discountPercentage == 0) {
        try {
          final rpcId = await _client.rpc(
            'create_field_booking_atomic',
            params: {
              'p_booking_id': bookingId,
              'p_user_id': user.id,
              'p_field_id': fieldId,
              'p_venue_id': venueId,
              'p_booking_date': dateString,
              'p_start_time': startTime,
              'p_end_time': endTime,
              'p_duration_hours': durationHours,
              'p_total_amount': totalAmount,
              'p_notes': notes ?? '',
            },
          );
          response = await _client
              .from('bookings')
              .select()
              .eq('id', rpcId.toString())
              .single();
        } catch (rpcErr) {
          if (rpcErr.toString().contains('SLOT_TAKEN')) {
            throw Exception(
              'Jadwal ini sudah dipesan. Silakan pilih waktu lain.',
            );
          }
          // Fallback jika fungsi RPC belum dijalankan di Supabase SQL Editor
          response = await _client
              .from('bookings')
              .insert({
                'booking_id': bookingId,
                'user_id': user.id,
                'field_id': fieldId,
                'venue_id': venueId,
                'booking_date': dateString,
                'start_time': startTime,
                'end_time': endTime,
                'duration_hours': durationHours,
                'total_amount': totalAmount,
                'status': 'pending',
                'payment_status': 'pending',
                'notes': notes,
              })
              .select()
              .single();
        }
      } else {
        response = await _client
            .from('bookings')
            .insert({
              'booking_id': bookingId,
              'user_id': user.id,
              'field_id': fieldId,
              'venue_id': venueId,
              'booking_date': dateString,
              'start_time': startTime,
              'end_time': endTime,
              'duration_hours': durationHours,
              'total_amount': totalAmount,
              'status': isOpdFree ? 'confirmed' : 'pending',
              'payment_status': isOpdFree ? 'verified' : 'pending',
              'notes': notes,
              if (bookingType != 'regular') 'booking_type': bookingType,
              'opd_id': ?opdId,
              if (discountPercentage > 0)
                'discount_percentage': discountPercentage,
              if (discountPercentage > 0) 'discount_amount': discountAmount,
            })
            .select()
            .single();
      }

      final booking = Booking.fromJson(response);
      SecureLogger.success(
        '[CreateBooking] Booking created successfully: ${booking.bookingId}',
      );
      return booking;
    } catch (e) {
      SecureLogger.error('[CreateBooking] Error', e);
      if (e.toString().contains('Jadwal ini sudah dipesan')) {
        rethrow;
      }
      throw Exception(
        'Gagal membuat booking: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  static String normalizeTimeStr(dynamic value) {
    if (value == null) return '00:00';
    final s = value.toString();
    final parts = s.split(':');
    if (parts.length >= 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return s;
  }

  static bool timeOverlaps(
    String start1,
    String end1,
    String start2,
    String end2,
  ) {
    int parseTime(String time) {
      final parts = time.split(':');
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }

    final s1 = parseTime(start1);
    final e1 = parseTime(end1);
    final s2 = parseTime(start2);
    final e2 = parseTime(end2);
    return (s1 < e2) && (s2 < e1);
  }

  static Future<bool> checkPaymentProofExists(String bookingUuid) async {
    try {
      final response = await _client
          .from('payment_proofs')
          .select('id')
          .eq('booking_id', bookingUuid)
          .maybeSingle();

      return response != null;
    } catch (_) {
      return false;
    }
  }

  static Future<List<Booking>> fetchUserBookings({String? userId}) async {
    try {
      final user = SupabaseAuthService.currentUser;
      if (user == null && userId == null) {
        throw Exception('User must be logged in');
      }

      final targetUserId = userId ?? user!.id;
      final bookingsResponse = await _client
          .from('bookings')
          .select()
          .eq('user_id', targetUserId)
          .order('created_at', ascending: false);

      final bookingsList = bookingsResponse as List;
      final List<Booking> bookings = [];

      for (var bookingJson in bookingsList) {
        final bookingId = bookingJson['id'] as String;
        final fieldId = bookingJson['field_id'] as String;

        final hasPaymentProof = await checkPaymentProofExists(bookingId);
        bookingJson['has_payment_proof'] = hasPaymentProof;

        try {
          final fieldResponse = await _client
              .from('fields')
              .select('venue_name, area, venue_type')
              .eq('id', fieldId)
              .single();

          bookingJson['fields'] = fieldResponse;
        } catch (_) {}

        bookings.add(Booking.fromJson(bookingJson as Map<String, dynamic>));
      }

      return bookings;
    } catch (e) {
      throw Exception('Failed to fetch user bookings: $e');
    }
  }

  static Future<Booking> getBookingById(String bookingId) async {
    try {
      final bookingResponse = await _client
          .from('bookings')
          .select()
          .eq('id', bookingId)
          .single();

      final fieldId = bookingResponse['field_id'] as String;

      try {
        final fieldResponse = await _client
            .from('fields')
            .select('venue_name, area, venue_type')
            .eq('id', fieldId)
            .single();

        bookingResponse['fields'] = fieldResponse;
      } catch (_) {}

      return Booking.fromJson(bookingResponse);
    } catch (e) {
      throw Exception('Failed to fetch booking: $e');
    }
  }

  static Future<List<Booking>> fetchFieldBookingsByDate({
    required String fieldId,
    required DateTime date,
  }) async {
    try {
      final dateString = date.toIso8601String().split('T')[0];

      try {
        final rpcResult = await _client.rpc(
          'get_blocked_slots',
          params: {'p_field_id': fieldId, 'p_date': dateString},
        );

        if (rpcResult != null && rpcResult is List) {
          final blockingBookings = <Booking>[];
          for (final row in rpcResult) {
            final data = row as Map<String, dynamic>;
            final status = data['status'] as String? ?? '';
            final hasProof = data['has_payment_proof'] as bool? ?? false;
            final isOfficial =
                (data['booking_type'] as String? ?? 'regular') != 'regular';

            if (status == 'confirmed' ||
                isOfficial ||
                (status == 'pending' && hasProof)) {
              blockingBookings.add(
                Booking.fromJson({
                  'id': data['id'],
                  'booking_id': data['booking_id'],
                  'user_id': '',
                  'field_id': fieldId,
                  'venue_id': fieldId,
                  'booking_date': dateString,
                  'start_time': data['start_time'],
                  'end_time': data['end_time'],
                  'duration_hours': 1,
                  'total_amount': 0,
                  'status': status,
                  'payment_status': 'verified',
                  'booking_type': data['booking_type'] ?? 'regular',
                  'opd_name': data['opd_name'],
                  'booked_for_label': data['booked_for_label'],
                  'created_at': DateTime.now().toIso8601String(),
                  'updated_at': DateTime.now().toIso8601String(),
                }),
              );
            }
          }
          return blockingBookings;
        }
      } catch (_) {}

      final bookingsResponse = await _client
          .from('bookings')
          .select()
          .eq('field_id', fieldId)
          .eq('booking_date', dateString)
          .inFilter('status', ['pending', 'confirmed']);

      final bookingsList = bookingsResponse as List;
      final List<Booking> bookings = [];

      for (var bookingJson in bookingsList) {
        final bookingId = bookingJson['id'] as String;
        final bookingStatus = bookingJson['status'] as String;
        final hasPaymentProof = await checkPaymentProofExists(bookingId);
        final isOfficial =
            (bookingJson['booking_type'] as String? ?? 'regular') != 'regular';

        if (bookingStatus == 'confirmed' ||
            isOfficial ||
            (bookingStatus == 'pending' && hasPaymentProof)) {
          bookingJson['has_payment_proof'] = hasPaymentProof;
          bookings.add(Booking.fromJson(bookingJson as Map<String, dynamic>));
        }
      }

      return bookings;
    } catch (e) {
      throw Exception('Failed to fetch field bookings: $e');
    }
  }

  static Future<List<Booking>> fetchAllBookings() async {
    try {
      final currentUserIsAdmin = await SupabaseAuthService.isAdmin();
      if (!currentUserIsAdmin) {
        throw Exception('Only admins can fetch all bookings');
      }

      List allPaymentProofs = [];
      try {
        allPaymentProofs = await _client
            .from('payment_proofs')
            .select('id, booking_id, file_path, status, created_at')
            .order('created_at', ascending: false);
      } catch (_) {}

      final bookingUuidsWithProofs = allPaymentProofs
          .map((proof) => proof['booking_id'] as String)
          .toSet();

      List bookingsResponse;
      try {
        bookingsResponse = await _client
            .from('bookings')
            .select('*, fields!field_id(venue_name, area, venue_type)')
            .order('created_at', ascending: false);
      } catch (_) {
        bookingsResponse = await _client
            .from('bookings')
            .select('*, fields(venue_name, area, venue_type)')
            .order('created_at', ascending: false);
      }

      final List<Booking> bookings = [];
      for (var bookingJson in bookingsResponse) {
        try {
          final mutableJson = Map<String, dynamic>.from(bookingJson as Map);
          final bookingUuid = mutableJson['id'] as String;
          mutableJson['has_payment_proof'] =
              bookingUuidsWithProofs.contains(bookingUuid);

          if (mutableJson['fields'] == null) {
            mutableJson['fields'] = {
              'venue_name': 'Venue',
              'area': 'Lapangan',
              'venue_type': 'Lapangan',
            };
          }

          bookings.add(Booking.fromJson(mutableJson));
        } catch (_) {}
      }

      return bookings;
    } catch (e) {
      throw Exception('Failed to fetch all bookings: $e');
    }
  }

  static Future<List<Booking>> fetchBookingsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
    String? fieldId,
    String? venueId,
  }) async {
    try {
      final currentUserIsAdmin = await SupabaseAuthService.isAdmin();
      if (!currentUserIsAdmin) {
        throw Exception('Only admins can fetch bookings by date range');
      }

      final startDateString = DateFormat('yyyy-MM-dd').format(startDate);
      final endDateString = DateFormat('yyyy-MM-dd').format(endDate);

      var query = _client
          .from('bookings')
          .select()
          .gte('booking_date', startDateString)
          .lt('booking_date', endDateString);

      if (fieldId != null) {
        query = query.eq('field_id', fieldId);
      }
      if (venueId != null) {
        query = query.eq('venue_id', venueId);
      }

      final bookingsResponse = await query.order('booking_date', ascending: false);

      final List<Booking> bookings = [];
      for (var bookingJson in bookingsResponse) {
        final fieldId = bookingJson['field_id'] as String;
        try {
          final fieldResponse = await _client
              .from('fields')
              .select('venue_name, area, venue_type')
              .eq('id', fieldId)
              .single();
          bookingJson['fields'] = fieldResponse;
        } catch (_) {
          bookingJson['fields'] = {
            'venue_name': 'Venue',
            'area': 'Lapangan',
            'venue_type': 'Lapangan',
          };
        }

        try {
          bookings.add(Booking.fromJson(bookingJson));
        } catch (_) {}
      }

      return bookings;
    } catch (e) {
      throw Exception('Failed to fetch bookings by date range: $e');
    }
  }

  static Future<void> updateBookingStatus({
    required String bookingId,
    required dynamic status,
    String? rejectionReason,
  }) async {
    try {
      final currentUserIsAdmin = await SupabaseAuthService.isAdmin();
      if (!currentUserIsAdmin) {
        throw Exception('Only admins can update booking status');
      }

      final bookingData = await _client
          .from('bookings')
          .select('user_id, field_id, status')
          .eq('id', bookingId)
          .single();

      final userId = bookingData['user_id'] as String;
      final fieldId = bookingData['field_id'] as String;
      final oldStatus = BookingStatus.fromString(bookingData['status'] as String);
      final newStatus = status is BookingStatus
          ? status
          : BookingStatus.fromString(status.toString());

      final updateData = <String, dynamic>{
        'status': newStatus.value,
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (rejectionReason != null) {
        updateData['rejection_reason'] = rejectionReason;
      }

      await _client
          .from('bookings')
          .update(updateData)
          .eq('id', bookingId);

      String venueName = 'Venue';
      try {
        final fieldResponse = await _client
            .from('fields')
            .select('venue_name')
            .eq('id', fieldId)
            .single();
        venueName = fieldResponse['venue_name'] as String? ?? 'Venue';
      } catch (_) {}

      await sendBookingStatusNotification(
        userId: userId,
        bookingId: bookingId,
        venueName: venueName,
        oldStatus: oldStatus,
        newStatus: newStatus,
      );
    } catch (e) {
      throw Exception('Failed to update booking status: $e');
    }
  }

  static Future<void> updatePaymentStatus({
    required String bookingId,
    required String paymentStatus,
  }) async {
    try {
      final user = SupabaseAuthService.currentUser;
      if (user == null) {
        throw Exception('User must be logged in');
      }

      await _client
          .from('bookings')
          .update({
            'payment_status': paymentStatus,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('booking_id', bookingId);
    } catch (e) {
      throw Exception('Failed to update payment status: $e');
    }
  }

  static Future<void> sendBookingStatusNotification({
    required String userId,
    required String bookingId,
    required String venueName,
    required BookingStatus oldStatus,
    required BookingStatus newStatus,
  }) async {
    try {
      if (oldStatus == newStatus) return;

      if (newStatus == BookingStatus.confirmed) {
        await NotificationHelper.notifyBookingConfirmed(
          userId: userId,
          bookingId: bookingId,
          venueName: venueName,
        );
      } else if (newStatus == BookingStatus.completed) {
        await NotificationHelper.notifyBookingCompleted(
          userId: userId,
          bookingId: bookingId,
          venueName: venueName,
        );
      } else if (newStatus == BookingStatus.cancelled) {
        await NotificationHelper.notifyBookingRejected(
          userId: userId,
          bookingId: bookingId,
          venueName: venueName,
          reason: null,
        );
      }
    } catch (_) {}
  }

  static Future<void> cancelBooking(String bookingId) async {
    try {
      final user = SupabaseAuthService.currentUser;
      if (user == null) {
        throw Exception('User must be logged in');
      }

      await _client
          .from('bookings')
          .update({
            'status': 'cancelled',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', bookingId)
          .eq('user_id', user.id)
          .eq('status', 'pending');
    } catch (e) {
      throw Exception('Failed to cancel booking: $e');
    }
  }

  static Future<void> deleteIncompleteBooking(String bookingId) async {
    final user = SupabaseAuthService.currentUser;
    if (user == null) {
      throw Exception('User must be logged in');
    }

    try {
      final paymentProof = await _client
          .from('payment_proofs')
          .select('id')
          .eq('booking_id', bookingId)
          .maybeSingle();

      if (paymentProof != null) {
        await cancelBooking(bookingId);
        return;
      }

      await _client
          .from('bookings')
          .delete()
          .eq('id', bookingId)
          .eq('user_id', user.id)
          .eq('status', 'pending');
    } catch (e) {
      try {
        await _client
            .from('bookings')
            .update({
              'status': 'cancelled',
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', bookingId)
            .eq('user_id', user.id);
      } catch (_) {}
    }
  }
}
