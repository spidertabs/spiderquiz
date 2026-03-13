// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/deck_provider.dart';
import '../models/flashcard.dart';
import '../theme.dart';
import 'deck_screen.dart';
import 'create_deck_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<DeckProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return CustomScrollView(
            slivers: [
              _buildAppBar(context, provider),
              _buildSubjectsSection(context, provider),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateDeckScreen()),
        ),
        icon: const Icon(Icons.add),
        label: Text('New Deck',
            style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, DeckProvider provider) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [kSpiderRed, Color(0xFF6B0000)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Text('🕷️',
                          style: GoogleFonts.spaceGrotesk(fontSize: 32)),
                      const SizedBox(width: 8),
                      Text('SpiderQuiz',
                          style: GoogleFonts.spaceGrotesk(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.bar_chart_rounded,
                            color: Colors.white),
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const StatsScreen())),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${provider.decks.length} decks · ${provider.decks.fold(0, (s, d) => s + d.totalCards)} cards',
                    style: GoogleFonts.spaceGrotesk(
                        color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectsSection(BuildContext context, DeckProvider provider) {
    if (provider.decks.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('📭', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              Text('No decks yet!',
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 8),
              Text('Tap + to create your first deck',
                  style: GoogleFonts.spaceGrotesk(color: Colors.white54)),
            ],
          ),
        ),
      );
    }

    final subjects = provider.subjects;

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final subject = subjects[index];
          final decks = provider.decksBySubject(subject);
          return _SubjectSection(subject: subject, decks: decks);
        },
        childCount: subjects.length,
      ),
    );
  }
}

class _SubjectSection extends StatelessWidget {
  final String subject;
  final List<Deck> decks;

  const _SubjectSection({required this.subject, required this.decks});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Text(
            subject.toUpperCase(),
            style: GoogleFonts.spaceGrotesk(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: kSpiderRed,
              letterSpacing: 2,
            ),
          ),
        ),
        ...decks.map((deck) => _DeckCard(deck: deck)),
      ],
    );
  }
}

class _DeckCard extends StatelessWidget {
  final Deck deck;

  const _DeckCard({required this.deck});

  @override
  Widget build(BuildContext context) {
    final accuracy = deck.overallAccuracy;
    final accuracyColor = accuracy >= 0.7
        ? kSpiderGreen
        : accuracy >= 0.4
            ? kSpiderGold
            : kSpiderRed;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DeckScreen(deck: deck)),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kSpiderCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: kSpiderAccent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(deck.emoji,
                    style: const TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deck.name,
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${deck.totalCards} cards',
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 13, color: Colors.white54),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (deck.overallAccuracy > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: accuracyColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${(accuracy * 100).toInt()}%',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: accuracyColor,
                      ),
                    ),
                  ),
                if (deck.highScore > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    '🏆 ${deck.highScore}',
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 12, color: kSpiderGold),
                  ),
                ],
              ],
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Colors.white30),
          ],
        ),
      ),
    );
  }
}