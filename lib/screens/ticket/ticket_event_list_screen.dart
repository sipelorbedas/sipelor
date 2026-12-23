import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../models/ticket_event.dart';
import '../../services/ticket_service.dart';
import 'sjh_stadium_ticket_screen.dart';

class TicketEventListScreen extends StatefulWidget {
  const TicketEventListScreen({super.key});

  @override
  State<TicketEventListScreen> createState() => _TicketEventListScreenState();
}

class _TicketEventListScreenState extends State<TicketEventListScreen> {
  String _filter = 'all'; // 'all' | 'match' | 'concert'
  late Future<List<TicketEvent>> _eventsFuture;

  @override
  void initState() {
    super.initState();
    _eventsFuture = TicketService.instance.fetchActiveEvents();
  }

  void _refresh() {
    setState(() {
      _eventsFuture = TicketService.instance.fetchActiveEvents();
    });
  }

  String _formatRp(int amount) {
    final s = amount.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F766E),
        foregroundColor: Colors.white,
        title: Text(
          'Tiket Stadion SJH (3D)',
          style: GoogleFonts.mulish(fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: Column(
        children: [
          // Filter Chips
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Wrap(
              spacing: 8,
              children: [
                _filterChip('all', 'Semua'),
                _filterChip('match', 'Pertandingan'),
                _filterChip('concert', 'Konser / Festival'),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<TicketEvent>>(
              future: _eventsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFFE91E63)),
                  );
                }

                final allEvents = snapshot.data ?? const <TicketEvent>[];
                final filtered = _filter == 'all'
                    ? allEvents
                    : allEvents.where((e) => e.mode == _filter).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.confirmation_number_outlined,
                          size: 56,
                          color: Colors.black26,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Belum ada jadwal tiket aktif.',
                          style: GoogleFonts.mulish(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => _refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _eventCard(filtered[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label) {
    final selected = _filter == value;
    return ChoiceChip(
      label: Text(
        label,
        style: GoogleFonts.mulish(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : Colors.black87,
        ),
      ),
      selected: selected,
      selectedColor: const Color(0xFFE91E63),
      backgroundColor: const Color(0xFFF1F5F9),
      onSelected: (_) => setState(() => _filter = value),
    );
  }

  Widget _eventCard(TicketEvent event) {
    final isMatch = event.mode == 'match';
    final badgeColor =
        isMatch ? const Color(0xFF059669) : const Color(0xFFE91E63);
    final dateText = DateFormat('dd MMM yyyy • HH:mm', 'id_ID')
        .format(event.eventDate);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isMatch ? 'Pertandingan' : 'Konser / Festival',
                  style: GoogleFonts.mulish(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                dateText,
                style: GoogleFonts.mulish(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            event.title,
            style: GoogleFonts.mulish(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
          if (event.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              event.description,
              style: GoogleFonts.mulish(fontSize: 12, color: Colors.black54),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mulai dari ${_formatRp(event.minPrice)}',
                      style: GoogleFonts.mulish(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFE91E63),
                      ),
                    ),
                    Text(
                      'Tersisa ${event.totalRemaining} / ${event.totalQuota} tiket',
                      style: GoogleFonts.mulish(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SjhStadiumTicketScreen(event: event),
                    ),
                  );
                },
                icon: const Icon(Icons.view_in_ar_rounded, size: 18),
                label: Text(
                  'Pilih Kursi 3D',
                  style: GoogleFonts.mulish(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE91E63),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
