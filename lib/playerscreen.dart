import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../audio_player_provider.dart';
import '../audio_track.dart';
import '../app_theme.dart';

class PlayerScreen extends StatefulWidget {
  final AudioTrack track;
  const PlayerScreen({super.key, required this.track});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _entryController;
  late Animation<double> _entryAnim;

  @override
  void initState() {
    super.initState();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _entryAnim = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOutCubic,
    );
    _entryController.forward();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AudioPlayerProvider>();
    final isPlaying = provider.currentTrack?.id == widget.track.id &&
        provider.isPlaying;
    final isCurrent = provider.currentTrack?.id == widget.track.id;
    final isLoading = provider.isLoading && isCurrent;
    final position = isCurrent ? provider.position : Duration.zero;
    final duration = isCurrent ? provider.duration : Duration.zero;
    final progress =
        duration.inSeconds > 0 ? position.inSeconds / duration.inSeconds : 0.0;
    final color = AppTheme.languageColor(widget.track.language);

    return Scaffold(
      backgroundColor: AppTheme.deepNight,
      body: Stack(
        children: [
          // ── Full blurred background ──
          Positioned.fill(
            child: Image.asset(
              widget.track.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(color: AppTheme.deepNight),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.deepNight.withOpacity(0.6),
                      AppTheme.deepNight.withOpacity(0.88),
                      AppTheme.deepNight,
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
          ),

          // ── Subtle color glow from language ──
          Positioned(
            top: -120,
            right: -100,
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  color.withOpacity(0.12),
                  Colors.transparent,
                ]),
              ),
            ),
          ),

