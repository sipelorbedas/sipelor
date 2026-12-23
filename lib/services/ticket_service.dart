import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart' show isSupabaseInitialized;
import '../models/ticket_event.dart';

class TicketService {
  TicketService._();
  static final TicketService instance = TicketService._();

  Future<List<TicketEvent>> fetchActiveEvents() async {
    if (!isSupabaseInitialized) {
      return _fallbackEvents();
    }

    try {
      final client = Supabase.instance.client;
      final eventsRes = await client
          .from('ticket_events')
          .select('*, ticket_zones(*)')
          .eq('is_active', true)
          .order('event_date', ascending: true);

      final rows = (eventsRes as List).cast<Map<String, dynamic>>();
      if (rows.isEmpty) {
        return _fallbackEvents();
      }

      final result = <TicketEvent>[];
      for (final row in rows) {
        final rawZones = (row['ticket_zones'] as List?) ?? const [];
        final zones = rawZones
            .map((z) => TicketZoneConfig.fromMap(Map<String, dynamic>.from(z)))
            .toList();

        final eventId = row['id'].toString();
        final ordersRes = await client
            .from('ticket_orders')
            .select('seat_id')
            .eq('event_id', eventId)
            .neq('status', 'cancelled');

        final bookedSeats = (ordersRes as List)
            .map((o) => o['seat_id']?.toString())
            .whereType<String>()
            .where((s) => s.isNotEmpty)
            .toList();

        result.add(TicketEvent.fromMap(
          row,
          zones: zones,
          bookedSeats: bookedSeats,
        ));
      }
      return result;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('TicketService.fetchActiveEvents fallback: $e');
      }
      return _fallbackEvents();
    }
  }

  Future<String> createOrder({
    required String eventId,
    required String zoneId,
    required String zoneLabel,
    String? blockId,
    String? seatId,
    bool isDisability = false,
    required int quantity,
    required int unitPrice,
    required int totalPrice,
  }) async {
    if (!isSupabaseInitialized || eventId.startsWith('demo-')) {
      return 'TKT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    }

    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    final res = await client.rpc('book_stadium_ticket', params: {
      'p_event_id': eventId,
      'p_user_id': user?.id,
      'p_zone_id': zoneId,
      'p_zone_label': zoneLabel,
      'p_block_id': blockId,
      'p_seat_id': seatId,
      'p_is_disability': isDisability,
      'p_quantity': quantity,
      'p_unit_price': unitPrice,
      'p_total_price': totalPrice,
    });
    return res.toString();
  }

  List<TicketEvent> _fallbackEvents() {
    final now = DateTime.now();
    return [
      TicketEvent(
        id: 'demo-match-1',
        title: 'Big Match Kab. Bandung • Si Jalak Harupat',
        mode: 'match',
        eventDate: now.add(const Duration(days: 3)),
        venueName: 'Stadion Si Jalak Harupat',
        description:
            'Kapasitas 27.000 kursi. Barat VIP & Timur pakai blok; Utara & Selatan tanpa blok; Disabilitas khusus Barat.',
        zones: const [
          TicketZoneConfig(
            id: 'barat',
            label: 'Barat VIP',
            price: 150000,
            quota: 5000,
            sold: 120,
            disabilityQuota: 60,
            hasBlocks: true,
            colorHex: '#e11d48',
          ),
          TicketZoneConfig(
            id: 'timur',
            label: 'Timur',
            price: 85000,
            quota: 8000,
            sold: 340,
            disabilityQuota: 0,
            hasBlocks: true,
            colorHex: '#10b981',
          ),
          TicketZoneConfig(
            id: 'utara',
            label: 'Utara',
            price: 60000,
            quota: 7000,
            sold: 410,
            disabilityQuota: 0,
            hasBlocks: false,
            colorHex: '#3b82f6',
          ),
          TicketZoneConfig(
            id: 'selatan',
            label: 'Selatan',
            price: 60000,
            quota: 7000,
            sold: 290,
            disabilityQuota: 0,
            hasBlocks: false,
            colorHex: '#8b5cf6',
          ),
        ],
        bookedSeats: const ['barat-A-A2', 'timur-B-B3', 'UTARA-A4', 'SELATAN-B2'],
      ),
      TicketEvent(
        id: 'demo-concert-1',
        title: 'Bedas Music Fest 2026 • SJH',
        mode: 'concert',
        eventDate: now.add(const Duration(days: 10)),
        venueName: 'Stadion Si Jalak Harupat',
        description:
            'Konser musik terbuka: Festival 1 & 2 di area lapangan + Tribun Barat, Timur, Selatan.',
        zones: const [
          TicketZoneConfig(
            id: 'fest1',
            label: 'Festival 1',
            price: 350000,
            quota: 2500,
            sold: 420,
            colorHex: '#ec4899',
          ),
          TicketZoneConfig(
            id: 'fest2',
            label: 'Festival 2',
            price: 220000,
            quota: 3500,
            sold: 610,
            colorHex: '#f59e0b',
          ),
          TicketZoneConfig(
            id: 'barat',
            label: 'Barat',
            price: 280000,
            quota: 7000,
            sold: 500,
            colorHex: '#e11d48',
          ),
          TicketZoneConfig(
            id: 'timur',
            label: 'Timur',
            price: 280000,
            quota: 7000,
            sold: 450,
            colorHex: '#10b981',
          ),
          TicketZoneConfig(
            id: 'selatan',
            label: 'Selatan',
            price: 180000,
            quota: 7000,
            sold: 380,
            colorHex: '#8b5cf6',
          ),
        ],
      ),
    ];
  }
}
