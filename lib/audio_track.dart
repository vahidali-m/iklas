class AudioTrack {
  final String id;
  final String title;
  final String titleAr; // Arabic title
  final String description;
  final String language; // 'tamil', 'english', 'urdu'
  final String audioPath;
  final String imagePath;
  final String category;
  final String era; // e.g., "Early Islam", "Caliphate", "Ottoman"

  const AudioTrack({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.description,
    required this.language,
    required this.audioPath,
    required this.imagePath,
    required this.category,
    required this.era,
  });

 

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'titleAr': titleAr,
        'description': description,
        'language': language,
        'audioPath': audioPath,
        'imagePath': imagePath,
        'category': category,
        'era': era,
      };

  factory AudioTrack.fromJson(Map<String, dynamic> json) => AudioTrack(
        id: json['id'],
        title: json['title'],
        titleAr: json['titleAr'],
        description: json['description'],
        language: json['language'],
        audioPath: json['audioPath'],
        imagePath: json['imagePath'],
        category: json['category'],
        era: json['era'],
      );
}