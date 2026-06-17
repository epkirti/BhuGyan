import 'package:flutter/material.dart';

import '../data/curriculum_repository.dart';
import '../models/chapter.dart';

/// A swipeable deck of curriculum facts sitting at the top of the Explore tab.
///
/// The first card is the deterministic "fact of the day" (stable for the
/// current calendar day); swiping left/right reveals more facts. A counter and
/// dot indicator show the position in the deck. Works fully offline — facts are
/// drawn from the bundled curriculum content.
class FactOfTheDay extends StatefulWidget {
  const FactOfTheDay({super.key});

  @override
  State<FactOfTheDay> createState() => _FactOfTheDayState();
}

class _FactOfTheDayState extends State<FactOfTheDay> {
  /// Keep the deck small so the dot indicator stays readable.
  static const int _maxCards = 12;

  late final List<String> _facts;
  late final PageController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _facts = _buildDeck();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Today's fact first, then a stable rotation through the rest of the pool.
  static List<String> _buildDeck() {
    final all = _gatherFacts();
    if (all.isEmpty) return const [];
    final start = _dayOfYear(DateTime.now()) % all.length;
    final ordered = [
      for (int i = 0; i < all.length; i++) all[(start + i) % all.length],
    ];
    return ordered.take(_maxCards).toList();
  }

  /// Gathers per-state facts + key points across every available class,
  /// de-duplicating so the deck never repeats a fact.
  static List<String> _gatherFacts() {
    final seen = <String>{};
    final facts = <String>[];
    for (final level in CurriculumRepository.levels) {
      if (!level.available) continue;
      for (final Chapter chapter in level.chapters) {
        for (final layer in chapter.layers) {
          for (final v in layer.stateFacts.values) {
            final t = v.trim();
            if (t.isNotEmpty && seen.add(t)) facts.add(t);
          }
          for (final kp in layer.keyPoints) {
            final t = kp.text.trim();
            if (t.isNotEmpty && seen.add(t)) facts.add(t);
          }
        }
      }
    }
    return facts;
  }

  static int _dayOfYear(DateTime d) => d.difference(DateTime(d.year)).inDays;

  @override
  Widget build(BuildContext context) {
    if (_facts.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onColor = scheme.onTertiaryContainer;
    final multiple = _facts.length > 1;

    return Card(
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: onColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Fact of the day',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: onColor,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                  ),
                ),
                const Spacer(),
                if (multiple)
                  Text(
                    '${_index + 1}/${_facts.length}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: onColor.withOpacity(0.8),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 96,
              child: PageView.builder(
                controller: _controller,
                itemCount: _facts.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Text(
                    _facts[i],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: onColor,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ),
            if (multiple) ...[
              const SizedBox(height: 8),
              Semantics(
                label: 'Fact ${_index + 1} of ${_facts.length}. '
                    'Swipe to see more facts.',
                child: _Dots(
                  count: _facts.length,
                  index: _index,
                  color: onColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A compact row of dots marking the active card in the deck.
class _Dots extends StatelessWidget {
  final int count;
  final int index;
  final Color color;

  const _Dots({required this.count, required this.index, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: color.withOpacity(i == index ? 0.9 : 0.32),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}
