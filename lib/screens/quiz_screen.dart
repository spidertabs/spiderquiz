// lib/screens/quiz_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/flashcard.dart';
import '../providers/deck_provider.dart';
import '../theme.dart';

class QuizScreen extends StatefulWidget {
  final Deck deck;

  const QuizScreen({super.key, required this.deck});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  late List<Flashcard> _cards;
  int _currentIndex = 0;
  bool _isFlipped = false;
  int _correct = 0;
  int _wrong = 0;
  bool _quizDone = false;

  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _cards = List.from(widget.deck.cards)..shuffle(Random());
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flipAnimation =
        Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flip() {
    if (_isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  void _resetCard() {
    if (_isFlipped) {
      _flipController.reverse();
      setState(() => _isFlipped = false);
    }
  }

  Future<void> _answer(bool correct) async {
    final provider = context.read<DeckProvider>();
    final card = _cards[_currentIndex];

    await provider.recordResult(widget.deck.id, card.id, correct);

    setState(() {
      if (correct) {
        _correct++;
      } else {
        _wrong++;
      }
    });

    await Future.delayed(const Duration(milliseconds: 100));
    _resetCard();
    await Future.delayed(const Duration(milliseconds: 300));

    if (_currentIndex < _cards.length - 1) {
      setState(() {
        _currentIndex++;
        _isFlipped = false;
      });
    } else {
      final score = (_correct / _cards.length * 100).toInt();
      await provider.updateHighScore(widget.deck.id, score);
      setState(() => _quizDone = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_quizDone) return _buildResults(context);

    final card = _cards[_currentIndex];
    final progress = (_currentIndex + 1) / _cards.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.deck.emoji}  Quiz'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white12,
            color: kSpiderRed,
            minHeight: 4,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Score row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _scoreChip('✅ $_correct', kSpiderGreen),
                  Text(
                    '${_currentIndex + 1} / ${_cards.length}',
                    style: GoogleFonts.spaceGrotesk(
                        color: Colors.white54, fontSize: 14),
                  ),
                  _scoreChip('❌ $_wrong', kSpiderRed),
                ],
              ),
              const SizedBox(height: 32),

              // Flip card
              Expanded(
                child: GestureDetector(
                  onTap: _flip,
                  child: AnimatedBuilder(
                    animation: _flipAnimation,
                    builder: (context, child) {
                      final angle = _flipAnimation.value * pi;
                      final isFront = angle < pi / 2;

                      return Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(angle),
                        alignment: Alignment.center,
                        child: isFront
                            ? _buildCardFace(
                                label: 'QUESTION',
                                text: card.question,
                                color: kSpiderCard,
                                labelColor: kSpiderBlue,
                              )
                            : Transform(
                                transform: Matrix4.identity()..rotateY(pi),
                                alignment: Alignment.center,
                                child: _buildCardFace(
                                  label: 'ANSWER',
                                  text: card.answer,
                                  color: kSpiderAccent,
                                  labelColor: kSpiderGreen,
                                ),
                              ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 12),
              Text(
                _isFlipped
                    ? 'How did you do?'
                    : 'Tap card to reveal answer',
                style: GoogleFonts.spaceGrotesk(
                    color: Colors.white38, fontSize: 13),
              ),
              const SizedBox(height: 20),

              // Answer buttons
              AnimatedOpacity(
                opacity: _isFlipped ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: Row(
                  children: [
                    Expanded(
                      child: _answerButton(
                        label: 'Got it wrong',
                        icon: Icons.close_rounded,
                        color: kSpiderRed,
                        onTap: _isFlipped ? () => _answer(false) : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _answerButton(
                        label: 'Got it right!',
                        icon: Icons.check_rounded,
                        color: kSpiderGreen,
                        onTap: _isFlipped ? () => _answer(true) : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardFace({
    required String label,
    required String text,
    required Color color,
    required Color labelColor,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: labelColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                  letterSpacing: 2),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scoreChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text,
          style: GoogleFonts.spaceGrotesk(
              color: color, fontWeight: FontWeight.w700)),
    );
  }

  Widget _answerButton({
    required String label,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 8),
            Text(label,
                style: GoogleFonts.spaceGrotesk(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final score = (_correct / _cards.length * 100).toInt();
    final emoji = score >= 80 ? '🏆' : score >= 60 ? '🎯' : '💪';
    final message = score >= 80
        ? 'Excellent work!'
        : score >= 60
            ? 'Good effort!'
            : 'Keep practicing!';

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Complete')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 72)),
              const SizedBox(height: 16),
              Text(message,
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
              const SizedBox(height: 32),
              _resultRow('Score', '$score%',
                  score >= 80 ? kSpiderGreen : score >= 60 ? kSpiderGold : kSpiderRed),
              const SizedBox(height: 12),
              _resultRow('Correct', '$_correct / ${_cards.length}', kSpiderGreen),
              const SizedBox(height: 12),
              _resultRow('Wrong', '$_wrong / ${_cards.length}', kSpiderRed),
              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _cards.shuffle(Random());
                    _currentIndex = 0;
                    _correct = 0;
                    _wrong = 0;
                    _quizDone = false;
                    _isFlipped = false;
                  });
                  _flipController.reset();
                },
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Quiz Again'),
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56)),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                    side: const BorderSide(color: Colors.white30)),
                child: Text('Back to Deck',
                    style:
                        GoogleFonts.spaceGrotesk(color: Colors.white70)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultRow(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: kSpiderCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.spaceGrotesk(
                  color: Colors.white54, fontSize: 16)),
          Text(value,
              style: GoogleFonts.spaceGrotesk(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 20)),
        ],
      ),
    );
  }
}