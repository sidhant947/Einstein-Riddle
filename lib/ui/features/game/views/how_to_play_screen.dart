import 'package:flutter/material.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('How To Play'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Objective",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFFDCA134),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Einstein's Riddle is a logic puzzle grid where you are given a set of clues and must determine the exact characteristics of 3 to 5 occupants living in houses lined up next to one another. Each occupant has unique characteristics: a Nationality, Color, Drink, Cigar brand, and Pet. Your goal is to fill the grid completely with no contradictions.",
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 32),
            Text(
              "Understanding Clue Types",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFFDCA134),
              ),
            ),
            const Divider(color: Color(0xFF3A4D43)),
            const SizedBox(height: 16),
            _ClueSection(
              title: "1. Direct Clues (The Grid Anchors)",
              description: "Direct clues tell you exactly where a characteristic belongs on the physical layout. They specify a fixed position index (1 to 5) or relative descriptors like 'first' or 'middle'. Use these first to anchor your grid.",
              examples: const [
                _ExampleItem(
                  clue: "The Brit lives in the first house.",
                  meaning: "House 1 (on the far left) belongs to the Brit. Set the nationality of House 1 to 'Brit'.",
                  visual: _DirectAnchorVisual(houseNumber: 1, label: "Brit"),
                ),
                _ExampleItem(
                  clue: "The Tea drinker lives in house 3.",
                  meaning: "House 3 (in the center of 5 houses) has 'Tea' as its drink. Set the drink of House 3 to 'Tea'.",
                  visual: _DirectAnchorVisual(houseNumber: 3, label: "Tea"),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _ClueSection(
              title: "2. Relational Clues (Matching Pairs)",
              description: "These clues associate two different characteristics to the same occupant, without stating which house they live in. When you solve the position of one attribute, you immediately solve the other.",
              examples: const [
                _ExampleItem(
                  clue: "The Brit lives in the Red house.",
                  meaning: "The occupant whose nationality is 'Brit' is the occupant living in the 'Red' house. Brit and Red occupy the same column.",
                  visual: _RelationVisual(topLabel: "Brit", bottomLabel: "Red House"),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _ClueSection(
              title: "3. Spatial Clues (Adjacency Adjusters)",
              description: "These clues detail how houses sit next to one another. They are critical for linking separate chains of deductions. They come in two directional forms:",
              examples: const [
                _ExampleItem(
                  clue: "The resident of the Red house lives immediately to the left of the Tea drinker.",
                  meaning: "Asymmetric adjacency. The Red house is in the column directly before the Tea drinker. If Red is House X, Tea must be House X + 1.",
                  visual: _LeftOfVisual(),
                ),
                _ExampleItem(
                  clue: "The Brit lives next to the resident of the Red house.",
                  meaning: "Symmetric adjacency. The Red house is adjacent to the Brit on either the left or the right side. If Brit is at House X, Red is at X - 1 or X + 1.",
                  visual: _NextToVisual(),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              "Checking Your Solution",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFFDCA134),
              ),
            ),
            const Divider(color: Color(0xFF3A4D43)),
            const SizedBox(height: 16),
            Text(
              "After filling out the grid by matching all the options with their correct houses, tap the 'Check Solution' button at the bottom of the screen. If your matches are correct, you will win the game. If any details are incorrect, you will be notified so you can review your grid and try again.",
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ClueSection extends StatelessWidget {
  final String title;
  final String description;
  final List<_ExampleItem> examples;

  const _ClueSection({
    required this.title,
    required this.description,
    required this.examples,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 20),
        ...examples,
      ],
    );
  }
}

class _ExampleItem extends StatelessWidget {
  final String clue;
  final String meaning;
  final Widget visual;

  const _ExampleItem({
    required this.clue,
    required this.meaning,
    required this.visual,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF3A4D43).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF3A4D43).withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Clue Phrase:",
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              "\"$clue\"",
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFFE4EBE7),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Logical Meaning:",
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              meaning,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFFDCA134),
                height: 1.3,
              ),
            ),
            const SizedBox(height: 20),
            visual,
          ],
        ),
      ),
    );
  }
}

class _DirectAnchorVisual extends StatelessWidget {
  final int houseNumber;
  final String label;

  const _DirectAnchorVisual({
    required this.houseNumber,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (index) {
        final currentNumber = index + 1;
        final isActive = currentNumber == houseNumber;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            height: 60,
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFFDCA134).withValues(alpha: 0.1) : Colors.transparent,
              border: Border.all(
                color: isActive ? const Color(0xFFDCA134) : const Color(0xFF3A4D43),
                width: isActive ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "House $currentNumber",
                  style: TextStyle(
                    fontSize: 10,
                    color: isActive ? const Color(0xFFDCA134) : const Color(0xFFE4EBE7).withValues(alpha: 0.4),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isActive ? label : "-",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    color: isActive ? const Color(0xFFE4EBE7) : const Color(0xFF3A4D43),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _RelationVisual extends StatelessWidget {
  final String topLabel;
  final String bottomLabel;

  const _RelationVisual({
    required this.topLabel,
    required this.bottomLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 140,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFDCA134).withValues(alpha: 0.1),
          border: Border.all(color: const Color(0xFFDCA134), width: 1.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              topLabel,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE4EBE7)),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6.0),
              child: Icon(Icons.link, color: Color(0xFFDCA134), size: 16),
            ),
            Text(
              bottomLabel,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE4EBE7)),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeftOfVisual extends StatelessWidget {
  const _LeftOfVisual();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF3A4D43)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              children: [
                Text("House X", style: TextStyle(fontSize: 10, color: Color(0xFF3A4D43))),
                SizedBox(height: 4),
                Text("Red House", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE4EBE7), fontSize: 12)),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Icon(Icons.arrow_forward, color: Color(0xFFDCA134), size: 20),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF3A4D43)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              children: [
                Text("House X + 1", style: TextStyle(fontSize: 10, color: Color(0xFF3A4D43))),
                SizedBox(height: 4),
                Text("Tea Drinker", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE4EBE7), fontSize: 12)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _NextToVisual extends StatelessWidget {
  const _NextToVisual();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFDCA134)),
              color: const Color(0xFFDCA134).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              children: [
                Text("Red House", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                SizedBox(height: 2),
                Text("Option A", style: TextStyle(fontSize: 9, color: Color(0xFFDCA134))),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0),
          child: Icon(Icons.arrow_back, color: Color(0xFF3A4D43), size: 14),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF3A4D43)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              children: [
                Text("Brit", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE4EBE7), fontSize: 12)),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0),
          child: Icon(Icons.arrow_forward, color: Color(0xFF3A4D43), size: 14),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFDCA134)),
              color: const Color(0xFFDCA134).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              children: [
                Text("Red House", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                SizedBox(height: 2),
                Text("Option B", style: TextStyle(fontSize: 9, color: Color(0xFFDCA134))),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
