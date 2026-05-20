import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noor_al_tarikh/app_theme.dart';
import 'package:noor_al_tarikh/audio_track.dart';


class TrackCard extends StatelessWidget {
  final AudioTrack track;
  final bool isPlaying;
  final bool isCurrent;
  final VoidCallback onTap;

  const TrackCard({
    super.key,
    required this.track,
    required this.isPlaying,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.languageColor(track.language);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isCurrent
              ? color.withOpacity(0.08)
              : AppTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrent ? color.withOpacity(0.4) : AppTheme.divider,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  children: [
                    Image.asset(
                      track.imagePath,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 64,
                        height: 64,
                        color: AppTheme.cardMid,
                        child: const Icon(Icons.music_note,
                            color: AppTheme.golden, size: 28),
                      ),
                    ),
                    if (isPlaying)
                      Container(
                        width: 64,
                        height: 64,
                        color: Colors.black45,
                        child: const Icon(Icons.equalizer_rounded,
                            color: AppTheme.golden, size: 28),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.titleAr,
                      style: GoogleFonts.amiri(
                        fontSize: 13,
                        color: AppTheme.golden.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      track.title,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            track.category,
                            style: TextStyle(
                                color: color,
                                fontSize: 10,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.schedule_rounded,
                            size: 12, color: AppTheme.textMuted),
                        const SizedBox(width: 3),
                       
                      ],
                    ),
                  ],
                ),
              ),

              // Play icon
              Icon(
                isPlaying
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_filled_rounded,
                color: isCurrent ? color : AppTheme.textMuted,
                size: 36,
              ),
            ],
          ),
        ),
      ),
    );
  }
}