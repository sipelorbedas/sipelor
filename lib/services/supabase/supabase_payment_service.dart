import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../notification_helper.dart';
import '../file_encryption_service.dart';
import 'supabase_auth_service.dart';

class SupabasePaymentService {
  static SupabaseClient get _client => Supabase.instance.client;

  /// Upload payment proof to storage and record in database
  static Future<String> uploadPaymentProof({
    required String bookingId,
    required String filePath,
    required String fileName,
  }) async {
    try {
      final user = SupabaseAuthService.currentUser;
      if (user == null) {
        throw Exception('User must be logged in to upload payment proof');
      }

      if (kDebugMode) {
        print(
          '📝 [UploadPaymentProof] Uploading payment proof for booking: $bookingId',
        );
      }
      if (kDebugMode) print('📝 [UploadPaymentProof] File: $fileName');

      // Generate unique file name with timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileExtension = fileName.split('.').last;
      final storagePath = '${user.id}/${bookingId}_$timestamp.$fileExtension';

      if (kDebugMode) {
        print('📝 [UploadPaymentProof] Storage path: $storagePath');
      }

      // Read file as bytes
      final file = await _readFileAsBytes(filePath);
      if (file == null) {
        throw Exception('Failed to read file');
      }

      if (kDebugMode) {
        print('📝 [UploadPaymentProof] File size: ${file.length} bytes');
      }

      // SECURITY: Encrypt file bytes before upload
      if (kDebugMode) {
        print('📝 [UploadPaymentProof] Encrypting file before upload...');
      }
      final encryptionService = FileEncryptionService();
      await encryptionService.initialize();
      final encryptedBytes = await encryptionService.encryptBytes(file);
      final bytesToUpload =
          encryptedBytes ?? file; // fallback to plain if encryption fails
      if (encryptedBytes == null && kDebugMode) {
        if (kDebugMode) {
          print(
            '⚠️ [UploadPaymentProof] Encryption failed, uploading unencrypted (fallback)',
          );
        }
      } else if (kDebugMode) {
        if (kDebugMode) {
          print('✅ [UploadPaymentProof] File encrypted successfully');
        }
      }

      // Upload to Supabase Storage
      if (kDebugMode) print('📝 [UploadPaymentProof] Uploading to storage...');
      final uploadPath = await _client.storage
          .from('payment-proofs')
          .uploadBinary(storagePath, bytesToUpload);

      if (kDebugMode) {
        print('✅ [UploadPaymentProof] File uploaded to storage: $uploadPath');
      }

      // Get public URL
      final publicUrl = _client.storage
          .from('payment-proofs')
          .getPublicUrl(storagePath);

      if (kDebugMode) print('📝 [UploadPaymentProof] Public URL: $publicUrl');

      // Get the booking UUID from booking_id (BOOK001 -> actual UUID)
      final bookingData = await _client
          .from('bookings')
          .select('id')
          .eq('booking_id', bookingId)
          .single();

      final bookingUuid = bookingData['id'] as String;
      if (kDebugMode) {
        print('📝 [UploadPaymentProof] Booking UUID: $bookingUuid');
      }

      // Save payment proof record to database
      if (kDebugMode) {
        print('📝 [UploadPaymentProof] Saving record to database...');
      }
      await _client.from('payment_proofs').insert({
        'booking_id': bookingUuid,
        'user_id': user.id,
        'file_path': publicUrl,
        'file_name': fileName,
        'status': 'pending',
      });

      if (kDebugMode) {
        print('✅ [UploadPaymentProof] Payment proof record saved to database');
      }

      // Update booking payment status to 'pending' (waiting for verification)
      await _client
          .from('bookings')
          .update({
            'payment_status': 'pending',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('booking_id', bookingId);

      if (kDebugMode) {
        print('✅ [UploadPaymentProof] Booking payment status updated');
      }
      if (kDebugMode) {
        print('✅ [UploadPaymentProof] Upload completed successfully');
      }

      return publicUrl;
    } catch (e) {
      if (kDebugMode) print('❌ [UploadPaymentProof] Error: $e');
      throw Exception('Failed to upload payment proof: $e');
    }
  }

  /// Read file as bytes (helper function)
  static Future<Uint8List?> _readFileAsBytes(String filePath) async {
    try {
      final file = await _readFile(filePath);
      return file;
    } catch (e) {
      if (kDebugMode) print('❌ [ReadFileAsBytes] Error: $e');
      return null;
    }
  }

  /// Platform-specific file reading
  static Future<Uint8List> _readFile(String filePath) async {
    try {
      final file = await File(filePath).readAsBytes();
      return file;
    } catch (e) {
      if (kDebugMode) print('❌ [ReadFile] Error reading file: $e');
      rethrow;
    }
  }

  /// Fetch payment proofs for a booking
  static Future<List<Map<String, dynamic>>> fetchPaymentProofs({
    required String bookingId,
  }) async {
    try {
      if (kDebugMode) {
        print(
          '📝 [FetchPaymentProofs] Fetching proofs for booking: $bookingId',
        );
      }

      final response = await _client
          .from('payment_proofs')
          .select()
          .eq('booking_id', bookingId)
          .order('created_at', ascending: false);

      if (kDebugMode) {
        print(
          '✅ [FetchPaymentProofs] Found ${(response as List).length} proofs',
        );
      }
      return (response).cast<Map<String, dynamic>>();
    } catch (e) {
      if (kDebugMode) print('❌ [FetchPaymentProofs] Error: $e');
      throw Exception('Failed to fetch payment proofs: $e');
    }
  }

  /// Fetch payment proof URL by booking UUID
  static Future<String?> fetchPaymentProofByBookingUuid({
    required String bookingUuid,
  }) async {
    try {
      if (kDebugMode) {
        print(
          '📝 [FetchPaymentProofByUuid] Fetching proof for booking UUID: $bookingUuid',
        );
      }

      final response = await _client
          .from('payment_proofs')
          .select('file_path')
          .eq('booking_id', bookingUuid)
          .order('created_at', ascending: false)
          .limit(1);

      if (response.isEmpty) {
        if (kDebugMode) {
          print(
            'ℹ️ [FetchPaymentProofByUuid] No proof found for booking: $bookingUuid',
          );
        }
        return null;
      }

      final proofUrl = (response as List).first['file_path'] as String?;

      if (proofUrl == null) {
        if (kDebugMode) print('ℹ️ [FetchPaymentProofByUuid] Proof URL is null');
        return null;
      }

      try {
        final uri = Uri.parse(proofUrl);
        final pathSegments = uri.pathSegments;

        final bucketIndex = pathSegments.indexOf('payment-proofs');
        if (bucketIndex != -1 && bucketIndex < pathSegments.length - 1) {
          final storagePath = pathSegments.sublist(bucketIndex + 1).join('/');
          if (kDebugMode) {
            print('📝 [FetchPaymentProofByUuid] Storage path: $storagePath');
          }

          final signedUrl = await _client.storage
              .from('payment-proofs')
              .createSignedUrl(storagePath, 3600); // 1 hour

          if (kDebugMode) {
            print('✅ [FetchPaymentProofByUuid] Generated signed URL');
          }
          return signedUrl;
        }
      } catch (e) {
        if (kDebugMode) {
          print(
            '⚠️ [FetchPaymentProofByUuid] Could not generate signed URL, using public URL: $e',
          );
        }
      }

      if (kDebugMode) {
        print('✅ [FetchPaymentProofByUuid] Using public URL: $proofUrl');
      }
      return proofUrl;
    } catch (e) {
      if (kDebugMode) print('❌ [FetchPaymentProofByUuid] Error: $e');
      return null;
    }
  }

  /// Verify payment proof (admin only)
  static Future<void> verifyPaymentProof({
    required String proofId,
    required bool isApproved,
    String? rejectionReason,
  }) async {
    try {
      final currentUserIsAdmin = await SupabaseAuthService.isAdmin();
      if (!currentUserIsAdmin) {
        throw Exception('Only admins can verify payment proofs');
      }

      if (kDebugMode) {
        print('📝 [VerifyPaymentProof] Verifying proof: $proofId');
      }

      final user = SupabaseAuthService.currentUser;
      if (user == null) {
        throw Exception('User must be logged in');
      }

      await _client
          .from('payment_proofs')
          .update({
            'status': isApproved ? 'verified' : 'rejected',
            'verified_by': user.id,
            'verified_at': DateTime.now().toIso8601String(),
            'verification_notes': rejectionReason,
          })
          .eq('id', proofId);

      if (isApproved) {
        final proofData = await _client
            .from('payment_proofs')
            .select('booking_id')
            .eq('id', proofId)
            .single();

        final bookingId = proofData['booking_id'] as String;

        final bookingData = await _client
            .from('bookings')
            .select('user_id')
            .eq('id', bookingId)
            .single();

        final userId = bookingData['user_id'] as String;

        await _client
            .from('bookings')
            .update({
              'payment_status': 'verified',
              'status': 'confirmed',
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', bookingId);

        try {
          await NotificationHelper.notifyPaymentVerified(
            userId: userId,
            bookingId: bookingId,
          );
          if (kDebugMode) {
            print('✅ [VerifyPaymentProof] Notification sent to user');
          }
        } catch (e) {
          if (kDebugMode) {
            print('⚠️ [VerifyPaymentProof] Failed to send notification: $e');
          }
        }
      } else {
        final proofData = await _client
            .from('payment_proofs')
            .select('booking_id')
            .eq('id', proofId)
            .single();

        final bookingId = proofData['booking_id'] as String;

        final bookingData = await _client
            .from('bookings')
            .select('user_id')
            .eq('id', bookingId)
            .single();

        final userId = bookingData['user_id'] as String;

        try {
          await NotificationHelper.notifyPaymentRejected(
            userId: userId,
            bookingId: bookingId,
          );
          if (kDebugMode) {
            print('✅ [VerifyPaymentProof] Rejection notification sent to user');
          }
        } catch (e) {
          if (kDebugMode) {
            print('⚠️ [VerifyPaymentProof] Failed to send notification: $e');
          }
        }
      }

      if (kDebugMode) {
        print(
          '✅ [VerifyPaymentProof] Payment proof ${isApproved ? 'approved' : 'rejected'}',
        );
      }
    } catch (e) {
      if (kDebugMode) print('❌ [VerifyPaymentProof] Error: $e');
      throw Exception('Failed to verify payment proof: $e');
    }
  }
}
