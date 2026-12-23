import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service untuk Modul Bidang Kepemudaan DISPORA Kabupaten Bandung
/// Menghubungkan aplikasi Flutter dengan tabel-tabel Supabase berawalan `youth_*`
/// serta storage bucket `youth-assets`.
class YouthService {
  static const String bucketName = 'youth-assets';
  static SupabaseClient get _db => Supabase.instance.client;

  // 1. CAROUSEL BANNER KEPEMUDAAN
  static Future<List<Map<String, dynamic>>> fetchBanners() async {
    try {
      final response = await _db
          .from('youth_banners')
          .select()
          .eq('is_active', true)
          .order('urutan', ascending: true);

      final list = (response as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      return list;
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ [YouthService] fetchBanners error: $e');
      }
      return [];
    }
  }

  // 2. BERITA & PENGUMUMAN DISPORA
  static Future<List<Map<String, dynamic>>> fetchPosts({String? tipeKonten}) async {
    try {
      var query = _db
          .from('youth_posts')
          .select()
          .eq('status_publish', 'Published');

      if (tipeKonten != null && tipeKonten.isNotEmpty) {
        query = query.eq('tipe_konten', tipeKonten);
      }

      final response = await query.order('tanggal_publikasi', ascending: false);

      return (response as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ [YouthService] fetchPosts error: $e');
      }
      return [];
    }
  }

  // 3. AGENDA KEGIATAN & PELATIHAN
  static Future<List<Map<String, dynamic>>> fetchActivities() async {
    try {
      final response = await _db
          .from('youth_activities')
          .select()
          .order('tanggal_mulai', ascending: true);

      return (response as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ [YouthService] fetchActivities error: $e');
      }
      return [];
    }
  }

  // 4. DAFTAR PESERTA PELATIHAN
  static Future<bool> registerActivity({
    required int activityId,
    required String nik,
    required String namaLengkap,
    required String hpWhatsapp,
    required String kecamatan,
    int? usia,
    String? statusPekerjaan,
  }) async {
    try {
      await _db.from('youth_activity_registrations').insert({
        'activity_id': activityId,
        'nik': nik,
        'nama_lengkap': namaLengkap,
        'hp_whatsapp': hpWhatsapp,
        'kecamatan': kecamatan,
        'usia': usia,
        'status_pekerjaan': statusPekerjaan,
        'status_verifikasi': 'Menunggu',
      });

      // Update kuota pendaftar di kegiatan
      try {
        final current = await _db
            .from('youth_activities')
            .select('jumlah_pendaftar')
            .eq('id', activityId)
            .maybeSingle();

        final count = ((current?['jumlah_pendaftar'] as int?) ?? 0) + 1;
        await _db
            .from('youth_activities')
            .update({'jumlah_pendaftar': count})
            .eq('id', activityId);
      } catch (_) {}

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ [YouthService] registerActivity error: $e');
      }
      return false;
    }
  }

  // 5. DATA OKP (ORGANISASI KEMASYARAKATAN PEMUDA)
  static Future<List<Map<String, dynamic>>> fetchOKP({String? kecamatan}) async {
    try {
      var query = _db.from('youth_okp').select();
      if (kecamatan != null && kecamatan.isNotEmpty && kecamatan != 'Semua') {
        query = query.eq('kecamatan', kecamatan);
      }

      final response = await query.order('id', ascending: false);
      return (response as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ [YouthService] fetchOKP error: $e');
      }
      return [];
    }
  }

  // 6. PEMUDA PELOPOR
  static Future<List<Map<String, dynamic>>> fetchPioneers() async {
    try {
      final response = await _db
          .from('youth_pioneers')
          .select()
          .order('nilai_seleksi', ascending: false);

      return (response as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ [YouthService] fetchPioneers error: $e');
      }
      return [];
    }
  }

  // 7. WIRAUSAHA MUDA (BEDAS PRENEUR)
  static Future<List<Map<String, dynamic>>> fetchEntrepreneurs() async {
    try {
      final response = await _db
          .from('youth_entrepreneurs')
          .select()
          .order('id', ascending: false);

      return (response as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ [YouthService] fetchEntrepreneurs error: $e');
      }
      return [];
    }
  }

  // 8. DATA PRESTASI
  static Future<List<Map<String, dynamic>>> fetchAchievements() async {
    try {
      final response = await _db
          .from('youth_achievements')
          .select()
          .order('tahun', ascending: false);

      return (response as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ [YouthService] fetchAchievements error: $e');
      }
      return [];
    }
  }

  // 9. PUBLIC URL DARI STORAGE BUCKET
  static String getPublicAssetUrl(String storagePath) {
    if (storagePath.startsWith('http://') || storagePath.startsWith('https://')) {
      return storagePath;
    }
    return _db.storage.from(bucketName).getPublicUrl(storagePath);
  }
}
