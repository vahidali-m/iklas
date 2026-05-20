import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../audio_track.dart';
import '../bookmark.dart';
import '../history_entry.dart';

class AudioPlayerProvider extends ChangeNotifier {
  AudioPlayer? _player;
  AudioTrack? _currentTrack;
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _speed = 1.0;
  List<Bookmark> _bookmarks = [];
  List<HistoryEntry> _history = [];
  String _selectedLanguage = 'english';

  AudioPlayer? get player => _player;
  AudioTrack? get currentTrack => _currentTrack;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  Duration get position => _position;
  Duration get duration => _duration;
  double get speed => _speed;
  List<Bookmark> get bookmarks => _bookmarks;
  List<HistoryEntry> get history => _history;
  String get selectedLanguage => _selectedLanguage;

  double get progress {
    if (_duration.inSeconds == 0) return 0;
    return _position.inSeconds / _duration.inSeconds;
  }

  bool isBookmarked(String trackId) =>
      _bookmarks.any((b) => b.trackId == trackId);

  List<Bookmark> bookmarksForTrack(String trackId) =>
      _bookmarks.where((b) => b.trackId == trackId).toList();

  Future<void> init() async {
    await _loadBookmarks();
    await _loadHistory();
    await _loadPreferences();
  }

  Future<void> setLanguage(String language) async {
    _selectedLanguage = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_language', language);
    notifyListeners();
  }

Future<void> playTrack(AudioTrack track) async {
  try {
    _isLoading = true;
    _isPlaying = false;
    _position = Duration.zero;
    _duration = Duration.zero;
    notifyListeners();

    await _player?.stop();
    await _player?.dispose();
    _player = null;

    _player = AudioPlayer();
    _currentTrack = track;

    // ── Single source of truth: stream drives ALL state ──
    _player!.playerStateStream.listen((state) {
      _isPlaying = state.playing;

      // Clear loading once buffering is done
      if (state.processingState == ProcessingState.ready ||
          state.processingState == ProcessingState.completed) {
        _isLoading = false;
      }

      if (state.processingState == ProcessingState.completed) {
        _isPlaying = false;
        _position = Duration.zero;
      }

      notifyListeners();
    });

    _player!.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    });

    _player!.durationStream.listen((dur) {
      if (dur != null && dur > Duration.zero) {
        _duration = dur;
        notifyListeners();
      }
    });

    final audioSource = AudioSource.asset(
      track.audioPath,
      tag: MediaItem(
        id: track.id,
        title: track.title,
        artist: 'Noor Al-Tarikh',
        album: track.category,
        artUri: Uri.parse('asset:///${track.imagePath}'),
      ),
    );

    await _player!.setAudioSource(audioSource);
    await _player!.setSpeed(_speed);

    final loadedDuration = _player!.duration;
    if (loadedDuration != null && loadedDuration > Duration.zero) {
      _duration = loadedDuration;
    }

    // ── Do NOT manually set _isPlaying or _isLoading here ──
    // The playerStateStream listener handles everything.
    await _player!.play();

    await _addToHistory(track);
  } catch (e) {
    _isLoading = false;
    _isPlaying = false;
    debugPrint('Error playing track: $e');
    notifyListeners();
  }
}

  Future<void> togglePlayPause() async {
    if (_player == null) return;
    if (_isPlaying) {
      await _player!.pause();
    } else {
      await _player!.play();
    }
  }

  Future<void> seekTo(Duration position) async {
    await _player?.seek(position);
  }

  Future<void> seekBySeconds(int seconds) async {
    if (_player == null) return;
    final newPos = _position + Duration(seconds: seconds);
    final clampedPos = newPos.isNegative
        ? Duration.zero
        : (newPos > _duration ? _duration : newPos);
    await _player!.seek(clampedPos);
  }

  Future<void> setSpeed(double speed) async {
    _speed = speed;
    await _player?.setSpeed(speed);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('playback_speed', speed);
    notifyListeners();
  }

  // ── Bookmarks ──────────────────────────────────────────────────

  Future<void> addBookmark({String? note}) async {
    if (_currentTrack == null) return;
    final bookmark = Bookmark(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      trackId: _currentTrack!.id,
      trackTitle: _currentTrack!.title,
      positionSeconds: _position.inSeconds,
      createdAt: DateTime.now(),
      note: note,
    );
    _bookmarks.insert(0, bookmark);
    await _saveBookmarks();
    notifyListeners();
  }

  Future<void> removeBookmark(String bookmarkId) async {
    _bookmarks.removeWhere((b) => b.id == bookmarkId);
    await _saveBookmarks();
    notifyListeners();
  }

  Future<void> jumpToBookmark(Bookmark bookmark, AudioTrack track) async {
    if (_currentTrack?.id != bookmark.trackId) {
      await playTrack(track);
      await Future.delayed(const Duration(milliseconds: 800));
    }
    await seekTo(Duration(seconds: bookmark.positionSeconds));
  }

  // ── History ────────────────────────────────────────────────────

  Future<void> _addToHistory(AudioTrack track) async {
    _history.removeWhere((h) => h.trackId == track.id);

    final entry = HistoryEntry(
      trackId: track.id,
      trackTitle: track.title,
      trackLanguage: track.language,
      trackImagePath: track.imagePath,
      listenedAt: DateTime.now(),
      listenedSeconds: 0,
    );

    _history.insert(0, entry);

    if (_history.length > 50) {
      _history = _history.sublist(0, 50);
    }

    await _saveHistory();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _history.clear();
    await _saveHistory();
    notifyListeners();
  }

  // ── Persistence ────────────────────────────────────────────────

  Future<void> _saveBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final json = _bookmarks.map((b) => b.toJson()).toList();
    await prefs.setString('bookmarks', jsonEncode(json));
  }

  Future<void> _loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('bookmarks');
    if (raw != null) {
      final list = jsonDecode(raw) as List;
      _bookmarks = list.map((e) => Bookmark.fromJson(e)).toList();
    }
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final json = _history.map((h) => h.toJson()).toList();
    await prefs.setString('history', jsonEncode(json));
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('history');
    if (raw != null) {
      final list = jsonDecode(raw) as List;
      _history = list.map((e) => HistoryEntry.fromJson(e)).toList();
    }
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _speed = prefs.getDouble('playback_speed') ?? 1.0;
    _selectedLanguage = prefs.getString('selected_language') ?? 'english';
    notifyListeners();
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }
}