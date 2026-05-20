import '../audio_track.dart';

class AudioData {
  static const List<AudioTrack> tracks = [
    // ─── ENGLISH TRACKS ───────────────────────────────────────────────
    AudioTrack(
      id: 'en_01',
      title: 'The Birth of Islam',
      titleAr: 'مولد الإسلام',
      description:
          'Explore the early life of Prophet Muhammad ﷺ, his first revelation in the Cave of Hira, and the dawn of Islam in 7th-century Arabia.',
      language: 'english',
      audioPath: 'assets/audio/english/beginingofislam.mp3',
      imagePath: 'assets/images/beginingofislam.jpeg',
      category: 'Prophetic Era',
      era: 'Early Islam',
    ),
    AudioTrack(
      id: 'en_02',
      title: 'The Hijra — Journey to Madinah',
      titleAr: 'الهجرة إلى المدينة',
      description:
          'The pivotal migration of the Prophet ﷺ and his companions from Mecca to Madinah, marking the start of the Islamic calendar.',
      language: 'english',
      audioPath: 'assets/audio/english/hijra_madinah.mp3',
      imagePath: 'assets/images/hijra_tp_madina.jpeg',
      category: 'Prophetic Era',
      era: 'Early Islam',
    ),
    AudioTrack(
      id: 'en_03',
      title: 'The Battle of Badr',
      titleAr: 'غزوة بدر',
      description:
          'A detailed account of Islam\'s first major military engagement — 313 believers facing a Quraishi army three times their size.',
      language: 'english',
      audioPath: 'assets/audio/english/badar_battel.mp3',
      imagePath: 'assets/images/battle_badr.jpeg',
      category: 'Battles',
      era: 'Early Islam',
    ),
    AudioTrack(
      id: 'en_04',
      title: 'Story of Ummar',
      titleAr: 'الخلفاء الراشدون',
      description:
          'The golden age of Abu Bakr, Umar, Uthman, and Ali — leadership, expansion, and the consolidation of the Muslim world.',
      language: 'english',
      audioPath: 'assets/audio/english/umar.mp3',
      imagePath: 'assets/images/umar_hs.jpeg',
      category: 'Caliphate',
      era: 'Rightly Guided Caliphs',
    ),
     AudioTrack(
      id: 'en_06',
      title: 'The Story of Ali Ibn Talib|The Forth Khalifa',
      titleAr: 'العصر الذهبي للإسلام',
      description:
          'The golden age of Abu Bakr, Umar, Uthman, and Ali — leadership, expansion, and the consolidation of the Muslim world.',
      language: 'english',
      audioPath: 'assets/audio/english/ali.mp3',
      imagePath: 'assets/images/ali.jpeg',
      category: 'Caliphate',
      era: 'Rightly Guided Caliphs',
    ),
 AudioTrack(
      id: 'en_06',
      title: 'The Story of Khalid Ibn Al Walid',
      titleAr: 'العصر الذهبي للإسلام',
      description:
          'The golden age of Abu Bakr, Umar, Uthman, and Ali — leadership, expansion, and the consolidation of the Muslim world.',
      language: 'english',
      audioPath: 'assets/audio/english/khalid.mp3',
      imagePath: 'assets/images/khalid.jpeg',
      category: 'Caliphate',
      era: 'Rightly Guided Caliphs',
    ),


    AudioTrack(
      id: 'en_07',
      title: 'The Story of Ali Ibn Talib| The Forth Khalifa',
      titleAr: 'العصر الذهبي للإسلام',
      description:
          'Science, medicine, mathematics, and philosophy flourished under the Abbasid Caliphate. Discover Islam\'s greatest intellectual era.',
      language: 'english',
      audioPath: 'assets/audio/english/ali.mp3',
      imagePath: 'assets/images/ali.jpeg',
      category: 'Civilization',
      era: 'Abbasid Era',
    ),

    // ─── TAMIL TRACKS ─────────────────────────────────────────────────
    AudioTrack(
      id: 'ta_01',
      title: 'இஸ்லாமின் தோற்றம்',
      titleAr: 'نشأة الإسلام',
      description:
          'நபி முஹம்மது ﷺ அவர்களின் வாழ்க்கை வரலாறும், ஹிரா குகையில் முதல் வஹியும், அரேபியாவில் இஸ்லாமின் தோற்றமும்.',
      language: 'tamil',
      audioPath: 'assets/audio/tamil/birth_of_islam_ta.mp3',
      imagePath: 'assets/images/kaaba_dawn.jpg',
      category: 'நபியின் காலம்',
      era: 'Early Islam',
    ),
    AudioTrack(
      id: 'ta_02',
      title: 'பத்ர் போர்',
      titleAr: 'غزوة بدر',
      description:
          'இஸ்லாமின் முதல் பெரும் போர். 313 நம்பிக்கையாளர்கள் மூன்று மடங்கு பெரிய குரைஷி படையை எதிர்கொண்ட வரலாற்று நிகழ்வு.',
      language: 'tamil',
      audioPath: 'assets/audio/tamil/battle_badr_ta.mp3',
      imagePath: 'assets/images/battle_badr.jpg',
      category: 'போர்கள்',
      era: 'Early Islam',
    ),
    AudioTrack(
      id: 'ta_03',
      title: 'உமர் இப்னு அல்-கத்தாப்',
      titleAr: 'عمر بن الخطاب',
      description:
          'இஸ்லாமின் இரண்டாவது கலீபா உமர் ர.அ. அவர்களின் நீதி, தலைமை மற்றும் விரிவாக்கம் பற்றிய கதை.',
      language: 'tamil',
      audioPath: 'assets/audio/tamil/umar_ta.mp3',
      imagePath: 'assets/images/caliphate.jpg',
      category: 'கலீபாக்கள்',
      era: 'Rightly Guided Caliphs',
    ),
    AudioTrack(
      id: 'ta_04',
      title: 'இஸ்லாமின் பொற்காலம்',
      titleAr: 'العصر الذهبي',
      description:
          'அப்பாஸிய காலத்தில் அறிவியல், மருத்துவம், கணிதம் மற்றும் தத்துவம் எவ்வாறு மலர்ந்தன என்பதை அறியுங்கள்.',
      language: 'tamil',
      audioPath: 'assets/audio/tamil/golden_age_ta.mp3',
      imagePath: 'assets/images/golden_age.jpg',
      category: 'நாகரிகம்',
      era: 'Abbasid Era',
    ),

    // ─── URDU TRACKS ──────────────────────────────────────────────────
    AudioTrack(
      id: 'ur_01',
      title: 'اسلام کی ابتداء',
      titleAr: 'بداية الإسلام',
      description:
          'حضرت محمد ﷺ کی ابتدائی زندگی، غار حرا میں پہلی وحی، اور ساتویں صدی عرب میں اسلام کا طلوع۔',
      language: 'urdu',
      audioPath: 'assets/audio/urdu/birth_of_islam_ur.mp3',
      imagePath: 'assets/images/kaaba_dawn.jpg',
      category: 'عہد نبوی',
      era: 'Early Islam',
    ),
    AudioTrack(
      id: 'ur_02',
      title: 'غزوۂ بدر',
      titleAr: 'غزوة بدر',
      description:
          'اسلام کی پہلی بڑی جنگ کا تفصیلی بیان — ۳۱۳ مومنین کا تین گنا بڑی قریشی فوج کے سامنے ڈٹ جانا۔',
      language: 'urdu',
      audioPath: 'assets/audio/urdu/battle_badr_ur.mp3',
      imagePath: 'assets/images/battle_badr.jpg',
      category: 'غزوات',
      era: 'Early Islam',
    ),
    AudioTrack(
      id: 'ur_03',
      title: 'خلفائے راشدین',
      titleAr: 'الخلفاء الراشدون',
      description:
          'ابوبکر، عمر، عثمان اور علی رضی اللہ عنہم کا سنہری دور — قیادت، توسیع، اور اسلامی دنیا کا استحکام۔',
      language: 'urdu',
      audioPath: 'assets/audio/urdu/caliphs_ur.mp3',
      imagePath: 'assets/images/caliphate.jpg',
      category: 'خلافت',
      era: 'Rightly Guided Caliphs',
    ),
    AudioTrack(
      id: 'ur_04',
      title: 'اسلام کا سنہری دور',
      titleAr: 'العصر الذهبي',
      description:
          'عباسی خلافت میں علم، طب، ریاضیات اور فلسفے کا عروج۔ اسلام کے عظیم ترین فکری دور کی داستان۔',
      language: 'urdu',
      audioPath: 'assets/audio/urdu/golden_age_ur.mp3',
      imagePath: 'assets/images/golden_age.jpg',
      category: 'تہذیب',
      era: 'Abbasid Era',
    ),
    AudioTrack(
      id: 'ur_05',
      title: 'سلطنت عثمانیہ',
      titleAr: 'الدولة العثمانية',
      description:
          'عثمانی سلطنت کا عروج و زوال — تین براعظموں پر پھیلی ایک عظیم اسلامی سلطنت کی تاریخ۔',
      language: 'urdu',
      audioPath: 'assets/audio/urdu/ottoman_ur.mp3',
      imagePath: 'assets/images/ottoman.jpg',
      category: 'سلطنتیں',
      era: 'Ottoman Era',
    ),
  ];

  static List<AudioTrack> getByLanguage(String language) =>
      tracks.where((t) => t.language == language).toList();

  static List<String> getCategories(String language) =>
      getByLanguage(language).map((t) => t.category).toSet().toList();

  static List<String> getEras() =>
      tracks.map((t) => t.era).toSet().toList();
}