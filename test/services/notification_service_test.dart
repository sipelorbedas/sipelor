import 'package:flutter_test/flutter_test.dart';
import 'package:sipelorbedas2026/services/notification_service.dart';
import 'package:sipelorbedas2026/models/booking.dart';
import 'package:shared_preferences/shared_preferences.dart';

Booking _createTestBooking({
  required String id,
  required String bookingId,
  required BookingStatus status,
  required PaymentStatus paymentStatus,
  bool hasPaymentProof = false,
  String venueName = 'Test Venue',
  String fieldArea = 'Field 1',
}) {
  return Booking(
    id: id,
    bookingId: bookingId,
    userId: 'user-1',
    fieldId: 'field-1',
    venueId: 'venue-1',
    bookingDate: DateTime(2026, 2, 10),
    startTime: '09:00',
    endTime: '11:00',
    durationHours: 2,
    totalAmount: 150000,
    status: status,
    paymentStatus: paymentStatus,
    hasPaymentProof: hasPaymentProof,
    createdAt: DateTime(2026, 2, 1),
    updatedAt: DateTime(2026, 2, 1),
    venueName: venueName,
    fieldArea: fieldArea,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NotificationService', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
    });

    test('getUnreadCount returns 0 for empty booking list', () async {
      final unreadCount = await NotificationService.getUnreadCount([]);
      expect(unreadCount, equals(0));
    });

    test('getUnreadCount returns correct count for pending bookings without proof', () async {
      final bookings = [
        _createTestBooking(
          id: 'booking-1',
          bookingId: 'BOOK001',
          status: BookingStatus.pending,
          paymentStatus: PaymentStatus.pending,
          hasPaymentProof: false,
        ),
        _createTestBooking(
          id: 'booking-2',
          bookingId: 'BOOK002',
          status: BookingStatus.pending,
          paymentStatus: PaymentStatus.pending,
          hasPaymentProof: false,
        ),
      ];

      final unreadCount = await NotificationService.getUnreadCount(bookings);
      expect(unreadCount, equals(2));
    });

    test('getUnreadCount returns correct count for confirmed bookings', () async {
      final bookings = [
        _createTestBooking(
          id: 'booking-1',
          bookingId: 'BOOK001',
          status: BookingStatus.confirmed,
          paymentStatus: PaymentStatus.verified,
          hasPaymentProof: true,
        ),
      ];

      final unreadCount = await NotificationService.getUnreadCount(bookings);
      expect(unreadCount, equals(1));
    });

    test('getUnreadCount returns correct count for completed bookings', () async {
      final bookings = [
        _createTestBooking(
          id: 'booking-1',
          bookingId: 'BOOK001',
          status: BookingStatus.completed,
          paymentStatus: PaymentStatus.verified,
          hasPaymentProof: true,
        ),
      ];

      final unreadCount = await NotificationService.getUnreadCount(bookings);
      expect(unreadCount, equals(1));
    });

    test('getUnreadCount returns 0 for cancelled bookings', () async {
      final bookings = [
        _createTestBooking(
          id: 'booking-1',
          bookingId: 'BOOK001',
          status: BookingStatus.cancelled,
          paymentStatus: PaymentStatus.pending,
          hasPaymentProof: true,
        ),
      ];

      final unreadCount = await NotificationService.getUnreadCount(bookings);
      expect(unreadCount, equals(0));
    });

    test('markAllAsSeen should mark confirmed bookings as seen', () async {
      final bookings = [
        _createTestBooking(
          id: 'booking-1',
          bookingId: 'BOOK001',
          status: BookingStatus.confirmed,
          paymentStatus: PaymentStatus.verified,
          hasPaymentProof: true,
        ),
      ];

      // Initially unread
      int unreadCount = await NotificationService.getUnreadCount(bookings);
      expect(unreadCount, equals(1));

      // Mark as seen
      await NotificationService.markAllAsSeen(bookings);

      // Should now be 0
      unreadCount = await NotificationService.getUnreadCount(bookings);
      expect(unreadCount, equals(0));
    });

    test('markAsSeen should mark specific confirmed booking as seen', () async {
      final bookings = [
        _createTestBooking(
          id: 'booking-1',
          bookingId: 'BOOK001',
          status: BookingStatus.confirmed,
          paymentStatus: PaymentStatus.verified,
          hasPaymentProof: true,
        ),
        _createTestBooking(
          id: 'booking-2',
          bookingId: 'BOOK002',
          status: BookingStatus.confirmed,
          paymentStatus: PaymentStatus.verified,
          hasPaymentProof: true,
        ),
      ];

      // Initially 2 unread
      int unreadCount = await NotificationService.getUnreadCount(bookings);
      expect(unreadCount, equals(2));

      // Mark one as seen
      await NotificationService.markAsSeen(bookings[0]);

      // Should now be 1
      unreadCount = await NotificationService.getUnreadCount(bookings);
      expect(unreadCount, equals(1));
    });

    test('notification count updates when booking status changes', () async {
      final booking = _createTestBooking(
        id: 'booking-1',
        bookingId: 'BOOK001',
        status: BookingStatus.confirmed,
        paymentStatus: PaymentStatus.verified,
        hasPaymentProof: true,
      );

      // Initially unread
      int unreadCount = await NotificationService.getUnreadCount([booking]);
      expect(unreadCount, equals(1));

      // Mark as seen
      await NotificationService.markAsSeen(booking);
      unreadCount = await NotificationService.getUnreadCount([booking]);
      expect(unreadCount, equals(0));

      // Change status to completed (should be unread again)
      final updatedBooking = _createTestBooking(
        id: booking.id,
        bookingId: booking.bookingId,
        status: BookingStatus.completed,
        paymentStatus: PaymentStatus.verified,
        hasPaymentProof: true,
      );

      unreadCount = await NotificationService.getUnreadCount([updatedBooking]);
      expect(unreadCount, equals(1));
    });

    test('clearAll should reset all notification states', () async {
      final bookings = [
        _createTestBooking(
          id: 'booking-1',
          bookingId: 'BOOK001',
          status: BookingStatus.confirmed,
          paymentStatus: PaymentStatus.verified,
          hasPaymentProof: true,
        ),
      ];

      // Mark as seen
      await NotificationService.markAllAsSeen(bookings);
      expect(await NotificationService.getUnreadCount(bookings), equals(0));

      // Clear all seen state
      await NotificationService.clearAll();

      // Should be unread again
      final unreadCount = await NotificationService.getUnreadCount(bookings);
      expect(unreadCount, equals(1));
    });
  });
}
