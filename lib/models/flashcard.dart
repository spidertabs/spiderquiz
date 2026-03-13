// lib/models/flashcard.dart
class Flashcard {
  final String id;
  String question;
  String answer;
  int timesCorrect;
  int timesWrong;

  Flashcard({
    required this.id,
    required this.question,
    required this.answer,
    this.timesCorrect = 0,
    this.timesWrong = 0,
  });

  double get accuracy {
    final total = timesCorrect + timesWrong;
    if (total == 0) return 0;
    return timesCorrect / total;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'answer': answer,
        'timesCorrect': timesCorrect,
        'timesWrong': timesWrong,
      };

  factory Flashcard.fromJson(Map<String, dynamic> json) => Flashcard(
        id: json['id'],
        question: json['question'],
        answer: json['answer'],
        timesCorrect: json['timesCorrect'] ?? 0,
        timesWrong: json['timesWrong'] ?? 0,
      );
}

class Deck {
  final String id;
  String name;
  String subject;
  String emoji;
  List<Flashcard> cards;
  DateTime createdAt;
  int highScore;

  Deck({
    required this.id,
    required this.name,
    required this.subject,
    this.emoji = '📚',
    List<Flashcard>? cards,
    DateTime? createdAt,
    this.highScore = 0,
  })  : cards = cards ?? [],
        createdAt = createdAt ?? DateTime.now();

  int get totalCards => cards.length;

  double get overallAccuracy {
    if (cards.isEmpty) return 0;
    final total = cards.fold(0, (sum, c) => sum + c.timesCorrect + c.timesWrong);
    if (total == 0) return 0;
    final correct = cards.fold(0, (sum, c) => sum + c.timesCorrect);
    return correct / total;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subject': subject,
        'emoji': emoji,
        'cards': cards.map((c) => c.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'highScore': highScore,
      };

  factory Deck.fromJson(Map<String, dynamic> json) => Deck(
        id: json['id'],
        name: json['name'],
        subject: json['subject'],
        emoji: json['emoji'] ?? '📚',
        cards: (json['cards'] as List)
            .map((c) => Flashcard.fromJson(c))
            .toList(),
        createdAt: DateTime.parse(json['createdAt']),
        highScore: json['highScore'] ?? 0,
      );
}