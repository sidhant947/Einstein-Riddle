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
              "Objective & Themes",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFFDCA134),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Einstein's Riddle is a logic deduction grid. Given a set of clues, you must deduce the exact characteristics of 3 to 5 positions arranged from left to right (House 1 through House 5). Each position has unique attributes across multiple categories.\n\nPuzzles feature rotating themes including Classic Estate, Detective Manor, Fantasy Realm, Cosmic Expedition, and Harbor Town.",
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
              title: "1. Direct & Anchor Clues",
              description: "Anchor clues define exact positions on the grid. They provide an immediate starting point.",
              examples: const [
                _ExampleItem(
                  clue: "The Brit is in the first house.",
                  meaning: "House 1 (far left column) belongs to the Brit. Set Nationality in House 1 to 'Brit'.",
                  visual: _DirectAnchorVisual(houseNumber: 1, label: "Brit"),
                ),
                _ExampleItem(
                  clue: "The Wizard is in an end house (House 1 or House 5).",
                  meaning: "The Wizard must be in either House 1 or House 5 (the outermost columns).",
                  visual: _EndHouseVisual(label: "Wizard"),
                ),
                _ExampleItem(
                  clue: "The Swede is not in House 3.",
                  meaning: "Eliminates the Swede from occupying House 3.",
                  visual: _NegativeAnchorVisual(houseNumber: 3, label: "Swede"),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _ClueSection(
              title: "2. Relational & Matching Clues",
              description: "These clues link two attributes together within the same house or eliminate pairings.",
              examples: const [
                _ExampleItem(
                  clue: "The Brit is in the Red house.",
                  meaning: "The occupant with nationality 'Brit' lives in the 'Red' house. They share the same column.",
                  visual: _RelationVisual(topLabel: "Brit", bottomLabel: "Red House"),
                ),
                _ExampleItem(
                  clue: "The Colonel is not in the same house as the Dagger.",
                  meaning: "The Colonel and the Dagger are in different houses. They never share a column.",
                  visual: _NotSameHouseVisual(topLabel: "Colonel", bottomLabel: "Dagger"),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _ClueSection(
              title: "3. Spatial & Adjacency Clues",
              description: "These clues describe the horizontal positional relationships between houses.",
              examples: const [
                _ExampleItem(
                  clue: "The Red house is directly to the left of the Tea drinker.",
                  meaning: "Direct adjacency: If Red is House X, Tea must be House X + 1.",
                  visual: _LeftOfVisual(),
                ),
                _ExampleItem(
                  clue: "The Professor is somewhere to the left of the Dagger.",
                  meaning: "Range position: The Professor's house number is strictly smaller than the Dagger's house number.",
                  visual: _SomewhereLeftOfVisual(),
                ),
                _ExampleItem(
                  clue: "The Brit is directly next to the Red house.",
                  meaning: "Neighbor adjacency: The Red house is immediately adjacent on either the left or the right side.",
                  visual: _NextToVisual(),
                ),
                _ExampleItem(
                  clue: "The Wizard is between the Wolf familiar and the Dragon familiar.",
                  meaning: "Flanking: The Wizard is positioned in the middle, with the Wolf on one side and the Dragon on the other.",
                  visual: _BetweenVisual(),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              "Gameplay Features & Tools",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFFDCA134),
              ),
            ),
            const Divider(color: Color(0xFF3A4D43)),
            const SizedBox(height: 16),
            const _FeatureItem(
              icon: Icons.lightbulb,
              title: "Hint Button",
              description: "Tap the Hint button above the grid to enter hint mode, then tap any grid cell to immediately place and fix the correct solution value for that spot.\n\n• Novice, Apprentice, & Journeyman (and Levels 1–20): 1 Hint\n• Higher Tiers (Master, Grandmaster, Legend, Levels 21+, Daily): 2 Hints",
            ),
            const SizedBox(height: 16),
            const _FeatureItem(
              icon: Icons.undo,
              title: "Undo Move",
              description: "Tap the Undo Move button above the grid to revert your previous cell placement.",
            ),
            const SizedBox(height: 16),
            const _FeatureItem(
              icon: Icons.edit_note,
              title: "Notes & Clue Cross-Off",
              description: "• Tap any clue in the list to cross it off once solved.\n• Tap the floating action button to switch between the Clues list and your personal Notes pad.",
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
              "When you finish filling the grid, tap 'Check Solution' at the bottom (or enable Auto-Check in Settings). When all cells match the true solution with no contradictions, you win!",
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

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF3A4D43).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF3A4D43).withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFDCA134).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFFDCA134), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFFE4EBE7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: const Color(0xFFE4EBE7).withValues(alpha: 0.8),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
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

class _EndHouseVisual extends StatelessWidget {
  final String label;

  const _EndHouseVisual({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (index) {
        final isEnd = index == 0 || index == 4;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            height: 60,
            decoration: BoxDecoration(
              color: isEnd ? const Color(0xFFDCA134).withValues(alpha: 0.1) : Colors.transparent,
              border: Border.all(
                color: isEnd ? const Color(0xFFDCA134) : const Color(0xFF3A4D43),
                width: isEnd ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "H${index + 1}",
                  style: TextStyle(
                    fontSize: 10,
                    color: isEnd ? const Color(0xFFDCA134) : const Color(0xFFE4EBE7).withValues(alpha: 0.4),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isEnd ? label : "-",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isEnd ? FontWeight.bold : FontWeight.normal,
                    color: isEnd ? const Color(0xFFE4EBE7) : const Color(0xFF3A4D43),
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

class _NegativeAnchorVisual extends StatelessWidget {
  final int houseNumber;
  final String label;

  const _NegativeAnchorVisual({
    required this.houseNumber,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (index) {
        final currentNumber = index + 1;
        final isExcluded = currentNumber == houseNumber;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            height: 60,
            decoration: BoxDecoration(
              border: Border.all(
                color: isExcluded ? Colors.red.withValues(alpha: 0.7) : const Color(0xFF3A4D43),
                width: isExcluded ? 1.5 : 1,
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
                    color: isExcluded ? Colors.red.shade300 : const Color(0xFFE4EBE7).withValues(alpha: 0.4),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isExcluded ? "NOT $label" : "-",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isExcluded ? FontWeight.bold : FontWeight.normal,
                    color: isExcluded ? Colors.red.shade300 : const Color(0xFF3A4D43),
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
        width: 160,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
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
              padding: EdgeInsets.symmetric(vertical: 4.0),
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

class _NotSameHouseVisual extends StatelessWidget {
  final String topLabel;
  final String bottomLabel;

  const _NotSameHouseVisual({
    required this.topLabel,
    required this.bottomLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 160,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.1),
          border: Border.all(color: Colors.red.withValues(alpha: 0.6), width: 1.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              topLabel,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE4EBE7)),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4.0),
              child: Icon(Icons.link_off, color: Colors.redAccent, size: 16),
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

class _SomewhereLeftOfVisual extends StatelessWidget {
  const _SomewhereLeftOfVisual();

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
                Text("Professor", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE4EBE7), fontSize: 12)),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Icon(Icons.double_arrow, color: Color(0xFFDCA134), size: 18),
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
                Text("House X + N", style: TextStyle(fontSize: 10, color: Color(0xFF3A4D43))),
                SizedBox(height: 4),
                Text("Dagger", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE4EBE7), fontSize: 12)),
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

class _BetweenVisual extends StatelessWidget {
  const _BetweenVisual();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF3A4D43)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              children: [
                Text("Side A", style: TextStyle(fontSize: 9, color: Color(0xFF3A4D43))),
                SizedBox(height: 2),
                Text("Wolf", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFFE4EBE7))),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.0),
          child: Icon(Icons.arrow_forward, color: Color(0xFFDCA134), size: 14),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFDCA134).withValues(alpha: 0.1),
              border: Border.all(color: const Color(0xFFDCA134)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              children: [
                Text("Center", style: TextStyle(fontSize: 9, color: Color(0xFFDCA134))),
                SizedBox(height: 2),
                Text("Wizard", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFFE4EBE7))),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.0),
          child: Icon(Icons.arrow_forward, color: Color(0xFFDCA134), size: 14),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF3A4D43)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              children: [
                Text("Side B", style: TextStyle(fontSize: 9, color: Color(0xFF3A4D43))),
                SizedBox(height: 2),
                Text("Dragon", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFFE4EBE7))),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

