/// 🔐 Payment & Booking Service - SECURITY HARDENED
///
/// SECURITY FEATURES:
/// - Server-side nominal calculation verification
/// - Never sends estimated nominal to server
/// - Verifies payment amount before confirmation
/// - Handles payment errors gracefully
///
/// Usage:
/// ```dart
/// final service = PaymentBookingService();
/// final booking = await service.createBooking(
///   fieldId: 1,
///   date: DateTime.now(),
///   startTime: TimeOfDay(hour: 10, minute: 0),
///   durationMinutes: 60,
/// );
/// // Server returns verified nominal amount
/// print('Amount to pay: ${booking.nominal}');
/// ```
library;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PaymentBookingService {
  final _supabase = Supabase.instance.client;

  /// 🔐 Create booking with SERVER-CALCULATED nominal
  ///
  /// Client sends only:
  /// - fieldId
  /// - date
  /// - startTime
  /// - durationMinutes
  ///
  /// Server calculates and returns:
  /// - Verified nominal amount
  /// - Field rate information
  ///
  /// NEVER: Send nominal from client
  Future<BookingResponse> createBooking({
    required int fieldId,
    required DateTime date,
    required TimeOfDay startTime,
    required int durationMinutes,
  }) async {
    try {
      // 🔐 Send minimal data - server will calculate nominal
      final response = await _supabase.functions.invoke(
        'create-booking',
        body: {
          'field_id': fieldId,
          'date': date.toIso8601String(),
          'start_time': '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}',
          'duration_minutes': durationMinutes,
          // ✅ NO 'nominal' in request
          // ✅ NO estimated amount
          // Server will calculate based on field rate
        },
      );

      if (response.data == null) {
        throw Exception('Invalid response from server');
      }

      final data = response.data as Map<String, dynamic>;

      // Verify server response has calculated nominal
      if (!data.containsKey('booking') || !data['booking'].containsKey('nominal')) {
        throw Exception('Server did not return calculated nominal');
      }

      final booking = data['booking'] as Map<String, dynamic>;
      final verifiedNominal = booking['nominal'] as int;

      if (kDebugMode) {
        print('✅ Booking created with server-verified nominal: $verifiedNominal');
        print('   Field rate: ${booking['rate_per_hour']}/hour');
        print('   Duration: $durationMinutes minutes');
      }

      return BookingResponse.fromJson(booking);
    } on AuthException catch (e) {
      if (kDebugMode) print('❌ Auth error: ${e.message}');
      rethrow;
    } catch (e) {
      if (kDebugMode) print('❌ Booking creation failed: $e');
      rethrow;
    }
  }

  /// 🔐 Confirm payment with VERIFICATION
  ///
  /// CRITICAL SECURITY:
  /// - Amount must match booking amount exactly
  /// - Server will reject mismatched amounts
  /// - Payment can only be confirmed once
  ///
  /// Parameters:
  /// - bookingId: Server-created booking ID
  /// - verifiedAmount: Amount from booking (server-provided, not client input!)
  /// - paymentProof: Payment receipt/proof image URL
  /// - paymentMethod: 'transfer', 'cash', or 'card'
  Future<PaymentConfirmationResponse> confirmPayment({
    required int bookingId,
    required int verifiedAmount,
    required String paymentProof,
    required String paymentMethod,
  }) async {
    try {
      // 🔐 CRITICAL: Send server-provided amount only
      // This amount came from createBooking response
      // Server will verify it matches the booking

      final response = await _supabase.functions.invoke(
        'confirm-payment',
        body: {
          'booking_id': bookingId,
          'amount': verifiedAmount, // ✅ From server response, NOT user input
          'payment_method': paymentMethod,
          'payment_proof': paymentProof,
        },
      );

      if (response.data == null) {
        throw Exception('Invalid payment response');
      }

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        if (kDebugMode) {
          print('✅ Payment confirmed for booking #$bookingId');
          print('   Amount: $verifiedAmount');
          print('   Status: ${data['booking']['status']}');
        }

        return PaymentConfirmationResponse.fromJson(data);
      } else {
        // Payment rejected by server
        throw Exception(data['error'] ?? 'Payment confirmation failed');
      }
    } on AuthException catch (e) {
      if (kDebugMode) print('❌ Auth error: ${e.message}');
      rethrow;
    } catch (e) {
      if (kDebugMode) print('❌ Payment confirmation failed: $e');
      rethrow;
    }
  }

  /// Get booking details with verified amounts
  Future<BookingResponse> getBooking(int bookingId) async {
    try {
      final response = await _supabase.functions.invoke(
        'get-booking',
        body: {'booking_id': bookingId},
      );

      if (response.data == null) {
        throw Exception('Booking not found');
      }

      final data = response.data as Map<String, dynamic>;
      return BookingResponse.fromJson(data['booking']);
    } catch (e) {
      if (kDebugMode) print('❌ Failed to get booking: $e');
      rethrow;
    }
  }
}

/// 📋 Booking Response Model
class BookingResponse {
  final int id;
  final int fieldId;
  final String fieldName;
  final DateTime date;
  final String startTime;
  final int durationMinutes;
  final int nominal; // ✅ Server-calculated and verified
  final int ratePerHour;
  final String status;
  final DateTime createdAt;

  BookingResponse({
    required this.id,
    required this.fieldId,
    required this.fieldName,
    required this.date,
    required this.startTime,
    required this.durationMinutes,
    required this.nominal,
    required this.ratePerHour,
    required this.status,
    required this.createdAt,
  });

  factory BookingResponse.fromJson(Map<String, dynamic> json) {
    return BookingResponse(
      id: json['id'] as int,
      fieldId: json['field_id'] as int,
      fieldName: json['field_name'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      startTime: json['start_time'] as String,
      durationMinutes: json['duration_minutes'] as int,
      nominal: json['nominal'] as int, // ✅ Verified amount
      ratePerHour: json['rate_per_hour'] as int? ?? 0,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

/// 💳 Payment Confirmation Response
class PaymentConfirmationResponse {
  final bool success;
  final String message;
  final Map<String, dynamic> booking;

  PaymentConfirmationResponse({
    required this.success,
    required this.message,
    required this.booking,
  });

  factory PaymentConfirmationResponse.fromJson(Map<String, dynamic> json) {
    return PaymentConfirmationResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      booking: json['booking'] as Map<String, dynamic>? ?? {},
    );
  }
}
