import 'package:flutter/material.dart';
import '../services/audio_player_service.dart';
import 'app_alert.dart';

/// Modal for scheduling audio playback sleep timers with smooth fade-out.
class SleepTimerModal extends StatefulWidget {
  final AudioPlayerService audioService;

  const SleepTimerModal({
    super.key,
    required this.audioService,
  });

  @override
  State<SleepTimerModal> createState() => _SleepTimerModalState();
}

class _SleepTimerModalState extends State<SleepTimerModal> {
  double _customMinutes = 20.0;

  final List<int> _presetMinutes = [15, 30, 45, 60];

  String _formatRemaining(Duration? duration) {
    if (duration == null) return '';
    final m = duration.inMinutes;
    final s = duration.inSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Duration?>(
      valueListenable: widget.audioService.sleepTimerRemaining,
      builder: (context, remaining, _) {
        final isActive = remaining != null && remaining > Duration.zero;

        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0F0F12),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                        children: const [
                          Icon(Icons.bedtime_rounded, color: Color(0xFF38BDF8), size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Sleep Timer',
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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
                  const SizedBox(height: 4),
                  const Text(
                    'Automatically stops music playback after a set duration so you can fall asleep peacefully.',
                    style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 12, height: 1.3),
                  ),
                  const SizedBox(height: 16),

                  // Active Timer Indicator
                  if (isActive) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF181820),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TIMER ACTIVE',
                                style: TextStyle(color: Color(0xFF38BDF8), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_formatRemaining(remaining)} remaining',
                                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                              ),
                            ],
                          ),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFEF4444),
                              side: const BorderSide(color: Color(0xFFEF4444)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            ),
                            onPressed: () {
                              widget.audioService.cancelSleepTimer();
                              AppAlert.show(context, 'Sleep timer cancelled');
                            },
                            child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Quick Presets Grid
                  const Text(
                    'QUICK PRESETS',
                    style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: _presetMinutes.map((mins) {
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1A1A22),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                              ),
                            ),
                            onPressed: () {
                              widget.audioService.setSleepTimer(Duration(minutes: mins));
                              Navigator.pop(context);
                              AppAlert.show(context, 'Sleep timer set for $mins minutes', isSuccess: true);
                            },
                            child: Text(
                              '$mins m',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),

                  // End of Current Track Option
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    tileColor: const Color(0xFF16161C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    leading: const Icon(Icons.skip_next_rounded, color: Color(0xFF38BDF8)),
                    title: const Text('End of Current Song', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Stops playback as soon as the current track finishes', style: TextStyle(color: Colors.white54, fontSize: 11)),
                    onTap: () {
                      final currentTrack = widget.audioService.currentTrack;
                      final currentPos = widget.audioService.currentPosition;
                      final totalDuration = widget.audioService.currentDuration;
                      final remaining = totalDuration > currentPos
                          ? totalDuration - currentPos
                          : (currentTrack?.duration ?? const Duration(minutes: 3));

                      widget.audioService.setSleepTimer(remaining > Duration.zero ? remaining : const Duration(minutes: 3));
                      Navigator.pop(context);
                      AppAlert.show(context, 'Sleep timer set to end of track', isSuccess: true);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Custom Minutes Slider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'CUSTOM DURATION',
                        style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                      ),
                      Text(
                        '${_customMinutes.toInt()} minutes',
                        style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: const Color(0xFF38BDF8),
                      inactiveTrackColor: Colors.white12,
                      thumbColor: Colors.white,
                      overlayColor: const Color(0xFF38BDF8).withValues(alpha: 0.2),
                    ),
                    child: Slider(
                      value: _customMinutes,
                      min: 5,
                      max: 120,
                      divisions: 23,
                      onChanged: (val) => setState(() => _customMinutes = val),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF38BDF8),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        widget.audioService.setSleepTimer(Duration(minutes: _customMinutes.toInt()));
                        Navigator.pop(context);
                        AppAlert.show(context, 'Sleep timer set for ${_customMinutes.toInt()} minutes', isSuccess: true);
                      },
                      child: Text(
                        'Start Timer (${_customMinutes.toInt()} min)',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
