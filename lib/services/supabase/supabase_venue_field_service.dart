import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/field.dart';
import '../../models/venue.dart' as venue_model;
import '../../utils/secure_logger.dart';
import 'supabase_auth_service.dart';

class SupabaseVenueFieldService {
  static SupabaseClient get _client => Supabase.instance.client;

  // Fetch all venues from fields table
  static Future<List<venue_model.Venue>> fetchVenues({
    String? searchQuery,
    String? location,
    bool activeOnly = false,
  }) async {
    try {
      SecureLogger.info('[FetchVenues] Fetching venues from fields...');

      var query = _client.from('fields').select();

      if (activeOnly) {
        query = query.eq('status', 'available');
      }

      if (location != null && location.isNotEmpty) {
        query = query.ilike('area', '%$location%');
      }

      final response = await query;
      final venueMap = <String, Map<String, dynamic>>{};

      for (var field in response as List) {
        final venueName = field['venue_name'] as String;
        final venueType = field['venue_type'] as String;
        final key = '$venueName-$venueType';

        if (searchQuery != null && searchQuery.isNotEmpty) {
          final q = searchQuery.toLowerCase();
          final matches = venueName.toLowerCase().contains(q) ||
              venueType.toLowerCase().contains(q);
          if (!matches) continue;
        }

        if (!venueMap.containsKey(key)) {
          venueMap[key] = {
            'id': field['id'],
            'name': venueName,
            'venue_type': venueType,
            'description': field['description'],
            'address': 'Jalak Harupat',
            'city': 'Bandung',
            'image_url': (field['image_urls'] is List &&
                    (field['image_urls'] as List).isNotEmpty)
                ? (field['image_urls'] as List).first
                : null,
            'rating': 0.0,
            'total_reviews': 0,
            'is_active': field['status'] == 'available',
            'created_at': field['created_at'],
            'updated_at': field['updated_at'],
          };
        }
      }

      final venues = venueMap.values
          .map((json) => venue_model.Venue.fromJson(json))
          .toList();

      SecureLogger.success(
        '[FetchVenues] Successfully fetched ${venues.length} unique venues from fields',
      );
      return venues;
    } catch (e) {
      SecureLogger.error('[FetchVenues] Error', e);
      throw Exception('Failed to fetch venues from fields: $e');
    }
  }

  // Fetch venue by ID
  static Future<venue_model.Venue?> fetchVenueById(String venueId) async {
    try {
      SecureLogger.info('[FetchVenueById] Fetching venue from fields: $venueId');

      final response = await _client
          .from('fields')
          .select()
          .eq('id', venueId)
          .single();

      final venueData = {
        'id': response['id'],
        'name': response['venue_name'],
        'venue_type': response['venue_type'],
        'description': response['description'],
        'address': 'Jalak Harupat',
        'city': 'Bandung',
        'image_url': (response['image_urls'] is List &&
                (response['image_urls'] as List).isNotEmpty)
            ? (response['image_urls'] as List).first
            : null,
        'rating': 0.0,
        'total_reviews': 0,
        'is_active': response['status'] == 'available',
        'created_at': response['created_at'],
        'updated_at': response['updated_at'],
      };

      final venue = venue_model.Venue.fromJson(venueData);
      SecureLogger.success(
        '[FetchVenueById] Successfully fetched venue from field: ${venue.name}',
      );
      return venue;
    } catch (e) {
      SecureLogger.error('[FetchVenueById] Error', e);
      return null;
    }
  }

  // Fetch all fields
  static Future<List<Field>> fetchFields({
    String? venueId,
    String? venueType,
    String? searchQuery,
    String? area,
    bool activeOnly = false,
  }) async {
    try {
      SecureLogger.info('[FetchFields] Fetching fields...');

      var query = _client.from('fields').select();

      if (venueId != null) {
        query = query.eq('id', venueId);
      }

      if (venueType != null) {
        query = query.eq('venue_type', venueType);
      }

      if (area != null) {
        query = query.eq('area', area);
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('venue_name', '%$searchQuery%');
      }

      if (activeOnly) {
        query = query.eq('is_active', true);
      }

      final response = await query
          .order('created_at', ascending: false)
          .timeout(const Duration(seconds: 15));

      final fields = (response as List)
          .map((json) => Field.fromJson(json as Map<String, dynamic>))
          .toList();

      SecureLogger.success(
        '[FetchFields] Successfully fetched ${fields.length} fields',
      );

      return fields;
    } catch (e) {
      SecureLogger.error('[FetchFields] Error', e);
      throw Exception('Failed to fetch fields: $e');
    }
  }

