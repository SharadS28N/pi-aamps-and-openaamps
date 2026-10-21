import 'package:flutter/material.dart';
import '../services/concert_service.dart';
import '../services/audio_player_service.dart';
import 'app_alert.dart';

/// Modal providing a comprehensive Singer / Creator live concert studio & telemetry console.
class SingerStudioModal extends StatefulWidget {
  final AudioPlayerService audioService;
  final LiveConcert concert;

  const SingerStudioModal({
    super.key,
    required this.audioService,
    required this.concert,
  });

  @override
  State<SingerStudioModal> createState() => _SingerStudioModalState();
}

class _SingerStudioModalState extends State<SingerStudioModal> {
  final ConcertService _concert = ConcertService.instance;
  final TextEditingController _announcementCtrl = TextEditingController();

  final List<(String, Color)> _lightingPalettes = [
    ('Laser Neon', Color(0xFF1DB954)),
    ('Cyber Cyan', Color(0xFF00F2FE)),
    ('Crimson Flame', Color(0xFFEF4444)),
    ('Golden VIP', Color(0xFFFFB800)),
    ('Deep Violet', Color(0xFFA855F7)),
    ('Pure Strobe', Color(0xFFFFFFFF)),
  ];

  @override
  void dispose() {
    _announcementCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _concert,
      builder: (context, _) {
        final c = _concert.currentConcert;
        final isLive = _concert.isStageLive;
        final currentLight = _concert.lightstickColor;

        final revenue = c.isPaid ? c.bookedSeats * c.ticketPrice : 0.0;
        final energyPct = (c.crowdEnergy * 100).toInt().clamp(0, 100);

        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0C0C10),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isLive ? const Color(0xFFEF4444) : Colors.white38,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Singer Stage Studio & Telemetry',
                            style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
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
                  Text(
                    '${c.title} • ${c.artist}',
                    style: const TextStyle(color: Color(0xFF1DB954), fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),

                  // BROADCAST MASTER TOGGLE
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16161C),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isLive ? const Color(0xFFEF4444) : Colors.white12,
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isLive ? 'STAGE BROADCAST IS LIVE' : 'STAGE IN STANDBY',
                              style: TextStyle(
                                color: isLive ? const Color(0xFFEF4444) : Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isLive
                                  ? 'Broadcasting audio, lighting & telemetry to ${_concert.liveAudienceCount} fans'
                                  : 'Tap to go live and stream your setlist to the Arena',
                              style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 11),
                            ),
                          ],
                        ),
                        Switch(
                          value: isLive,
                          activeThumbColor: const Color(0xFFEF4444),
                          onChanged: (val) {
                            _concert.setBroadcastLive(val);
                            if (val && c.setlist.isNotEmpty) {
                              widget.audioService.playTrack(c.setlist.first);
                            }
                            AppAlert.show(
                              context,
                              val ? 'Concert broadcast is now LIVE!' : 'Concert broadcast paused',
                              isSuccess: val,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // LIVE TELEMETRY DASHBOARD METRICS
                  const Text(
                    'LIVE STAGE TELEMETRY',
                    style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildMetricTile(
                        title: 'LIVE AUDIENCE',
                        value: '${_concert.liveAudienceCount}',
                        icon: Icons.people_alt_rounded,
                        accent: const Color(0xFF00F2FE),
                      ),
                      const SizedBox(width: 10),
                      _buildMetricTile(
                        title: 'TICKETS BOOKED',
                        value: '${c.bookedSeats} / ${c.totalSeats}',
                        icon: Icons.confirmation_number_rounded,
                        accent: const Color(0xFF1DB954),
                      ),
                      const SizedBox(width: 10),
                      _buildMetricTile(
                        title: 'BOX OFFICE',
                        value: c.isPaid ? '\$${revenue.toStringAsFixed(0)}' : 'FREE',
                        icon: Icons.attach_money_rounded,
                        accent: const Color(0xFFFFB800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Crowd Energy Meter
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141418),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'CROWD CHEER ENERGY',
                              style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '$energyPct% HYPED',
                              style: const TextStyle(color: Color(0xFF1DB954), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: c.crowdEnergy.clamp(0.0, 1.0),
                            backgroundColor: Colors.white12,
                            color: const Color(0xFF1DB954),
                            minHeight: 5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // STAGE LIGHTING ATMOSPHERE CONTROLLER
                  const Text(
                    'STAGE LIGHTING ATMOSPHERE',
                    style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tap a palette to instantly sync stage laser beams and fans\' lightsticks via Cloud Firestore.',
                    style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 11),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _lightingPalettes.map((p) {
                      final isSelected = currentLight == p.$2;
                      return GestureDetector(
                        onTap: () {
                          _concert.setStageLighting(p.$2);
                          AppAlert.show(context, 'Stage lighting synced to ${p.$1}', isSuccess: true);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? p.$2.withValues(alpha: 0.25) : const Color(0xFF16161C),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? p.$2 : Colors.white12,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: p.$2,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                p.$1,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.white70,
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // LIVE STAGE SETLIST SWITCHER
                  const Text(
                    'PERFORMANCE SETLIST',
                    style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tap any song to broadcast it as the active performance track in the Arena.',
                    style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 11),
                  ),
                  const SizedBox(height: 10),
                  if (c.setlist.isEmpty)
                    const Text('No tracks loaded in setlist.', style: TextStyle(color: Colors.white38, fontSize: 12))
                  else
                    Column(
                      children: c.setlist.map((track) {
                        final isPerforming = c.currentSongTitle == track.title;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isPerforming ? const Color(0xFF1DB954).withValues(alpha: 0.15) : const Color(0xFF16161C),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isPerforming ? const Color(0xFF1DB954) : Colors.white10,
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.network(
                                  track.artworkUrl,
                                  width: 36,
                                  height: 36,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(width: 36, height: 36, color: Colors.white12),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      track.title,
                                      style: TextStyle(
                                        color: isPerforming ? const Color(0xFF1DB954) : Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      track.artist,
                                      style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isPerforming ? const Color(0xFF1DB954) : Colors.white12,
                                  foregroundColor: isPerforming ? Colors.black : Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                icon: Icon(isPerforming ? Icons.equalizer_rounded : Icons.sensors_rounded, size: 14),
                                label: Text(
                                  isPerforming ? 'ON STAGE' : 'Broadcast',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                                onPressed: () {
                                  _concert.broadcastSetlistTrack(track, widget.audioService);
                                  AppAlert.show(context, 'Broadcasting "${track.title}" to Live Arena', isSuccess: true);
                                },
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 20),

                  // STAGE MIC ANNOUNCEMENT
                  const Text(
                    'STAGE MIC & ANNOUNCEMENT',
                    style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF16161C),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: TextField(
                            controller: _announcementCtrl,
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                            decoration: const InputDecoration(
                              hintText: 'e.g. Sing with me Wembley! Encore coming up...',
                              hintStyle: TextStyle(color: Colors.white38, fontSize: 11),
                              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1DB954),
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.campaign_rounded, size: 16),
                        label: const Text('Broadcast', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        onPressed: () {
                          final text = _announcementCtrl.text.trim();
                          if (text.isNotEmpty) {
                            _concert.broadcastAnnouncement(text);
                            _announcementCtrl.clear();
                            AppAlert.show(context, 'Stage announcement sent to all attendees', isSuccess: true);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required IconData icon,
    required Color accent,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF141418),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accent, size: 16),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(color: Colors.white38, fontSize: 9, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
