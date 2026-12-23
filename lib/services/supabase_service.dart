import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_role.dart';
import '../models/field.dart';
import '../models/venue.dart' as venue_model;
import '../models/booking.dart';
import 'supabase/supabase_auth_service.dart';
import 'supabase/supabase_venue_field_service.dart';
import 'supabase/supabase_booking_service.dart';
import 'supabase/supabase_payment_service.dart';
import 'supabase/supabase_admin_staff_service.dart';

export 'supabase/supabase_auth_service.dart';
export 'supabase/supabase_venue_field_service.dart';
export 'supabase/supabase_booking_service.dart';
export 'supabase/supabase_payment_service.dart';
export 'supabase/supabase_admin_staff_service.dart';

/// Facade for all modular Supabase services to maintain full backward compatibility.
class SupabaseService {
  // ============================================
  // AUTH & PROFILES DELEGATIONS
  // ============================================

  static User? get currentUser => SupabaseAuthService.currentUser;
  static bool get isLoggedIn => SupabaseAuthService.isLoggedIn;

  static void clearProfileCache([String? userId]) =>
      SupabaseAuthService.clearProfileCache(userId);

  static Future<UserRole> getCurrentUserRole() =>
      SupabaseAuthService.getCurrentUserRole();

  static Future<bool> isAdmin() => SupabaseAuthService.isAdmin();

  static Future<bool> isUserAdmin(String userId) =>
      SupabaseAuthService.isUserAdmin(userId);

  static Future<void> updateUserRole({
    required String userId,
    required UserRole newRole,
  }) => SupabaseAuthService.updateUserRole(userId: userId, role: newRole);

  static Future<void> sendPhoneOtpForVerification({
    required String phone,
  }) => SupabaseAuthService.sendPhoneOtpForVerification(phone: phone);

  static Future<void> signInWithPhoneOtp(String phone) =>
      SupabaseAuthService.signInWithPhoneOtp(phone);

  static Future<AuthResponse> verifyPhoneChangeOtp({
    required String phone,
    required String token,
  }) => SupabaseAuthService.verifyPhoneChangeOtp(phone: phone, token: token);