  // Fetch field by ID
  static Future<Field?> fetchFieldById(String fieldId) async {
    try {
      SecureLogger.info('[FetchFieldById] Fetching field: $fieldId');

      final response = await _client
          .from('fields')
          .select()
          .eq('id', fieldId)
          .single();

      final field = Field.fromJson(response);
      SecureLogger.success(
        '[FetchFieldById] Successfully fetched field: ${field.venueName}',
      );
      return field;
    } catch (e) {
      SecureLogger.error('[FetchFieldById] Error', e);
      return null;
    }
  }

  // Create new field (admin only)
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
  }) async {
    try {
      final currentUserIsAdmin = await SupabaseAuthService.isAdmin();
      if (!currentUserIsAdmin) {
        throw Exception('Only admins can create fields');
      }

      SecureLogger.info('[CreateField] Creating new field: $venueName');

      final insertData = {
        'venue_name': venueName,
        'venue_type': venueType,
        'area': area,
        'satuan': satuan,
        'description': description,
        'price_per_hour': pricePerHour,
        'status': status.value,
        'is_active': status == FieldStatus.available,
        'image_urls': imageUrls,
        'latitude': latitude,
        'longitude': longitude,
        'ukuran_lapangan': ukuranLapangan,
        'kapasitas': kapasitas,
        'tempat_parkir': tempatParkir,
        'mushola': mushola,
        'cctv': cctv,
        'ruang_tunggu': ruangTunggu,
        'ruang_ganti': ruangGanti,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (venueId != null) {
        insertData['venue_id'] = venueId;
      }

      final response = await _client
          .from('fields')
          .insert(insertData)
          .select()
          .single();

      final field = Field.fromJson(response);
      SecureLogger.success(
        '[CreateField] Field created successfully: ${field.id}',
      );
      return field;
    } catch (e) {
      SecureLogger.error('[CreateField] Error', e);
      throw Exception('Failed to create field: $e');
    }
  }

  // Update field (admin only)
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
  }) async {
    try {
      final currentUserIsAdmin = await SupabaseAuthService.isAdmin();
      if (!currentUserIsAdmin) {
        throw Exception('Only admins can update fields');
      }

      SecureLogger.info('[UpdateField] Updating field: $fieldId');

      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (venueId != null) updates['venue_id'] = venueId;
      if (venueName != null) updates['venue_name'] = venueName;
      if (venueType != null) updates['venue_type'] = venueType;
      if (area != null) updates['area'] = area;
      if (satuan != null) updates['satuan'] = satuan;
      if (description != null) updates['description'] = description;
      if (pricePerHour != null) updates['price_per_hour'] = pricePerHour;
      if (status != null) {
        updates['status'] = status.value;
        updates['is_active'] = status == FieldStatus.available;
      }
      if (imageUrls != null) updates['image_urls'] = imageUrls;
      if (latitude != null) updates['latitude'] = latitude;
      if (longitude != null) updates['longitude'] = longitude;
      if (ukuranLapangan != null) updates['ukuran_lapangan'] = ukuranLapangan;
      if (kapasitas != null) updates['kapasitas'] = kapasitas;
      if (tempatParkir != null) updates['tempat_parkir'] = tempatParkir;
      if (mushola != null) updates['mushola'] = mushola;
      if (cctv != null) updates['cctv'] = cctv;
      if (ruangTunggu != null) updates['ruang_tunggu'] = ruangTunggu;
      if (ruangGanti != null) updates['ruang_ganti'] = ruangGanti;

      final response = await _client
          .from('fields')
          .update(updates)
          .eq('id', fieldId)
          .select()
          .single();

      final field = Field.fromJson(response);
      SecureLogger.success('[UpdateField] Field updated successfully');
      return field;
    } catch (e) {
      SecureLogger.error('[UpdateField] Error', e);
      throw Exception('Failed to update field: $e');
    }
  }

  // Delete field (admin only)
  static Future<void> deleteField(String fieldId) async {
    try {
      final currentUserIsAdmin = await SupabaseAuthService.isAdmin();
      if (!currentUserIsAdmin) {
        throw Exception('Only admins can delete fields');
      }

      SecureLogger.info('[DeleteField] Deleting field: $fieldId');
      await _client.from('fields').delete().eq('id', fieldId);
      SecureLogger.success('[DeleteField] Field deleted successfully');
    } catch (e) {
      SecureLogger.error('[DeleteField] Error', e);
      throw Exception('Failed to delete field: $e');
    }
  }

  // Toggle field status
  static Future<void> toggleFieldStatus(
    String fieldId,
    FieldStatus newStatus,
  ) async {
    try {
      await updateField(fieldId: fieldId, status: newStatus);
      SecureLogger.success(
        '[ToggleFieldStatus] Field status updated to: ${newStatus.value}',
      );
    } catch (e) {
      SecureLogger.error('[ToggleFieldStatus] Error', e);
      throw Exception('Failed to toggle field status: $e');
    }
  }

  // Upload field image
  static Future<String> uploadFieldImage({
    String? fieldId,
    dynamic imageFile,
    String? fileExtension,
    String? fileName,
    List<int>? fileBytes,
  }) async {
    try {
      final actualFileName = fileName ??
          'field_${fieldId ?? 'img'}_${DateTime.now().millisecondsSinceEpoch}.${fileExtension ?? 'jpg'}';
      SecureLogger.info('[UploadFieldImage] Uploading image: $actualFileName');

      Uint8List uint8ListBytes;
      if (fileBytes != null) {
        uint8ListBytes = Uint8List.fromList(fileBytes);
      } else if (imageFile is Uint8List) {
        uint8ListBytes = imageFile;
      } else if (imageFile != null) {
        uint8ListBytes = await (imageFile as dynamic).readAsBytes();
      } else {
        throw Exception('No file or byte data provided for upload');
      }

      final extension = (fileExtension ?? actualFileName.split('.').last).toLowerCase();
      final uniqueFileName = 'field_${DateTime.now().millisecondsSinceEpoch}_$actualFileName';

      String contentType = 'image/jpeg';
      if (extension == 'png') {
        contentType = 'image/png';
      } else if (extension == 'webp') {
        contentType = 'image/webp';
      } else if (extension == 'gif') {
        contentType = 'image/gif';
      }

      await _client.storage
          .from('field-images')
          .uploadBinary(
            uniqueFileName,
            uint8ListBytes,
            fileOptions: FileOptions(contentType: contentType, upsert: false),
          );

      final publicUrl = _client.storage
          .from('field-images')
          .getPublicUrl(uniqueFileName);

      SecureLogger.success(
        '[UploadFieldImage] Image uploaded successfully: $publicUrl',
      );
      return publicUrl;
    } catch (e) {
      SecureLogger.error('[UploadFieldImage] Error', e);
      throw Exception('Failed to upload image: $e');
    }
  }

  // Delete field image
  static Future<void> deleteFieldImage(String imageUrl) async {
    try {
      SecureLogger.info('[DeleteFieldImage] Deleting image: $imageUrl');
      final uri = Uri.parse(imageUrl);
      final fileName = uri.pathSegments.last;
      await _client.storage.from('field-images').remove([fileName]);
      SecureLogger.success('[DeleteFieldImage] Image deleted successfully');
    } catch (e) {
      SecureLogger.error('[DeleteFieldImage] Error', e);
    }
  }

  // Upload profile image
  static Future<String> uploadProfileImage({
    required String userId,
    required File file,
  }) async {
    try {
      final fileBytes = await file.readAsBytes();
      final fileName = file.path.split('/').last;
      final extension = fileName.split('.').last.toLowerCase();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final uniqueFileName = 'avatar_${userId}_$timestamp.$extension';

      String contentType = 'image/jpeg';
      if (extension == 'png') {
        contentType = 'image/png';
      } else if (extension == 'webp') {
        contentType = 'image/webp';
      }

      await _client.storage
          .from('profile-avatars')
          .uploadBinary(
            uniqueFileName,
            fileBytes,
            fileOptions: FileOptions(
              contentType: contentType,
              upsert: true,
            ),
          );

      final baseUrl = _client.storage
          .from('profile-avatars')
          .getPublicUrl(uniqueFileName);

      return '$baseUrl?t=$timestamp';
    } catch (e) {
      throw Exception('Failed to upload profile image: $e');
    }
  }

  // Delete profile image
  static Future<void> deleteProfileImage(String imageUrl) async {
    try {
      final uri = Uri.parse(imageUrl);
      String fileName = uri.pathSegments.last;
      if (fileName.contains('?')) {
        fileName = fileName.split('?').first;
      }
      await _client.storage.from('profile-avatars').remove([fileName]);
    } catch (_) {}
  }
}