          // ── Main content ──
          FadeTransition(
            opacity: _entryAnim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(_entryAnim),
              child: SafeArea(
                child: Column(
                  children: [
                    // ── Top bar ──
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _iconBtn(
                            Icons.keyboard_arrow_down_rounded,
                            onTap: () => Navigator.pop(context),
                          ),
                          // Era pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 5),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: color.withOpacity(0.25), width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppTheme.languageFlag(widget.track.language),
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  widget.track.era,
                                  style: GoogleFonts.nunito(
                                    fontSize: 11,
                                    color: color,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _iconBtn(
                            provider.isBookmarked(widget.track.id)
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: provider.isBookmarked(widget.track.id)
                                ? AppTheme.golden
                                : null,
                            onTap: () {
                              if (provider.isBookmarked(widget.track.id)) {
                                final bm = provider
                                    .bookmarksForTrack(widget.track.id)
                                    .first;
                                provider.removeBookmark(bm.id);
                              } else {
                                provider.addBookmark();
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── Artwork — square card style ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(0.25),
                                blurRadius: 40,
                                offset: const Offset(0, 16),
                              ),
                              BoxShadow(
                                color: Colors.black.withOpacity(0.45),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  widget.track.imagePath,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: AppTheme.cardDark,
                                    child: Icon(Icons.music_note,
                                        color: AppTheme.golden, size: 64),
                                  ),
                                ),
                                // Overlay gradient
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withOpacity(0.35),
                                      ],
                                    ),
                                  ),
                                ),
                                // Waveform animation when playing
                                if (isPlaying)
                                  Positioned(
                                    bottom: 14,
                                    left: 0,
                                    right: 0,
                                    child: AnimatedBuilder(
                                      animation: _waveController,
                                      builder: (_, __) => _WaveBars(
                                        color: color,
                                        progress: _waveController.value,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── Track info ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        children: [
                          // Arabic title
                          Text(
                            widget.track.titleAr,
                            style: GoogleFonts.amiri(
                              fontSize: 15,
                              color: AppTheme.golden.withOpacity(0.75),
                              letterSpacing: 0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          // Main title
                          Text(
                            widget.track.title,
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                              height: 1.1,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 10),
                          // Category + language row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _pill(widget.track.category, color),
                              const SizedBox(width: 8),
                              _pill(
                                  AppTheme.languageLabel(widget.track.language),
                                  AppTheme.textMuted,
                                  filled: false),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── Seeker ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        children: [
                          // Custom track
                          GestureDetector(
                            onHorizontalDragUpdate: (d) {
                              if (duration.inSeconds > 0) {
                                final box = context.findRenderObject()
                                    as RenderBox?;
                                if (box != null) {
                                  final width = box.size.width - 56;
                                  final delta = d.delta.dx / width;
                                  final newProgress =
                                      (progress + delta).clamp(0.0, 1.0);
                                  provider.seekTo(Duration(
                                      seconds: (newProgress *
                                              duration.inSeconds)
                                          .round()));
                                }
                              }
                            },
                            child: SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 3.5,
                                thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 6),
                                overlayShape: const RoundSliderOverlayShape(
                                    overlayRadius: 14),
                                activeTrackColor: color,
                                inactiveTrackColor:
                                    Colors.white.withOpacity(0.08),
                                thumbColor: Colors.white,
                                overlayColor: color.withOpacity(0.15),
                              ),
                              child: Slider(
                                value: progress.clamp(0.0, 1.0),
                                onChanged: (v) {
                                  if (duration.inSeconds > 0) {
                                    provider.seekTo(Duration(
                                        seconds:
                                            (v * duration.inSeconds).round()));
                                  }
                                },
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_formatDuration(position),
                                    style: _timeStyle()),
                                Text(_formatDuration(duration),
                                    style: _timeStyle()),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Controls row ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Speed
                          _speedBtn(provider, color),

                          // Rewind
                          _circleBtn(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.replay_rounded,
                                    color: Colors.white70, size: 22),
                                Text('15',
                                    style: GoogleFonts.nunito(
                                        fontSize: 8,
                                        color: Colors.white54,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                            onTap: () => provider.seekBySeconds(-15),
                            size: 52,
                          ),

                          // ── Play / Pause ──
                          GestureDetector(
                            onTap: () {
                              if (isCurrent) {
                                provider.togglePlayPause();
                              } else {
                                provider.playTrack(widget.track);
                              }
                            },
                            child: Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: color,
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withOpacity(0.45),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: isLoading
                                  ? const Center(
                                      child: SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    )
                                  : Icon(
                                      isPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 36,
                                    ),
                            ),
                          ),

                          // Forward
                          _circleBtn(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.forward_rounded,
                                    color: Colors.white70, size: 22),
                                Text('15',
                                    style: GoogleFonts.nunito(
                                        fontSize: 8,
                                        color: Colors.white54,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                            onTap: () => provider.seekBySeconds(15),
                            size: 52,
                          ),

                          // Info
                          _circleBtn(
                            child: Icon(Icons.menu_book_rounded,
                                color: Colors.white70, size: 22),
                            onTap: () => _showDescription(context, color),
                            size: 52,
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // ── Bottom safe padding ──
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _timeStyle() => GoogleFonts.nunito(
        fontSize: 11,
        color: AppTheme.textMuted,
        fontWeight: FontWeight.w600,
      );

  Widget _pill(String label, Color color, {bool filled = true}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: filled ? color.withOpacity(0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: filled ? color.withOpacity(0.3) : color.withOpacity(0.2),
            width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, {VoidCallback? onTap, Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: Colors.white.withOpacity(0.1), width: 0.5),
        ),
        child: Icon(icon,
            color: color ?? Colors.white.withOpacity(0.75), size: 20),
      ),
    );
  }

  Widget _circleBtn(
      {required Widget child,
      required VoidCallback onTap,
      double size = 48}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.07),
          border:
              Border.all(color: Colors.white.withOpacity(0.08), width: 0.5),
        ),
        child: child,
      ),
    );
  }

  Widget _speedBtn(AudioPlayerProvider provider, Color color) {
    final isActive = provider.speed != 1.0;
    return GestureDetector(
      onTap: () {
        const speeds = [0.75, 1.0, 1.25, 1.5, 2.0];
        final idx = speeds.indexOf(provider.speed);
        final next = speeds[(idx + 1) % speeds.length];
        provider.setSpeed(next);
      },
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive
              ? color.withOpacity(0.15)
              : Colors.white.withOpacity(0.07),
          border: Border.all(
            color: isActive ? color.withOpacity(0.4) : Colors.white.withOpacity(0.08),
            width: isActive ? 1 : 0.5,
          ),
        ),
        child: Center(
          child: Text(
            '${provider.speed}×',
            style: GoogleFonts.nunito(
              fontSize: 12,
              color: isActive ? color : Colors.white70,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  void _showDescription(BuildContext context, Color color) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(24),
          border:
              Border.all(color: Colors.white.withOpacity(0.08), width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 32,
                height: 3,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                    width: 3,
                    height: 24,
                    decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.track.title,
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              widget.track.description,
              style: GoogleFonts.nunito(
                fontSize: 14,
                color: AppTheme.textSecondary,
                height: 1.65,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ── Waveform bars widget ──────────────────────────────────────────
class _WaveBars extends StatelessWidget {
  final Color color;
  final double progress;
  const _WaveBars({required this.color, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(18, (i) {
        final phase = (progress * 6.28) + (i * 0.4);
        final height = 4 + (14 * ((1 + _sin(phase)) / 2));
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 3,
          height: height,
          decoration: BoxDecoration(
            color: color.withOpacity(0.75),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }

  double _sin(double x) {
    // Simple sine approximation
    x = x % (2 * 3.14159);
    if (x < 0) x += 2 * 3.14159;
    return x < 3.14159
        ? 4 * x * (3.14159 - x) / (3.14159 * 3.14159)
        : -4 * (x - 3.14159) * (x - 2 * 3.14159) / (3.14159 * 3.14159);
  }
}