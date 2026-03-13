// lib/screens/edit_card_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/flashcard.dart';
import '../providers/deck_provider.dart';
import '../theme.dart';

class EditCardScreen extends StatefulWidget {
  final Flashcard card;
  final String deckId;

  const EditCardScreen({super.key, required this.card, required this.deckId});

  @override
  State<EditCardScreen> createState() => _EditCardScreenState();
}

class _EditCardScreenState extends State<EditCardScreen> {
  late TextEditingController _qCtrl;
  late TextEditingController _aCtrl;

  @override
  void initState() {
    super.initState();
    _qCtrl = TextEditingController(text: widget.card.question);
    _aCtrl = TextEditingController(text: widget.card.answer);
  }

  @override
  void dispose() {
    _qCtrl.dispose();
    _aCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Card')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('QUESTION',
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 11,
                    color: kSpiderBlue,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2)),
            const SizedBox(height: 8),
            TextField(
              controller: _qCtrl,
              decoration:
                  const InputDecoration(hintText: 'Enter question'),
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            Text('ANSWER',
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 11,
                    color: kSpiderGreen,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2)),
            const SizedBox(height: 8),
            TextField(
              controller: _aCtrl,
              decoration: const InputDecoration(hintText: 'Enter answer'),
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () async {
                final updatedCard = Flashcard(
                  id: widget.card.id,
                  question: _qCtrl.text.trim(),
                  answer: _aCtrl.text.trim(),
                  timesCorrect: widget.card.timesCorrect,
                  timesWrong: widget.card.timesWrong,
                );
                await context
                    .read<DeckProvider>()
                    .updateCard(widget.deckId, updatedCard);
                if (context.mounted) Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56)),
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}