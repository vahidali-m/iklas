import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../audio_player_provider.dart';
import '../app_theme.dart';
import '../audio_data.dart';
import '../audio_track.dart';
import 'languagechip.dart';
import 'playerscreen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedCategory;
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AudioPlayerProvider>();
    final lang = provider.selectedLanguage;
    final tracks = AudioData.getByLanguage(lang);
    final categories = AudioData.getCategories(lang);

    var filtered = _selectedCategory == null
        ? tracks
        : tracks.where((t) => t.category == _selectedCategory).toList();

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered
          .where((t) =>
              t.title.toLowerCase().contains(q) ||
              t.titleAr.contains(q) ||
              t.description.toLowerCase().contains(q))
          .toList();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF070A14),
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 200,
            backgroundColor: const Color(0xFF070A14),
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _buildHeader(lang),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  _showSearch ? Icons.close_rounded : Icons.search_rounded,
                  color: Colors.white70,
                ),
                onPressed: () {
                  setState(() {
                    _showSearch = !_showSearch;
                    if (!_showSearch) {
                      _searchQuery = '';
                      _searchCtrl.clear();
                    }
                  });
                },
              ),
              const SizedBox(width: 8),
            ],
          ),

          // ── Search bar ───────────────────────────────────────
          if (_showSearch)
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: TextField(
                      controller: _searchCtrl,
                      autofocus: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search episodes…',
                        hintStyle: TextStyle(color: Colors.white38),
                        prefixIcon:
                            const Icon(Icons.search_rounded, color: Colors.white38),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.07),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onChanged: (v) => setState(() => _searchQuery = v),
                    ),
                  ),
                ),
              ),
            ),

          // ── Language selector ────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel('LANGUAGE'),
                  const SizedBox(height: 10),
                  Row(
                    children: ['english', 'tamil', 'urdu']
                        .map((l) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: LanguageChip(
                                language: l,
                                isSelected: lang == l,
                                onTap: () {
                                  setState(() => _selectedCategory = null);
                                  provider.setLanguage(l);
                                },
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),

          // ── Category chips ───────────────────────────────────
          if (categories.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel('CATEGORY'),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _categoryChip(context, 'All', null, lang),
                          ...categories
                              .map((c) => _categoryChip(context, c, c, lang)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── Featured top track ───────────────────────────────
          if (filtered.isNotEmpty && _searchQuery.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel('FEATURED'),
                    const SizedBox(height: 12),
                    _FeaturedCard(
                      track: filtered.first,
                      isPlaying: provider.currentTrack?.id ==
                              filtered.first.id &&
                          provider.isPlaying,
                      isCurrent:
                          provider.currentTrack?.id == filtered.first.id,
                      onTap: () => _openPlayer(context, provider, filtered.first),
                    ),
                  ],
                ),
              ),
            ),

          // ── Episodes header ──────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: Row(
                children: [
                  _sectionLabel('EPISODES'),
                  const SizedBox(width: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.golden.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${filtered.length}',
                      style: const TextStyle(
                        color: AppTheme.golden,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Track list ───────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 140),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final startIndex = _searchQuery.isEmpty ? 1 : 0;
                  final track = filtered[index + startIndex];
                  final isPlaying = provider.currentTrack?.id == track.id &&
                      provider.isPlaying;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ModernTrackCard(
                      track: track,
                      isPlaying: isPlaying,
                      isCurrent: provider.currentTrack?.id == track.id,
                      onTap: () => _openPlayer(context, provider, track),
                    ),
                  );
                },
                childCount: _searchQuery.isEmpty
                    ? (filtered.length > 1 ? filtered.length - 1 : 0)
                    : filtered.length,
              ),
            ),
          ),
        ],
      ),

      // ── Mini player ──────────────────────────────────────────
      bottomNavigationBar: provider.currentTrack != null
          ? _MiniPlayer(provider: provider)
          : null,
    );
  }

  void _openPlayer(
      BuildContext context, AudioPlayerProvider provider, AudioTrack track) {
    provider.playTrack(track);
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => PlayerScreen(track: track),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
                parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 380),
      ),
    );
  }

  Widget _buildHeader(String lang) {
    final color = AppTheme.languageColor(lang);
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0C1022), Color(0xFF070A14)],
        ),
      ),
      child: Stack(
        children: [
          // Geometric decoration
          Positioned(
            top: -40,
            right: -30,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.golden.withOpacity(0.06),
                  width: 40,
                ),
              ),
            ),
          ),
          Positioned(
            top: 30,
            right: 60,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: color.withOpacity(0.08),
                  width: 16,
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding:
                const EdgeInsets.only(left: 20, top: 70, right: 20, bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Container(
                      width: 3,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppTheme.golden,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'نور التاريخ',
                          style: GoogleFonts.amiri(
                            fontSize: 18,
                            color: AppTheme.golden,
                          ),
                        ),
                        Text(
                          'Noor Al-Tarikh',
                          style: GoogleFonts.cormorantGaramond(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Islamic History · Audio Series',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.nunito(
        fontSize: 10,
        color: AppTheme.textMuted,
        letterSpacing: 2.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _categoryChip(
      BuildContext context, String label, String? value, String lang) {
    final isSelected = _selectedCategory == value;
    final color = AppTheme.languageColor(lang);

    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.18) : const Color(0xFF111527),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color.withOpacity(0.6) : Colors.white10,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? color : AppTheme.textSecondary,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// ── Featured Card ────────────────────────────────────────────────────────────

class _FeaturedCard extends StatelessWidget {
  final AudioTrack track;
  final bool isPlaying;
  final bool isCurrent;
  final VoidCallback onTap;

  const _FeaturedCard({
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Background image
            SizedBox(
              height: 180,
              width: double.infinity,
              child: Image.asset(
                track.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF111527),
                ),
              ),
            ),
            // Gradient overlay
            Container(
              height: 180,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.85),
                  ],
                ),
              ),
            ),
            // Content
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: color.withOpacity(0.4), width: 1),
                            ),
                            child: Text(
                              track.category,
                              style: TextStyle(
                                  color: color,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            track.title,
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            track.titleAr,
                            style: GoogleFonts.amiri(
                              fontSize: 13,
                              color: AppTheme.golden.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color.withOpacity(0.9),
                        boxShadow: [
                          BoxShadow(
                              color: color.withOpacity(0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Playing indicator
            if (isCurrent)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.equalizer_rounded,
                          color: color, size: 12),
                      const SizedBox(width: 4),
                      Text('PLAYING',
                          style: TextStyle(
                              color: color,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Modern Track Card ────────────────────────────────────────────────────────

class _ModernTrackCard extends StatelessWidget {
  final AudioTrack track;
  final bool isPlaying;
  final bool isCurrent;
  final VoidCallback onTap;

  const _ModernTrackCard({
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
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isCurrent
              ? color.withOpacity(0.07)
              : const Color(0xFF0E1220),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrent ? color.withOpacity(0.35) : Colors.white.withOpacity(0.06),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  Image.asset(
                    track.imagePath,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 60,
                      height: 60,
                      color: const Color(0xFF1A1F35),
                      child: Icon(Icons.music_note,
                          color: AppTheme.golden, size: 24),
                    ),
                  ),
                  if (isPlaying)
                    Container(
                      width: 60,
                      height: 60,
                      color: Colors.black54,
                      child: Icon(Icons.equalizer_rounded,
                          color: color, size: 24),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.titleAr,
                    style: GoogleFonts.amiri(
                      fontSize: 12,
                      color: AppTheme.golden.withOpacity(0.75),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    track.title,
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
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
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          track.category,
                          style: TextStyle(
                            color: color,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        track.era,
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Play icon
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCurrent
                    ? color.withOpacity(0.2)
                    : Colors.white.withOpacity(0.06),
              ),
              child: Icon(
                isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: isCurrent ? color : Colors.white54,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Mini Player ──────────────────────────────────────────────────────────────

class _MiniPlayer extends StatelessWidget {
  final AudioPlayerProvider provider;
  const _MiniPlayer({required this.provider});

  @override
  Widget build(BuildContext context) {
    final track = provider.currentTrack!;
    final color = AppTheme.languageColor(track.language);
    final progress = provider.duration.inSeconds > 0
        ? provider.position.inSeconds / provider.duration.inSeconds
        : 0.0;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, animation, __) => PlayerScreen(track: track),
          transitionsBuilder: (_, animation, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 380),
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            color: const Color(0xFF0E1220).withOpacity(0.96),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Progress line
                LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 2,
                ),
                Padding(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 10,
                    bottom: 10 + MediaQuery.of(context).padding.bottom,
                  ),
                  child: Row(
                    children: [
                      // Thumbnail
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          track.imagePath,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 44,
                            height: 44,
                            color: const Color(0xFF1A1F35),
                            child: Icon(Icons.music_note,
                                color: AppTheme.golden, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              track.title,
                              style: GoogleFonts.cormorantGaramond(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              track.titleAr,
                              style: GoogleFonts.amiri(
                                fontSize: 11,
                                color: AppTheme.golden.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Controls
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.replay_10_rounded,
                                color: Colors.white60, size: 22),
                            onPressed: () => provider.seekBySeconds(-15),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                                minWidth: 36, minHeight: 36),
                          ),
                          GestureDetector(
                            onTap: provider.togglePlayPause,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: color,
                              ),
                              child: provider.isLoading
                                  ? const Center(
                                      child: SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    )
                                  : Icon(
                                      provider.isPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.forward_10_rounded,
                                color: Colors.white60, size: 22),
                            onPressed: () => provider.seekBySeconds(15),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                                minWidth: 36, minHeight: 36),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}