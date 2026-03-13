// lib/screens/stats_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/deck_provider.dart';
import '../models/flashcard.dart';
import '../theme.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('📊  My Stats')),
      body: Consumer<DeckProvider>(
        builder: (context, provider, _) {
          final decks = provider.decks;
          final totalCards =
              decks.fold(0, (s, d) => s + d.totalCards);
          final totalCorrect = decks.fold(
              0,
              (s, d) => s +
                  d.cards.fold(0, (cs, c) => cs + c.timesCorrect));
          final totalWrong = decks.fold(
              0,
              (s, d) => s +
                  d.cards.fold(0, (cs, c) => cs + c.timesWrong));
          final totalAttempts = totalCorrect + totalWrong;
          final overallAccuracy =
              totalAttempts > 0 ? totalCorrect / totalAttempts : 0.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Overall stats
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [kSpiderRed, Color(0xFF6B0000)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _bigStat('${decks.length}', 'Decks'),
                      _bigStat('$totalCards', 'Cards'),
                      _bigStat('$totalAttempts', 'Attempts'),
                      _bigStat(
                          '${(overallAccuracy * 100).toInt()}%', 'Accuracy'),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                _sectionLabel('PER DECK BREAKDOWN'),
                const SizedBox(height: 12),
                ...decks.map((deck) => _DeckStatCard(deck: deck)),
                if (decks.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text('No data yet!\nStart quizzing to see stats.',
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(color: Colors.white38, fontSize: 16)),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _bigStat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.spaceGrotesk(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Colors.white)),
        Text(label,
            style: GoogleFonts.spaceGrotesk(
                fontSize: 12, color: Colors.white70)),
      ],
    );
  }

  Widget _sectionLabel(String text) => Text(
        text,
        style: GoogleFonts.spaceGrotesk(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: kSpiderRed,
          letterSpacing: 2,
        ),
      );
}

class _DeckStatCard extends StatelessWidget {
  final Deck deck;

  const _DeckStatCard({required this.deck});

  @override
  Widget build(BuildContext context) {
    final correct =
        deck.cards.fold(0, (s, c) => s + c.timesCorrect);
    final wrong = deck.cards.fold(0, (s, c) => s + c.timesWrong);
    final total = correct + wrong;
    final accuracy = total > 0 ? correct / total : 0.0;
    final color = accuracy >= 0.7
        ? kSpiderGreen
        : accuracy >= 0.4
            ? kSpiderGold
            : kSpiderRed;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSpiderCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(deck.emoji,
                  style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(deck.name,
                    style: GoogleFonts.spaceGrotesk(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
              ),
              if (deck.highScore > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: kSpiderGold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('🏆 ${deck.highScore}%',
                      style: GoogleFonts.spaceGrotesk(
                          color: kSpiderGold,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Accuracy',
                            style: GoogleFonts.spaceGrotesk(
                                color: Colors.white54, fontSize: 12)),
                        Text(
                            total > 0
                                ? '${(accuracy * 100).toInt()}%'
                                : '--',
                            style: GoogleFonts.spaceGrotesk(
                                color: color,
                                fontWeight: FontWeight.w700,
                                fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: accuracy,
                      backgroundColor: Colors.white12,
                      color: color,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _miniStat('✅ $correct', Colors.green),
              const SizedBox(width: 16),
              _miniStat('❌ $wrong', Colors.red),
              const SizedBox(width: 16),
              _miniStat('${deck.totalCards} cards', Colors.white38),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String text, Color color) => Text(
        text,
        style: GoogleFonts.spaceGrotesk(
            color: color, fontSize: 13, fontWeight: FontWeight.w600),
      );
}