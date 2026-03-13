// lib/screens/deck_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/flashcard.dart';
import '../providers/deck_provider.dart';
import '../theme.dart';
import 'quiz_screen.dart';
import 'edit_card_screen.dart';

class DeckScreen extends StatelessWidget {
  final Deck deck;

  const DeckScreen({super.key, required this.deck});

  @override
  Widget build(BuildContext context) {
    return Consumer<DeckProvider>(
      builder: (context, provider, _) {
        final currentDeck =
            provider.decks.firstWhere((d) => d.id == deck.id, orElse: () => deck);

        return Scaffold(
          appBar: AppBar(
            title: Text('${currentDeck.emoji}  ${currentDeck.name}'),
            actions: [
              PopupMenuButton(
                icon: const Icon(Icons.more_vert),
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [
                      Icon(Icons.delete, color: kSpiderRed),
                      SizedBox(width: 8),
                      Text('Delete Deck'),
                    ]),
                  ),
                ],
                onSelected: (val) async {
                  if (val == 'delete') {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        backgroundColor: kSpiderCard,
                        title: const Text('Delete Deck?'),
                        content: const Text(
                            'This will delete all cards in this deck.'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel')),
                          ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: kSpiderRed),
                              child: const Text('Delete')),
                        ],
                      ),
                    );
                    if (confirm == true && context.mounted) {
                      await provider.deleteDeck(deck.id);
                      if (context.mounted) Navigator.pop(context);
                    }
                  }
                },
              ),
            ],
          ),
          body: Column(
            children: [
              _buildStatsBar(currentDeck),
              Expanded(
                child: currentDeck.cards.isEmpty
                    ? _buildEmptyState(context, currentDeck, provider)
                    : _buildCardList(context, currentDeck, provider),
              ),
            ],
          ),
          bottomNavigationBar: currentDeck.cards.isNotEmpty
              ? _buildBottomBar(context, currentDeck)
              : null,
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddCardDialog(context, currentDeck, provider),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildStatsBar(Deck deck) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kSpiderCard, kSpiderAccent],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem('📝', '${deck.totalCards}', 'Cards'),
          _statItem('🎯',
              '${deck.overallAccuracy > 0 ? (deck.overallAccuracy * 100).toInt() : "--"}%',
              'Accuracy'),
          _statItem('🏆', '${deck.highScore}', 'High Score'),
        ],
      ),
    );
  }

  Widget _statItem(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(value,
            style: GoogleFonts.spaceGrotesk(
                fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
        Text(label,
            style: GoogleFonts.spaceGrotesk(fontSize: 12, color: Colors.white54)),
      ],
    );
  }

  Widget _buildCardList(
      BuildContext context, Deck deck, DeckProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: deck.cards.length,
      itemBuilder: (context, index) {
        final card = deck.cards[index];
        return _CardTile(card: card, deck: deck, provider: provider);
      },
    );
  }

  Widget _buildEmptyState(
      BuildContext context, Deck deck, DeckProvider provider) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🃏', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('No cards yet!',
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 8),
          Text('Add your first flashcard',
              style: GoogleFonts.spaceGrotesk(color: Colors.white54)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showAddCardDialog(context, deck, provider),
            icon: const Icon(Icons.add),
            label: const Text('Add Card'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, Deck deck) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => QuizScreen(deck: deck)),
          ),
          icon: const Icon(Icons.play_arrow_rounded, size: 28),
          label: const Text('Start Quiz'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
            backgroundColor: kSpiderRed,
          ),
        ),
      ),
    );
  }

  Future<void> _showAddCardDialog(
      BuildContext context, Deck deck, DeckProvider provider) async {
    final qCtrl = TextEditingController();
    final aCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSpiderCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Flashcard',
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            TextField(
                controller: qCtrl,
                decoration: const InputDecoration(labelText: 'Question'),
                style: const TextStyle(color: Colors.white),
                maxLines: 2),
            const SizedBox(height: 12),
            TextField(
                controller: aCtrl,
                decoration: const InputDecoration(labelText: 'Answer'),
                style: const TextStyle(color: Colors.white),
                maxLines: 2),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                if (qCtrl.text.isNotEmpty && aCtrl.text.isNotEmpty) {
                  await provider.addCard(deck.id, qCtrl.text, aCtrl.text);
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50)),
              child: const Text('Add Card'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  final Flashcard card;
  final Deck deck;
  final DeckProvider provider;

  const _CardTile(
      {required this.card, required this.deck, required this.provider});

  @override
  Widget build(BuildContext context) {
    final total = card.timesCorrect + card.timesWrong;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kSpiderCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(card.question,
                    style: GoogleFonts.spaceGrotesk(
                        color: Colors.white, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(card.answer,
                    style: GoogleFonts.spaceGrotesk(
                        color: Colors.white54, fontSize: 13)),
                if (total > 0) ...[
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: card.accuracy,
                    backgroundColor: Colors.white12,
                    color: card.accuracy >= 0.7 ? kSpiderGreen : kSpiderRed,
                    minHeight: 3,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert, color: Colors.white38, size: 20),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: kSpiderRed))),
            ],
            onSelected: (val) async {
              if (val == 'edit') {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          EditCardScreen(card: card, deckId: deck.id)),
                );
              } else if (val == 'delete') {
                await provider.deleteCard(deck.id, card.id);
              }
            },
          ),
        ],
      ),
    );
  }
}