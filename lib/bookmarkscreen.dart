import 'package:flutter/material.dart';
import 'package:noor_al_tarikh/app_theme.dart';
import 'package:noor_al_tarikh/audio_data.dart';
import 'package:noor_al_tarikh/audio_player_provider.dart';
import 'package:noor_al_tarikh/playerscreen.dart';
import 'package:provider/provider.dart';


class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AudioPlayerProvider>();
    final bookmarks = provider.bookmarks;

    return Scaffold(
      backgroundColor: AppTheme.deepNight,
      appBar: AppBar(
        title: const Text('Bookmarks'),
        backgroundColor: AppTheme.midnightBlue,
      ),
      body: bookmarks.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bookmark_border_rounded,
                      size: 64, color: AppTheme.textMuted),
                  SizedBox(height: 16),
                  Text(
                    'No bookmarks yet',
                    style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap the bookmark icon while listening\nto save a moment.',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(color: AppTheme.textMuted, fontSize: 13),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: bookmarks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final bm = bookmarks[index];
                final track = AudioData.tracks
                    .where((t) => t.id == bm.trackId)
                    .firstOrNull;

                return Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: AppTheme.divider, width: 1),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    leading: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppTheme.golden.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.bookmark_rounded,
                          color: AppTheme.golden, size: 22),
                    ),
                    title: Text(
                      bm.trackTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      'at ${bm.formattedPosition}${bm.note != null ? ' · ${bm.note}' : ''}',
                      style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (track != null)
                          IconButton(
                            icon: const Icon(Icons.play_circle_outline_rounded,
                                color: AppTheme.golden),
                            onPressed: () {
                              provider.jumpToBookmark(bm, track);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        PlayerScreen(track: track)),
                              );
                            },
                          ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded,
                              color: AppTheme.textMuted),
                          onPressed: () => provider.removeBookmark(bm.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}