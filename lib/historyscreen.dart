import 'package:flutter/material.dart';
import 'package:noor_al_tarikh/app_theme.dart';
import 'package:noor_al_tarikh/audio_data.dart';
import 'package:noor_al_tarikh/audio_player_provider.dart';
import 'package:noor_al_tarikh/playerscreen.dart';
import 'package:provider/provider.dart';


class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AudioPlayerProvider>();
    final history = provider.history;

    return Scaffold(
      backgroundColor: AppTheme.deepNight,
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: AppTheme.midnightBlue,
        actions: [
          if (history.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context, provider),
              child: const Text('Clear',
                  style: TextStyle(color: AppTheme.golden)),
            ),
        ],
      ),
      body: history.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded,
                      size: 64, color: AppTheme.textMuted),
                  SizedBox(height: 16),
                  Text(
                    'No listening history',
                    style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tracks you listen to will appear here.',
                    style:
                        TextStyle(color: AppTheme.textMuted, fontSize: 13),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final entry = history[index];
                final color = AppTheme.languageColor(entry.trackLanguage);
                final track = AudioData.tracks
                    .where((t) => t.id == entry.trackId)
                    .firstOrNull;

                return GestureDetector(
                  onTap: track == null
                      ? null
                      : () {
                          provider.playTrack(track);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => PlayerScreen(track: track)),
                          );
                        },
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: AppTheme.divider, width: 1),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          entry.trackImagePath,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 48,
                            height: 48,
                            color: AppTheme.cardMid,
                            child: const Icon(Icons.music_note,
                                color: AppTheme.golden),
                          ),
                        ),
                      ),
                      title: Text(
                        entry.trackTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              AppTheme.languageLabel(entry.trackLanguage),
                              style: TextStyle(
                                  color: color,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _timeAgo(entry.listenedAt),
                            style: const TextStyle(
                                color: AppTheme.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                      trailing: const Icon(
                          Icons.play_circle_outline_rounded,
                          color: AppTheme.textMuted),
                    ),
                  ),
                );
              },
            ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  Future<void> _confirmClear(
      BuildContext context, AudioPlayerProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardMid,
        title: const Text('Clear History',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('Remove all listening history?',
            style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear',
                style: TextStyle(color: AppTheme.golden)),
          ),
        ],
      ),
    );
    if (confirmed == true) provider.clearHistory();
  }
}