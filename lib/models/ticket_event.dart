class TicketZoneConfig {
  final String id;
  final String label;
  final int price;
  final int quota;
  final int sold;
  final int disabilityQuota;
  final bool hasBlocks;
  final String colorHex;

  const TicketZoneConfig({
    required this.id,
    required this.label,
    required this.price,
    required this.quota,
    this.sold = 0,
    this.disabilityQuota = 0,
    this.hasBlocks = false,
    required this.colorHex,
  });

  int get remaining => (quota - sold).clamp(0, quota);

  factory TicketZoneConfig.fromMap(Map<String, dynamic> map) {
    return TicketZoneConfig(
      id: (map['zone_id'] ?? map['id'] ?? '').toString(),
      label: (map['label'] ?? '').toString(),
      price: (map['price'] as num?)?.toInt() ?? 0,
      quota: (map['quota'] as num?)?.toInt() ?? 0,
      sold: (map['sold'] as num?)?.toInt() ?? 0,
      disabilityQuota: (map['disability_quota'] as num?)?.toInt() ?? 0,
      hasBlocks: map['has_blocks'] == true,
      colorHex: (map['color_hex'] ?? '#10b981').toString(),
    );
  }

  Map<String, dynamic> toStadiumJson() {
    return {
      'id': id,
      'label': label,
      'price': price,
      'quota': quota,
      'sold': sold,
      'disabilityQuota': disabilityQuota,
      'hasBlocks': hasBlocks,
      'color': colorHex,
    };
  }
}

class TicketEvent {
  final String id;
  final String title;
  final String mode; // 'match' | 'concert'
  final DateTime eventDate;
  final String venueName;
  final String description;
  final bool isActive;
  final List<TicketZoneConfig> zones;
  final List<String> bookedSeats;

  const TicketEvent({
    required this.id,
    required this.title,
    required this.mode,
    required this.eventDate,
    required this.venueName,
    this.description = '',
    this.isActive = true,
    required this.zones,
    this.bookedSeats = const [],
  });

  int get totalQuota => zones.fold(0, (sum, z) => sum + z.quota);
  int get totalRemaining => zones.fold(0, (sum, z) => sum + z.remaining);
  int get minPrice =>
      zones.isEmpty ? 0 : zones.map((z) => z.price).reduce((a, b) => a < b ? a : b);

  factory TicketEvent.fromMap(
    Map<String, dynamic> map, {
    List<TicketZoneConfig> zones = const [],
    List<String> bookedSeats = const [],
  }) {
    return TicketEvent(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      mode: (map['mode'] ?? 'match').toString(),
      eventDate: DateTime.tryParse((map['event_date'] ?? '').toString()) ??
          DateTime.now(),
      venueName: (map['venue_name'] ?? 'Stadion Si Jalak Harupat').toString(),
      description: (map['description'] ?? '').toString(),
      isActive: map['is_active'] != false,
      zones: zones,
      bookedSeats: bookedSeats,
    );
  }

  Map<String, dynamic> toStadiumJson() {
    return {
      'eventId': id,
      'title': title,
      'mode': mode,
      'bookedSeats': bookedSeats,
      'zones': zones.map((z) => z.toStadiumJson()).toList(),
    };
  }
}
