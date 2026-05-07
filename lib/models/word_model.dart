class WordModel {
  int? id;
  String word;
  String meaning;
  String exampleSentence;
  String partOfSpeech;
  bool isFavorite;
  int masteryLevel;
  DateTime? createdAt;

  WordModel({
    this.id,
    required this.word,
    required this.meaning,
    required this.exampleSentence,
    required this.partOfSpeech,
    this.isFavorite = false,
    this.masteryLevel = 0,
    this.createdAt,
  });

  factory WordModel.fromMap(Map<String, dynamic> map) {
    return WordModel(
      id: map['id'],
      word: map['word'],
      meaning: map['meaning'],
      exampleSentence: map['exampleSentence'],
      partOfSpeech: map['partOfSpeech'],
      isFavorite: map['isFavorite'] == 1,
      masteryLevel: map['masteryLevel'] ?? 0,
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'word': word,
      'meaning': meaning,
      'exampleSentence': exampleSentence,
      'partOfSpeech': partOfSpeech,
      'isFavorite': isFavorite ? 1 : 0,
      'masteryLevel': masteryLevel,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }
}
