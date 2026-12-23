import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import '../../models/ticket_event.dart';
import '../../services/ticket_service.dart';
import 'stadium_3d_view.dart';

class SjhStadiumTicketScreen extends StatefulWidget {
  final TicketEvent event;

  const SjhStadiumTicketScreen({super.key, required this.event});

  @override
  State<SjhStadiumTicketScreen> createState() => _SjhStadiumTicketScreenState();
}

class _SjhStadiumTicketScreenState extends State<SjhStadiumTicketScreen> {
  late TicketEvent _event;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _event = widget.event;
  }

  String _formatRp(num amount) {
    final s = amount.toInt().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp $buf';
  }

  void _handleOrderSelected(Map<String, dynamic> payload) {
    if (_isSubmitting) return;
    final zoneId = (payload['zoneId'] ?? '').toString();
    final zoneLabel = (payload['zoneLabel'] ?? '').toString();
    final blockId = payload['blockId']?.toString();
    final seatId = payload['seatId']?.toString();
    final isDisability = payload['isDisability'] == true;
    final quantity = (payload['quantity'] as num?)?.toInt() ?? 1;
    final unitPrice = (payload['unitPrice'] as num?)?.toInt() ?? 0;
    final totalPrice = (payload['totalPrice'] as num?)?.toInt() ?? unitPrice;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Konfirmasi Pemesanan Tiket',
                    style: GoogleFonts.mulish(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _detailRow('Event', _event.title),
                  _detailRow('Zona', zoneLabel),
                  if (seatId != null && seatId.isNotEmpty)
                    _detailRow(
                      'Kursi',
                      isDisability ? '$seatId (♿ Disabilitas)' : seatId,
                    ),
                  _detailRow('Jumlah', '$quantity tiket'),
                  const Divider(color: Colors.white12, height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Pembayaran',
                        style: GoogleFonts.mulish(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        _formatRp(totalPrice),
                        style: GoogleFonts.mulish(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFF472B6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () async {
                              setSheetState(() => _isSubmitting = true);
                              setState(() => _isSubmitting = true);
                              try {
                                final code =
                                    await TicketService.instance.createOrder(
                                  eventId: _event.id,
                                  zoneId: zoneId,
                                  zoneLabel: zoneLabel,
                                  blockId: blockId,
                                  seatId: seatId,
                                  isDisability: isDisability,
                                  quantity: quantity,
                                  unitPrice: unitPrice,
                                  totalPrice: totalPrice,
                                );
                                if (!mounted) return;
                                if (sheetCtx.mounted) {
                                  Navigator.of(sheetCtx).pop();
                                }
                                _showSuccessDialog(code, zoneLabel, seatId);
                              } catch (e) {
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Gagal memesan tiket: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              } finally {
                                if (mounted) {
                                  setState(() => _isSubmitting = false);
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE91E63),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Konfirmasi & Dapatkan E-Tiket',
                              style: GoogleFonts.mulish(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSuccessDialog(String ticketCode, String zoneLabel, String? seatId) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF10B981)),
            const SizedBox(width: 8),
            Text(
              'Tiket Dipesan!',
              style: GoogleFonts.mulish(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        content: Text(
          'Kode Booking: $ticketCode\nZona: $zoneLabel'
          '${seatId != null && seatId.isNotEmpty ? '\nKursi: $seatId' : ''}',
          style: GoogleFonts.mulish(color: Colors.white70, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup', style: TextStyle(color: Color(0xFF38BDF8))),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: GoogleFonts.mulish(fontSize: 13, color: Colors.white54),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.mulish(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070F1D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _event.title,
              style: GoogleFonts.mulish(
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              _event.venueName,
              style: GoogleFonts.mulish(fontSize: 11, color: Colors.white60),
            ),
          ],
        ),
      ),
      body: Stadium3dView(
        stadiumJson: _event.toStadiumJson(),
        onOrderSelected: _handleOrderSelected,
      ),
    );
  }
}
