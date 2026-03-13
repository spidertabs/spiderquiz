// lib/providers/deck_provider.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/flashcard.dart';

const _uuid = Uuid();

class DeckProvider extends ChangeNotifier {
  List<Deck> _decks = [];
  bool _isLoading = true;

  List<Deck> get decks => _decks;
  bool get isLoading => _isLoading;

  List<String> get subjects =>
      _decks.map((d) => d.subject).toSet().toList()..sort();

  List<Deck> decksBySubject(String subject) =>
      _decks.where((d) => d.subject == subject).toList();

  DeckProvider() {
    _loadDecks();
  }

  Future<void> _loadDecks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('decks');
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data);
      _decks = jsonList.map((j) => Deck.fromJson(j)).toList();
    } else {
      _decks = _sampleDecks();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'decks', jsonEncode(_decks.map((d) => d.toJson()).toList()));
  }

  // ── DECK OPERATIONS ──────────────────────────────────────────────

  Future<Deck> createDeck({
    required String name,
    required String subject,
    String emoji = '📚',
  }) async {
    final deck = Deck(
      id: _uuid.v4(),
      name: name,
      subject: subject,
      emoji: emoji,
    );
    _decks.add(deck);
    await _save();
    notifyListeners();
    return deck;
  }

  Future<void> updateDeck(Deck deck) async {
    final idx = _decks.indexWhere((d) => d.id == deck.id);
    if (idx != -1) {
      _decks[idx] = deck;
      await _save();
      notifyListeners();
    }
  }

  Future<void> deleteDeck(String deckId) async {
    _decks.removeWhere((d) => d.id == deckId);
    await _save();
    notifyListeners();
  }

  // ── CARD OPERATIONS ──────────────────────────────────────────────

  Future<void> addCard(String deckId, String question, String answer) async {
    final deck = _decks.firstWhere((d) => d.id == deckId);
    deck.cards.add(Flashcard(
      id: _uuid.v4(),
      question: question,
      answer: answer,
    ));
    await _save();
    notifyListeners();
  }

  Future<void> updateCard(String deckId, Flashcard card) async {
    final deck = _decks.firstWhere((d) => d.id == deckId);
    final idx = deck.cards.indexWhere((c) => c.id == card.id);
    if (idx != -1) {
      deck.cards[idx] = card;
      await _save();
      notifyListeners();
    }
  }

  Future<void> deleteCard(String deckId, String cardId) async {
    final deck = _decks.firstWhere((d) => d.id == deckId);
    deck.cards.removeWhere((c) => c.id == cardId);
    await _save();
    notifyListeners();
  }

  Future<void> recordResult(
      String deckId, String cardId, bool correct) async {
    final deck = _decks.firstWhere((d) => d.id == deckId);
    final card = deck.cards.firstWhere((c) => c.id == cardId);
    if (correct) {
      card.timesCorrect++;
    } else {
      card.timesWrong++;
    }
    await _save();
    notifyListeners();
  }

  Future<void> updateHighScore(String deckId, int score) async {
    final deck = _decks.firstWhere((d) => d.id == deckId);
    if (score > deck.highScore) {
      deck.highScore = score;
      await _save();
      notifyListeners();
    }
  }

  // ── SAMPLE DATA ──────────────────────────────────────────────────

  List<Deck> _sampleDecks() {
    return [
      Deck(
        id: _uuid.v4(),
        name: 'World Capitals',
        subject: 'Geography',
        emoji: '🌍',
        cards: [
          Flashcard(id: _uuid.v4(), question: 'Capital of France?', answer: 'Paris'),
          Flashcard(id: _uuid.v4(), question: 'Capital of Japan?', answer: 'Tokyo'),
          Flashcard(id: _uuid.v4(), question: 'Capital of Brazil?', answer: 'Brasília'),
          Flashcard(id: _uuid.v4(), question: 'Capital of Australia?', answer: 'Canberra'),
          Flashcard(id: _uuid.v4(), question: 'Capital of Canada?', answer: 'Ottawa'),
        ],
      ),
      Deck(
        id: _uuid.v4(),
        name: 'Basic Math',
        subject: 'Mathematics',
        emoji: '🔢',
        cards: [
          Flashcard(id: _uuid.v4(), question: 'What is 12 × 12?', answer: '144'),
          Flashcard(id: _uuid.v4(), question: 'Square root of 144?', answer: '12'),
          Flashcard(id: _uuid.v4(), question: 'What is π (pi) approx?', answer: '3.14159'),
          Flashcard(id: _uuid.v4(), question: '15% of 200?', answer: '30'),
        ],
      ),
      Deck(
        id: _uuid.v4(),
        name: 'Dart Basics',
        subject: 'Programming',
        emoji: '💻',
        cards: [
          Flashcard(id: _uuid.v4(), question: 'How do you declare a constant in Dart?', answer: 'Use the "const" or "final" keyword'),
          Flashcard(id: _uuid.v4(), question: 'What is a Future in Dart?', answer: 'An object representing an async computation that will complete later'),
          Flashcard(id: _uuid.v4(), question: 'What does "?" mean after a type?', answer: 'It makes the type nullable (can hold null)'),
        ],
      ),
    ];
  }
}