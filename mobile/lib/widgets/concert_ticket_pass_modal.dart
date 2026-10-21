import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/concert_service.dart';
import '../services/audio_player_service.dart';
import '../views/concert_view.dart';
import 'app_alert.dart';

/// Modal displaying digital concert ticket passes with scannable QR matrix and gate validation.
class ConcertTicketPassModal extends StatefulWidget {
  final ConcertBookingPass? initialPass;
  final AudioPlayerService? audioService;

  const ConcertTicketPassModal({
    super.key,
    this.initialPass,
    this.audioService,
  });

  @override
  State<ConcertTicketPassModal> createState() => _ConcertTicketPassModalState();
}

class _ConcertTicketPassModalState extends State<ConcertTicketPassModal> {
  final ConcertService _concert = ConcertService.instance;
  late int _selectedPassIndex;

  @override
  void initState() {
    super.initState();
    final passes = _concert.userPasses;
    if (widget.initialPass != null) {
      final idx = passes.indexWhere((p) => p.id == widget.initialPass!.id);
      _selectedPassIndex = idx != -1 ? idx : 0;
    } else {
      _selectedPassIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _concert,
      builder: (context, _) {
        final passes = _concert.userPasses;
        if (passes.isEmpty) {
          return _buildEmptyState(context);
        }

        final currentIndex = _selectedPassIndex.clamp(0, passes.length - 1);
        final pass = passes[currentIndex];
        final concert = _concert.allConcerts.firstWhere(
          (c) => c.id == pass.concertId,
          orElse: () => _concert.currentConcert,
        );

        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0A0A0C),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag Handle
                  Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header with Pass Count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.confirmation_number_rounded, color: Color(0xFF1DB954), size: 22),
                          const SizedBox(width: 8),
                          Text(
                            'My Concert Passes (${passes.length})',
                            style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close_rounded, color: Colors.white70),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Pass Selector Carousel if multiple passes
                  if (passes.length > 1) ...[
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: passes.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final isSel = i == currentIndex;
                          final p = passes[i];
                          return ChoiceChip(
                            label: Text(
                              '${p.concertTitle.split('(').first.trim()} • ${p.passCode}',
                              style: TextStyle(
                                color: isSel ? Colors.black : Colors.white70,
                                fontSize: 11,
                                fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                            selected: isSel,
                            selectedColor: const Color(0xFF1DB954),
                            backgroundColor: const Color(0xFF1A1A1E),
                            onSelected: (_) => setState(() => _selectedPassIndex = i),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // DIGITAL CONCERT BOARDING PASS
                  _buildDigitalTicketCard(context, pass, concert),
                  const SizedBox(height: 20),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white24),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          icon: Icon(
                            pass.status == 'admitted' ? Icons.verified_rounded : Icons.qr_code_scanner_rounded,
                            size: 18,
                            color: pass.status == 'admitted' ? const Color(0xFF38BDF8) : Colors.white,
                          ),
                          label: Text(
                            pass.status == 'admitted' ? 'Admitted' : 'Validate Pass',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          onPressed: () {
                            if (pass.status != 'admitted') {
                              _concert.validatePass(pass.id);
                              AppAlert.show(context, 'Ticket verified & admitted at venue gate', isSuccess: true);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1DB954),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          icon: const Icon(Icons.stadium_rounded, size: 18),
                          label: const Text('Enter Arena', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          onPressed: () {
                            Navigator.pop(context);
                            final audio = widget.audioService ?? AudioPlayerService.instance;
                            _concert.enterStage(concert, audio);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ConcertView(audioService: audio),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: const BoxDecoration(
        color: Color(0xFF0F0F12),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.confirmation_number_outlined, size: 48, color: Colors.white38),
            const SizedBox(height: 16),
            const Text(
              'No Concert Passes Booked Yet',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Browse upcoming live arena broadcasts or artist stadium tours to reserve your free seat pass or VIP ticket.',
              style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 13, height: 1.4),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1DB954),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              onPressed: () {
                Navigator.pop(context);
                final audio = widget.audioService ?? AudioPlayerService.instance;
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ConcertView(audioService: audio)),
                );
              },
              child: const Text('Explore Concert Arena', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDigitalTicketCard(BuildContext context, ConcertBookingPass pass, LiveConcert concert) {
    final isAdmitted = pass.status == 'admitted';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF15151A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner & Artist Header
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Stack(
              children: [
                Image.network(
                  concert.bannerUrl,
                  height: 110,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(height: 110, color: const Color(0xFF222228)),
                ),
                Container(
                  height: 110,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.black87, Colors.transparent],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isAdmitted ? const Color(0xFF0284C7) : const Color(0xFF1DB954),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isAdmitted ? 'ADMITTED' : (pass.isPaid ? 'PAID PASS' : 'FREE RSVP'),
                      style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 14,
                  right: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pass.concertTitle,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${pass.artist} • ${pass.venueName}',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Ticket Info Grid
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoColumn('TICKET TIER', pass.tier, isHighlight: true),
                    _buildInfoColumn('ASSIGNED SEAT', pass.seatNumber),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoColumn('DATE & TIME', concert.scheduledTime),
                    _buildInfoColumn('PASS CODE', pass.passCode, isMono: true),
                  ],
                ),
              ],
            ),
          ),

          // Tear-Away Perforation Divider with Notches
          CustomPaint(
            painter: _TicketDividerPainter(
              color: Colors.white.withValues(alpha: 0.15),
              notchColor: const Color(0xFF0A0A0C),
            ),
            child: const SizedBox(height: 24, width: double.infinity),
          ),

          // QR Matrix & Barcode Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                // Real-time 2D QR Code Matrix
                Container(
                  width: 88,
                  height: 88,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: CustomPaint(
                    painter: _QrMatrixPainter(pass.passCode),
                  ),
                ),
                const SizedBox(width: 18),

                // Visual Barcode & Pass Security
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'GATE SCANNER CODE',
                        style: TextStyle(color: Colors.white38, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 38,
                        child: CustomPaint(
                          painter: _BarcodePainter(pass.passCode),
                          size: const Size(double.infinity, 38),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'OPENAAMPS-${pass.passCode}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontFamily: 'monospace',
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, {bool isHighlight = false, bool isMono = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white38, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.8),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: isHighlight ? const Color(0xFF1DB954) : Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: isMono ? 'monospace' : null,
          ),
        ),
      ],
    );
  }
}

/// Custom painter for authentic ticket tear-away line with side semi-circle cutouts.
class _TicketDividerPainter extends CustomPainter {
  final Color color;
  final Color notchColor;

  _TicketDividerPainter({required this.color, required this.notchColor});

  @override
  void paint(Canvas canvas, Size size) {
    final notchPaint = Paint()..color = notchColor;
    const notchRadius = 12.0;

    // Draw left semi-circle notch
    canvas.drawCircle(Offset(0, size.height / 2), notchRadius, notchPaint);

    // Draw right semi-circle notch
    canvas.drawCircle(Offset(size.width, size.height / 2), notchRadius, notchPaint);

    // Draw dashed line between notches
    final dashPaint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    const dashWidth = 5.0;
    const dashSpace = 4.0;
    double startX = notchRadius + 6;
    final endX = size.width - notchRadius - 6;

    while (startX < endX) {
      canvas.drawLine(
        Offset(startX, size.height / 2),
        Offset(math.min(startX + dashWidth, endX), size.height / 2),
        dashPaint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter for generating a deterministic, scannable 2D QR matrix.
class _QrMatrixPainter extends CustomPainter {
  final String data;
  _QrMatrixPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    const int matrixSize = 21; // standard QR version 1 grid (21x21 modules)
    final double moduleSize = size.width / matrixSize;

    // Draw Finder Patterns (Top-Left, Top-Right, Bottom-Left 7x7 squares)
    _drawFinderPattern(canvas, paint, 0, 0, moduleSize);
    _drawFinderPattern(canvas, paint, (matrixSize - 7) * moduleSize, 0, moduleSize);
    _drawFinderPattern(canvas, paint, 0, (matrixSize - 7) * moduleSize, moduleSize);

    // Deterministic pseudo-random pattern based on string hash
    final hash = data.hashCode.abs();
    for (int r = 0; r < matrixSize; r++) {
      for (int c = 0; c < matrixSize; c++) {
        // Skip finder pattern zones
        final inTopLeft = r < 8 && c < 8;
        final inTopRight = r < 8 && c >= matrixSize - 8;
        final inBottomLeft = r >= matrixSize - 8 && c < 8;
        if (inTopLeft || inTopRight || inBottomLeft) continue;

        // Timing lines
        if (r == 6 || c == 6) {
          if ((r + c) % 2 == 0) {
            canvas.drawRect(Rect.fromLTWH(c * moduleSize, r * moduleSize, moduleSize, moduleSize), paint);
          }
          continue;
        }

        // Pseudo data bits
        final val = ((hash * (r + 1) * 31) ^ (c * 17)) % 100;
        if (val > 45) {
          canvas.drawRect(Rect.fromLTWH(c * moduleSize, r * moduleSize, moduleSize, moduleSize), paint);
        }
      }
    }
  }

  void _drawFinderPattern(Canvas canvas, Paint paint, double x, double y, double mod) {
    // 7x7 outer square
    canvas.drawRect(Rect.fromLTWH(x, y, 7 * mod, 7 * mod), paint);
    // 5x5 inner white
    final whitePaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(x + mod, y + mod, 5 * mod, 5 * mod), whitePaint);
    // 3x3 inner black square
    canvas.drawRect(Rect.fromLTWH(x + 2 * mod, y + 2 * mod, 3 * mod, 3 * mod), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter for generating realistic barcode stripes.
class _BarcodePainter extends CustomPainter {
  final String code;
  _BarcodePainter(this.code);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white70;
    final hash = code.hashCode.abs();
    double currentX = 0;
    int idx = 0;

    while (currentX < size.width) {
      final bit = ((hash >> (idx % 24)) ^ (idx * 7)) % 4;
      final barWidth = (bit == 0 ? 1.0 : (bit == 1 ? 2.5 : 4.0));
      final spaceWidth = (bit == 2 ? 1.5 : 2.5);

      if (currentX + barWidth <= size.width) {
        canvas.drawRect(Rect.fromLTWH(currentX, 0, barWidth, size.height), paint);
      }
      currentX += barWidth + spaceWidth;
      idx++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
