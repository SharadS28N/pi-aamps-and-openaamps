import 'package:flutter/material.dart';
import '../services/audio_player_service.dart';
import 'app_alert.dart';

/// Bottom sheet for managing the active music playback queue, reordering, and clearing.
class QueueManagerSheet extends StatelessWidget {
  final AudioPlayerService audioService;

  const QueueManagerSheet({
    super.key,
    required this.audioService,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: audioService,
      builder: (context, _) {
        final queue = audioService.queue;
        final currentTrack = audioService.currentTrack;
        final currentIndex = audioService.queueIndex;

        return Container(
          height: MediaQuery.of(context).size.height * 0.72,
          decoration: const BoxDecoration(
            color: Color(0xFF0F0F12),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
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
                const SizedBox(height: 14),

                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Playing Queue',
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${queue.length} tracks in queue',
                            style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 12),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (queue.isNotEmpty)
                            TextButton.icon(
                              style: TextButton.styleFrom(foregroundColor: const Color(0xFFEF4444)),
                              icon: const Icon(Icons.clear_all_rounded, size: 18),
                              label: const Text('Clear Queue', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              onPressed: () {
                                audioService.clearQueue();
                                AppAlert.show(context, 'Queue cleared');
                              },
                            ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.close_rounded, color: Colors.white70),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Now Playing Pinned Card
                if (currentTrack != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1DB954).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF1DB954).withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              currentTrack.artworkUrl,
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(width: 44, height: 44, color: Colors.white12),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: const [
                                    Icon(Icons.equalizer_rounded, color: Color(0xFF1DB954), size: 14),
                                    SizedBox(width: 4),
                                    Text(
                                      'NOW PLAYING',
                                      style: TextStyle(
                                        color: Color(0xFF1DB954),
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  currentTrack.title,
                                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  currentTrack.artist,
                                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'UP NEXT',
                        style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.8),
                      ),
                      Text(
                        'Drag to reorder • Swipe to remove',
                        style: TextStyle(color: Colors.white38, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Reorderable Queue List
                Expanded(
                  child: queue.isEmpty
                      ? const Center(
                          child: Text(
                            'Queue is empty.\nPlay a track or album to populate.',
                            style: TextStyle(color: Colors.white38, fontSize: 13, height: 1.4),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ReorderableListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          itemCount: queue.length,
                          onReorderItem: (oldIdx, newIdx) => audioService.reorderQueue(oldIdx, newIdx),
                          itemBuilder: (context, index) {
                            final track = queue[index];
                            final isCurrent = index == currentIndex;

                            return Dismissible(
                              key: ValueKey('queue_${track.id}_$index'),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF4444),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                              ),
                              onDismissed: (_) {
                                audioService.removeFromQueue(index);
                                AppAlert.show(context, 'Removed from queue');
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                decoration: BoxDecoration(
                                  color: isCurrent ? const Color(0xFF1DB954).withValues(alpha: 0.08) : const Color(0xFF16161C),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isCurrent ? const Color(0xFF1DB954).withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.05),
                                  ),
                                ),
                                child: ListTile(
                                  dense: true,
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image.network(
                                      track.artworkUrl,
                                      width: 38,
                                      height: 38,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(width: 38, height: 38, color: Colors.white12),
                                    ),
                                  ),
                                  title: Text(
                                    track.title,
                                    style: TextStyle(
                                      color: isCurrent ? const Color(0xFF1DB954) : Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    track.artist,
                                    style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 10.5),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: const Icon(Icons.drag_handle_rounded, color: Colors.white38, size: 20),
                                  onTap: () {
                                    audioService.playTrack(track);
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
