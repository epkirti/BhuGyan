import 'package:flutter/material.dart';

import '../data/curriculum_repository.dart';
import '../models/user_profile.dart';
import '../services/entitlement_service.dart';
import '../services/profile_service.dart';
import '../widgets/fact_of_the_day.dart';
import '../widgets/level_badge.dart';
import 'map_screen.dart';

/// The "Explore" tab. Class access is governed by the plan/entitlement:
///  - all-class plans see every class as a grid;
///  - single-class plans (Free / Student) see just their accessible class.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(
          [ProfileService.instance, EntitlementService.instance]),
      builder: (context, _) {
        final profile = ProfileService.instance.profile;
        if (profile == null) return const SizedBox.shrink();
        final allClasses = EntitlementService.instance.canOpenAllClasses;
        return Scaffold(
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _Header(profile: profile)),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(14, 14, 14, 0),
                    child: FactOfTheDay(),
                  ),
                ),
                if (allClasses)
                  _AllGradesGrid()
                else
                  _StudentClass(grade: _accessibleGrade(profile)),
              ],
            ),
          ),
        );
      },
    );
  }

  /// The single class a Free/Student plan may open.
  static int _accessibleGrade(UserProfile profile) {
    final available =
        CurriculumRepository.levels.map((l) => l.grade).toList();
    return EntitlementService.instance.accessibleGrades(profile, available).first;
  }
}

class _Header extends StatelessWidget {
  final UserProfile profile;
  const _Header({required this.profile});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.primary.withOpacity(0.78)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.public, color: Colors.white, size: 28),
              const SizedBox(width: 10),
              Text('BhuGyan',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              const Spacer(),
              LevelBadge(level: profile.level, onLight: false),
            ],
          ),
          const SizedBox(height: 14),
          Text(profile.greeting,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            profile.persona == Persona.student
                ? 'Your Class ${profile.grade} geography, on a living map.'
                : 'Explore every class on a dynamic map of India.',
            style: const TextStyle(color: Colors.white70, height: 1.35),
          ),
        ],
      ),
    );
  }
}

/// Grid of all classes — for aspirants and teachers.
class _AllGradesGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 230,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.98,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, i) => _ClassCard(level: CurriculumRepository.levels[i]),
          childCount: CurriculumRepository.levels.length,
        ),
      ),
    );
  }
}

/// A single accessible class: a chapter list to dive straight into.
class _StudentClass extends StatelessWidget {
  final int grade;
  const _StudentClass({required this.grade});

  @override
  Widget build(BuildContext context) {
    final level = CurriculumRepository.byGrade(grade);
    final scheme = Theme.of(context).colorScheme;

    if (!level.available) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.hourglass_empty, size: 48, color: scheme.primary),
              const SizedBox(height: 14),
              Text('Class ${level.grade} content is coming soon',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              const Text(
                'Maps and quizzes for this class are being prepared. '
                'You can switch your class anytime from the Profile tab.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildListDelegate([
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
          child: Text(level.subjectTitle,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
        ),
        for (int i = 0; i < level.chapters.length; i++)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: scheme.primary,
                  child: Text('${level.chapters[i].number}',
                      style: const TextStyle(color: Colors.white)),
                ),
                title: Text(level.chapters[i].title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${level.chapters[i].layers.length} map layers'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) =>
                      MapScreen(level: level, initialChapter: i),
                )),
              ),
            ),
          ),
        const SizedBox(height: 16),
      ]),
    );
  }
}

class _ClassCard extends StatelessWidget {
  final ClassLevel level;
  const _ClassCard({required this.level});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final available = level.available;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          if (available) {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => MapScreen(level: level),
            ));
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Class ${level.grade} content coming soon.'),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: available
                      ? scheme.primaryContainer
                      : scheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  available ? 'Available' : 'Coming soon',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: available
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const Spacer(),
              Text('Class ${level.grade}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: available ? scheme.primary : Colors.black38)),
              const SizedBox(height: 4),
              Text(level.subjectTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12.5,
                      color: available ? Colors.black54 : Colors.black38)),
              const SizedBox(height: 8),
              if (available)
                Text('${level.chapters.length} chapters',
                    style:
                        const TextStyle(fontSize: 11.5, color: Colors.black45)),
            ],
          ),
        ),
      ),
    );
  }
}
