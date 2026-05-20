import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noor_al_tarikh/playerscreen.dart';
import 'package:provider/provider.dart';
import '../audio_player_provider.dart';
import '../app_theme.dart';

/// Drop this widget ONCE in your main scaffold — typically just above the
/// BottomNavigationBar, never inside a nested scaffold.
///
/// Example in your root Scaffold:
///
///   bottomNavigationBar: Column(
///     mainAxisSize: MainAxisSize.min,
///     children: [
///       const MiniPlayer(),           // <-- here
///       BottomNavigationBar(...),
///     ],
///   ),
///
/// Do NOT place it anywhere else to avoid duplicates.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AudioPlayerProvider>();
    final track = provider.currentTrack;

    // Return nothing when no track is loaded
    if (track == null) return const SizedBox.shrink();

    final color = AppTheme.languageColor(track.language);
    final isPlaying = provider.isPlaying;
    final isLoading = provider.isLoading;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => PlayerScreen(track: track),
          transitionsBuilder: (_, anim, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 350),
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: AppTheme.cardDark.withOpacity(0.96),
              border: Border(
                top: BorderSide(color: color.withOpacity(0.2), width: 1),
              ),
            ),
            child: Column(
              children: [
                // ── Thin color progress line at top ──
                LinearProgressIndicator(
                  value: provider.progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    color.withOpacity(0.7),
                  ),
                  minHeight: 2,
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        // ── Thumbnail ──
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  track.imagePath,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: AppTheme.cardMid,
                                    child: const Icon(Icons.music_note,
                                        color: AppTheme.golden, size: 20),
                                  ),
                                ),
                                if (isPlaying)
                                  Container(
                                    color: Colors.black38,
                                    child: Icon(Icons.equalizer_rounded,
                                        color: color, size: 20),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // ── Title & subtitle ──
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                track.title,
                                style: GoogleFonts.nunito(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                track.era,
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  color: color.withOpacity(0.8),
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),

                        // ── Rewind 15s ──
                        _miniBtn(
                          icon: Icons.replay_10_rounded,
                          onTap: () => provider.seekBySeconds(-15),
                        ),

                        const SizedBox(width: 4),

                        // ── Play / Pause / Loading ──
                        GestureDetector(
                          onTap: provider.togglePlayPause,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color.withOpacity(0.15),
                              border: Border.all(
                                  color: color.withOpacity(0.4), width: 1),
                            ),
                            child: isLoading
                                ? Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: CircularProgressIndicator(
                                      color: color,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    color: color,
                                    size: 22,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(icon, color: Colors.white54, size: 20),
      ),
    );
  }
}