class Bookmark {
  final String id;
  final String trackId;
  final String trackTitle;
  final int positionSeconds;
  final DateTime createdAt;
  final String? note;

  const Bookmark({
    required this.id,
    required this.trackId,
    required this.trackTitle,
    required this.positionSeconds,
    required this.createdAt,
    this.note,
  });

  String get formattedPosition {
    final minutes = positionSeconds ~/ 60;
    final seconds = positionSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'trackId': trackId,
        'trackTitle': trackTitle,
        'positionSeconds': positionSeconds,
        'createdAt': createdAt.toIso8601String(),
        'note': note,
      };

  factory Bookmark.fromJson(Map<String, dynamic> json) => Bookmark(
        id: json['id'],
        trackId: json['trackId'],
        trackTitle: json['trackTitle'],
        positionSeconds: json['positionSeconds'],
        createdAt: DateTime.parse(json['createdAt']),
        note: json['note'],
      );
}