  static Future<AuthResponse> verifyPhoneSignInOtp({
    required String phone,
    required String token,
  }) => SupabaseAuthService.verifyPhoneSignInOtp(phone: phone, token: token);

  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
    String? phone,
    String? username,
  }) => SupabaseAuthService.signUp(
    email: email,
    password: password,
    fullName: fullName,
    phone: phone,
    username: username,
  );

  static Future<AuthResponse> signIn({
    String? identifier,
    String? email,
    required String password,
  }) => SupabaseAuthService.signIn(
    identifier: identifier,
    email: email,
    password: password,
  );

  static Future<void> signOut() => SupabaseAuthService.signOut();

  static Future<Map<String, dynamic>?> getUserProfile(String userId) =>
      SupabaseAuthService.getUserProfile(userId);

  static Future<void> updateUserProfile({
    required String userId,
    String? fullName,
    String? phone,
    String? avatarUrl,
  }) => SupabaseAuthService.updateUserProfile(
    userId: userId,
    fullName: fullName,
    phone: phone,
    avatarUrl: avatarUrl,
  );

  static Future<int> getTotalUsersCount() =>
      SupabaseAuthService.getTotalUsersCount();

  static Future<List<String>> getAllUsernames() =>
      SupabaseAuthService.getAllUsernames();

  static Future<Map<String, dynamic>?> getOpdInfo() =>
      SupabaseAuthService.getOpdInfo();

  static Future<void> resetPassword(String email) =>
      SupabaseAuthService.resetPassword(email);

  static Future<void> resendVerificationEmail(String email) =>
      SupabaseAuthService.resendVerificationEmail(email);

  static Stream<AuthState> authStateChanges() =>
      SupabaseAuthService.authStateChanges();

  static Future<String> uploadProfileImage({
    required String userId,
    required dynamic imageFile,
    required String fileExtension,
  }) => SupabaseAuthService.uploadProfileImage(
    userId: userId,
    imageFile: imageFile,
    fileExtension: fileExtension,
  );

  static Future<void> deleteProfileImage(String imageUrl) =>
      SupabaseAuthService.deleteProfileImage(imageUrl);

  // ============================================
  // VENUES & FIELDS DELEGATIONS
  // ============================================

  static Future<List<venue_model.Venue>> fetchVenues({
    String? searchQuery,
    String? location,
  }) => SupabaseVenueFieldService.fetchVenues(
    searchQuery: searchQuery,
    location: location,
  );

  static Future<venue_model.Venue?> fetchVenueById(String venueId) =>
      SupabaseVenueFieldService.fetchVenueById(venueId);

  static Future<List<Field>> fetchFields({
    String? venueId,
    String? venueType,
    String? searchQuery,
  }) => SupabaseVenueFieldService.fetchFields(
    venueId: venueId,
    venueType: venueType,
    searchQuery: searchQuery,
  );

  static Future<Field?> fetchFieldById(String fieldId) =>
      SupabaseVenueFieldService.fetchFieldById(fieldId);

  static Future<Field> createField({
    String? venueId,
    required String venueName,
    required String venueType,
    required String area,
    String? satuan,
    String? description,
    required int pricePerHour,
    FieldStatus status = FieldStatus.available,
    List<String>? imageUrls,
    double? latitude,
    double? longitude,
    String? ukuranLapangan,
    String? kapasitas,
    bool? tempatParkir,
    bool? mushola,
    bool? cctv,
    bool? ruangTunggu,
    bool? ruangGanti,
  }) => SupabaseVenueFieldService.createField(
    venueId: venueId,
    venueName: venueName,
    venueType: venueType,
    area: area,
    satuan: satuan,
    description: description,
    pricePerHour: pricePerHour,
    status: status,
    imageUrls: imageUrls,
    latitude: latitude,
    longitude: longitude,
    ukuranLapangan: ukuranLapangan,
    kapasitas: kapasitas,
    tempatParkir: tempatParkir,
    mushola: mushola,
    cctv: cctv,
    ruangTunggu: ruangTunggu,
    ruangGanti: ruangGanti,
  );

  static Future<Field> updateField({
    required String fieldId,
    String? venueId,
    String? venueName,
    String? venueType,
    String? area,
    String? satuan,
    String? description,
    int? pricePerHour,
    FieldStatus? status,
    List<String>? imageUrls,
    double? latitude,
    double? longitude,
    String? ukuranLapangan,
    String? kapasitas,
    bool? tempatParkir,
    bool? mushola,
    bool? cctv,
    bool? ruangTunggu,
    bool? ruangGanti,
  }) => SupabaseVenueFieldService.updateField(
    fieldId: fieldId,
    venueId: venueId,
    venueName: venueName,
    venueType: venueType,
    area: area,
    satuan: satuan,
    description: description,
    pricePerHour: pricePerHour,
    status: status,
    imageUrls: imageUrls,
    latitude: latitude,
    longitude: longitude,
    ukuranLapangan: ukuranLapangan,
    kapasitas: kapasitas,
    tempatParkir: tempatParkir,
    mushola: mushola,
    cctv: cctv,
    ruangTunggu: ruangTunggu,
    ruangGanti: ruangGanti,
  );

  static Future<void> deleteField(String fieldId) =>
      SupabaseVenueFieldService.deleteField(fieldId);

  static Future<void> toggleFieldStatus(
    String fieldId,
    dynamic status,
  ) {
    final fieldStatus = status is FieldStatus
        ? status
        : (status == true || status == 'available'
            ? FieldStatus.available
            : FieldStatus.maintenance);
    return SupabaseVenueFieldService.toggleFieldStatus(fieldId, fieldStatus);
  }

  static Future<String> uploadFieldImage({
    required String fieldId,
    required dynamic imageFile,
    required String fileExtension,
    Uint8List? fileBytes,
    String? fileName,
  }) => SupabaseVenueFieldService.uploadFieldImage(
    fieldId: fieldId,
    imageFile: imageFile,
    fileExtension: fileExtension,
    fileBytes: fileBytes,
    fileName: fileName,
  );

  static Future<void> deleteFieldImage(String imageUrl) =>
      SupabaseVenueFieldService.deleteFieldImage(imageUrl);

  // ============================================
  // BOOKINGS DELEGATIONS
  // ============================================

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
  }) => SupabaseBookingService.createBooking(
    fieldId: fieldId,
    venueId: venueId,
    bookingDate: bookingDate,
    startTime: startTime,
    endTime: endTime,
    durationHours: durationHours,
    totalAmount: totalAmount,
    notes: notes,
    discountPercentage: discountPercentage,
    opdId: opdId,
    bookingType: bookingType,
  );

  static Future<List<Booking>> fetchUserBookings({String? userId}) =>
      SupabaseBookingService.fetchUserBookings(userId: userId);

  static Future<Booking> getBookingById(String bookingId) =>
      SupabaseBookingService.getBookingById(bookingId);

  static Future<List<Booking>> fetchFieldBookingsByDate({
    required String fieldId,
    required DateTime date,
  }) => SupabaseBookingService.fetchFieldBookingsByDate(
    fieldId: fieldId,
    date: date,
  );

  static Future<List<Booking>> fetchAllBookings() =>
      SupabaseBookingService.fetchAllBookings();

  static Future<List<Booking>> fetchBookingsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
    String? venueId,
  }) => SupabaseBookingService.fetchBookingsByDateRange(
    startDate: startDate,
    endDate: endDate,
    venueId: venueId,
  );

  static Future<void> updateBookingStatus({
    required String bookingId,
    required String status,
    String? rejectionReason,
  }) => SupabaseBookingService.updateBookingStatus(
    bookingId: bookingId,
    status: status,
    rejectionReason: rejectionReason,
  );

  static Future<void> updatePaymentStatus({
    required String bookingId,
    required String paymentStatus,
  }) => SupabaseBookingService.updatePaymentStatus(
    bookingId: bookingId,
    paymentStatus: paymentStatus,
  );

  static Future<void> cancelBooking(String bookingId) =>
      SupabaseBookingService.cancelBooking(bookingId);

  static Future<void> deleteIncompleteBooking(String bookingId) =>
      SupabaseBookingService.deleteIncompleteBooking(bookingId);

  // ============================================
  // PAYMENT DELEGATIONS
  // ============================================

  static Future<String> uploadPaymentProof({
    required String bookingId,
    required String filePath,
    required String fileName,
  }) => SupabasePaymentService.uploadPaymentProof(
    bookingId: bookingId,
    filePath: filePath,
    fileName: fileName,
  );

  static Future<List<Map<String, dynamic>>> fetchPaymentProofs({
    required String bookingId,
  }) => SupabasePaymentService.fetchPaymentProofs(bookingId: bookingId);

  static Future<String?> fetchPaymentProofByBookingUuid({
    required String bookingUuid,
  }) => SupabasePaymentService.fetchPaymentProofByBookingUuid(
    bookingUuid: bookingUuid,
  );

  static Future<void> verifyPaymentProof({
    required String proofId,
    required bool isApproved,
    String? rejectionReason,
  }) => SupabasePaymentService.verifyPaymentProof(
    proofId: proofId,
    isApproved: isApproved,
    rejectionReason: rejectionReason,
  );

  // ============================================
  // ADMIN & REVIEWS DELEGATIONS
  // ============================================

  static Future<List<Map<String, dynamic>>> fetchTimeSlots({
    required String fieldId,
  }) => SupabaseAdminStaffService.fetchTimeSlots(fieldId: fieldId);

  static Future<String> createTimeSlot({
    required String fieldId,
    required String startTime,
    required String endTime,
    required int pricePerHour,
    bool isAvailable = true,
    String? specialUsername,
    int? specialPrice,
    bool silentDuplicateError = false,
  }) => SupabaseAdminStaffService.createTimeSlot(
    fieldId: fieldId,
    startTime: startTime,
    endTime: endTime,
    pricePerHour: pricePerHour,
    isAvailable: isAvailable,
    specialUsername: specialUsername,
    specialPrice: specialPrice,
    silentDuplicateError: silentDuplicateError,
  );

  static Future<void> updateTimeSlot({
    required String timeSlotId,
    String? startTime,
    String? endTime,
    int? pricePerHour,
    bool? isAvailable,
    String? specialUsername,
    int? specialPrice,
  }) => SupabaseAdminStaffService.updateTimeSlot(
    timeSlotId: timeSlotId,
    startTime: startTime,
    endTime: endTime,
    pricePerHour: pricePerHour,
    isAvailable: isAvailable,
    specialUsername: specialUsername,
    specialPrice: specialPrice,
  );

  static Future<void> deleteTimeSlot(String timeSlotId) =>
      SupabaseAdminStaffService.deleteTimeSlot(timeSlotId);

  static Future<void> cleanupAdminBlocks() =>
      SupabaseAdminStaffService.cleanupAdminBlocks();

  static Future<List<Map<String, dynamic>>> getTimeSlotsForUser({
    required String fieldId,
    String? username,
  }) => SupabaseAdminStaffService.getTimeSlotsForUser(
    fieldId: fieldId,
    username: username,
  );

  static Future<void> createReview({
    required String bookingId,
    required int rating,
    String? comment,
  }) => SupabaseAdminStaffService.createReview(
    bookingId: bookingId,
    rating: rating,
    comment: comment,
  );

  static Future<Map<String, dynamic>?> fetchReviewByBookingId({
    required String bookingId,
  }) => SupabaseAdminStaffService.fetchReviewByBookingId(bookingId: bookingId);

  static Future<void> updateReview({
    required String reviewId,
    required int rating,
    String? comment,
  }) => SupabaseAdminStaffService.updateReview(
    reviewId: reviewId,
    rating: rating,
    comment: comment,
  );

  static Future<void> deleteReview({required String reviewId}) =>
      SupabaseAdminStaffService.deleteReview(reviewId: reviewId);

  static Future<List<Map<String, dynamic>>> fetchAllReviewsWithBookings() =>
      SupabaseAdminStaffService.fetchAllReviewsWithBookings();

  static Future<List<Map<String, dynamic>>> fetchReviewsByVenueId({
    required String venueId,
  }) => SupabaseAdminStaffService.fetchReviewsByVenueId(venueId: venueId);

  static Future<List<Map<String, dynamic>>> fetchReviewsByVenueName({
    required String venueName,
  }) => SupabaseAdminStaffService.fetchReviewsByVenueName(venueName: venueName);

  static Stream<List<Map<String, dynamic>>> streamReviewsByVenueId({
    required String venueId,
    bool debugMode = false,
  }) => SupabaseAdminStaffService.streamReviewsByVenueId(
    venueId: venueId,
    debugMode: debugMode,
  );
}
