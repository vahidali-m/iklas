class HistoryEntry {
  final String trackId;
  final String trackTitle;
  final String trackLanguage;
  final String trackImagePath;
  final DateTime listenedAt;
  final int listenedSeconds;

  const HistoryEntry({
    required this.trackId,
    required this.trackTitle,
    required this.trackLanguage,
    required this.trackImagePath,
    required this.listenedAt,
    required this.listenedSeconds,
  });

  Map<String, dynamic> toJson() => {
        'trackId': trackId,
        'trackTitle': trackTitle,
        'trackLanguage': trackLanguage,
        'trackImagePath': trackImagePath,
        'listenedAt': listenedAt.toIso8601String(),
        'listenedSeconds': listenedSeconds,
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        trackId: json['trackId'],
        trackTitle: json['trackTitle'],
        trackLanguage: json['trackLanguage'],
        trackImagePath: json['trackImagePath'],
        listenedAt: DateTime.parse(json['listenedAt']),
        listenedSeconds: json['listenedSeconds'],
      );
}