// lib/screens/create_deck_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/deck_provider.dart';
import '../theme.dart';
import 'deck_screen.dart';

const _subjectEmojis = {
  'Mathematics': '🔢',
  'Science': '🔬',
  'History': '🏛️',
  'Geography': '🌍',
  'Language': '🗣️',
  'Programming': '💻',
  'Art': '🎨',
  'Music': '🎵',
  'Sports': '⚽',
  'Other': '📚',
};

class CreateDeckScreen extends StatefulWidget {
  const CreateDeckScreen({super.key});

  @override
  State<CreateDeckScreen> createState() => _CreateDeckScreenState();
}

class _CreateDeckScreenState extends State<CreateDeckScreen> {
  final _nameCtrl = TextEditingController();
  final _customSubjectCtrl = TextEditingController();
  String _selectedSubject = 'Mathematics';
  bool _isLoading = false;
  bool _nameIsDuplicate = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl.addListener(_checkDuplicate);
  }

  void _checkDuplicate() {
    final provider = context.read<DeckProvider>();
    final typed = _nameCtrl.text.trim().toLowerCase();
    final isDupe = typed.isNotEmpty &&
        provider.decks.any((d) => d.name.trim().toLowerCase() == typed);
    if (isDupe != _nameIsDuplicate) {
      setState(() => _nameIsDuplicate = isDupe);
    }
  }

  @override
  void dispose() {
    _nameCtrl.removeListener(_checkDuplicate);
    _nameCtrl.dispose();
    _customSubjectCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    FocusScope.of(context).unfocus();

    final name = _nameCtrl.text.trim();
    final subject = _selectedSubject == 'Other'
        ? _customSubjectCtrl.text.trim()
        : _selectedSubject;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a deck name'),
          backgroundColor: kSpiderRed,
        ),
      );
      return;
    }

    if (_nameIsDuplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"$name" already exists. Choose a different name.'),
          backgroundColor: kSpiderRed,
        ),
      );
      return;
    }

    if (_selectedSubject == 'Other' && subject.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a subject name'),
          backgroundColor: kSpiderRed,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final provider = context.read<DeckProvider>();
      final deck = await provider.createDeck(
        name: name,
        subject: subject,
        emoji: _subjectEmojis[_selectedSubject] ?? '📚',
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => DeckScreen(deck: deck)),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: kSpiderRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Deck')),
      resizeToAvoidBottomInset: true,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionLabel('DECK NAME'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: 'e.g. World Capitals, Calculus Formulas...',
              // Turn red border when duplicate
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _nameIsDuplicate ? kSpiderRed : Colors.transparent,
                  width: _nameIsDuplicate ? 2 : 0,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _nameIsDuplicate ? kSpiderRed : kSpiderBlue,
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: _nameIsDuplicate
                  ? kSpiderRed.withValues(alpha: 0.1)
                  : kSpiderAccent,
              // Show duplicate warning inline
              suffixIcon: _nameIsDuplicate
                  ? const Icon(Icons.warning_rounded, color: kSpiderRed)
                  : null,
            ),
            style: TextStyle(
              color: _nameIsDuplicate ? kSpiderRed : Colors.white,
            ),
          ),
          // Duplicate error message
          if (_nameIsDuplicate) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.error_outline, color: kSpiderRed, size: 14),
                const SizedBox(width: 6),
                Text(
                  'A deck with this name already exists',
                  style: GoogleFonts.spaceGrotesk(
                    color: kSpiderRed,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          _sectionLabel('SUBJECT'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _subjectEmojis.keys.map((subj) {
              final isSelected = _selectedSubject == subj;
              return GestureDetector(
                onTap: () {
                  if (_selectedSubject != subj) {
                    setState(() => _selectedSubject = subj);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? kSpiderRed.withValues(alpha: 0.2)
                        : kSpiderCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? kSpiderRed : Colors.white10,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    '${_subjectEmojis[subj]} $subj',
                    style: GoogleFonts.spaceGrotesk(
                      color: isSelected ? Colors.white : Colors.white60,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w400,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_selectedSubject == 'Other') ...[
            const SizedBox(height: 12),
            TextField(
              controller: _customSubjectCtrl,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                hintText: 'Enter subject name e.g. Biology',
              ),
              style: const TextStyle(color: Colors.white),
            ),
          ],
          const SizedBox(height: 40),
          ElevatedButton.icon(
            // Disable button if duplicate
            onPressed: (_isLoading || _nameIsDuplicate) ? null : _create,
            icon: _isLoading
                ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
                : Icon(_nameIsDuplicate
                ? Icons.block_rounded
                : Icons.check_rounded),
            label: Text(_isLoading
                ? 'Creating...'
                : _nameIsDuplicate
                ? 'Name already taken'
                : 'Create Deck'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
              backgroundColor: _nameIsDuplicate ? Colors.grey.shade800 : kSpiderRed,
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
    text,
    style: GoogleFonts.spaceGrotesk(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: kSpiderRed,
      letterSpacing: 2,
    ),
  );
}