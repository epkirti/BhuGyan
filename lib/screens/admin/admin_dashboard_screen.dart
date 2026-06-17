import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// In-app institutional admin dashboard for "BhuGyan".
///
/// This is the web admin console mock-up (sample data only) — it does NOT
/// touch real student devices. Reachable via Navigator.push (own Scaffold).
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

enum _Section { overview, classes, assignments, students, licences, content }

extension on _Section {
  String get label {
    switch (this) {
      case _Section.overview:
        return 'Overview';
      case _Section.classes:
        return 'Classes';
      case _Section.assignments:
        return 'Assignments';
      case _Section.students:
        return 'Students';
      case _Section.licences:
        return 'Licences';
      case _Section.content:
        return 'Content';
    }
  }

  IconData get icon {
    switch (this) {
      case _Section.overview:
        return Icons.dashboard_outlined;
      case _Section.classes:
        return Icons.class_outlined;
      case _Section.assignments:
        return Icons.assignment_outlined;
      case _Section.students:
        return Icons.people_alt_outlined;
      case _Section.licences:
        return Icons.workspace_premium_outlined;
      case _Section.content:
        return Icons.layers_outlined;
    }
  }
}

/// A single class row for the sample data tables.
class _ClassRow {
  const _ClassRow(this.name, this.students, this.avgScore, this.chaptersDone,
      this.chaptersTotal);
  final String name;
  final int students;
  final int avgScore;
  final int chaptersDone;
  final int chaptersTotal;
  double get progress => chaptersTotal == 0 ? 0 : chaptersDone / chaptersTotal;
}

/// A single student row for sample data.
class _StudentRow {
  const _StudentRow(
      this.name, this.className, this.level, this.lastActive, this.avgScore);
  final String name;
  final String className;
  final int level;
  final String lastActive;
  final int avgScore;
}

/// A submission row for the assignments pane.
class _SubmissionRow {
  const _SubmissionRow(
      this.student, this.className, this.score, this.submitted);
  final String student;
  final String className;
  final int score;
  final String submitted;
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  _Section _selected = _Section.overview;

  static const _institution = 'Sunrise Public School · BhuGyan Admin';

  // ---- SAMPLE DATA -------------------------------------------------------
  static const List<_ClassRow> _classes = [
    _ClassRow('Class 6', 248, 76, 9, 12),
    _ClassRow('Class 7', 232, 71, 7, 12),
    _ClassRow('Class 8', 221, 69, 6, 14),
    _ClassRow('Class 9', 205, 74, 8, 14),
    _ClassRow('Class 10', 198, 78, 11, 15),
    _ClassRow('Class 11', 136, 65, 4, 16),
  ];

  static const List<_StudentRow> _students = [
    _StudentRow('Aarav Sharma', 'Class 6', 7, '2h ago', 82),
    _StudentRow('Diya Patel', 'Class 7', 5, 'Today', 74),
    _StudentRow('Kabir Singh', 'Class 8', 6, 'Yesterday', 68),
    _StudentRow('Ananya Rao', 'Class 9', 8, '3h ago', 88),
    _StudentRow('Vivaan Gupta', 'Class 10', 9, 'Today', 91),
    _StudentRow('Ishaan Mehta', 'Class 6', 4, '2 days ago', 61),
    _StudentRow('Sara Khan', 'Class 11', 6, 'Today', 70),
    _StudentRow('Reyansh Nair', 'Class 7', 5, '1h ago', 77),
    _StudentRow('Myra Reddy', 'Class 8', 7, 'Yesterday', 80),
    _StudentRow('Arjun Verma', 'Class 10', 8, 'Today', 85),
  ];

  static const List<_SubmissionRow> _submissions = [
    _SubmissionRow('Aarav Sharma', 'Class 6', 84, '2026-06-15'),
    _SubmissionRow('Diya Patel', 'Class 7', 72, '2026-06-15'),
    _SubmissionRow('Kabir Singh', 'Class 8', 65, '2026-06-14'),
    _SubmissionRow('Ananya Rao', 'Class 9', 90, '2026-06-14'),
    _SubmissionRow('Vivaan Gupta', 'Class 10', 95, '2026-06-13'),
    _SubmissionRow('Myra Reddy', 'Class 8', 78, '2026-06-13'),
  ];

  static const int _seatsUsed = 1240;
  static const int _seatsTotal = 1500;

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 800;
        if (wide) {
          return Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Sidebar(
                  selected: _selected,
                  onSelect: (s) => setState(() => _selected = s),
                ),
                Expanded(
                  child: Column(
                    children: [
                      const _TopBar(institution: _institution),
                      Expanded(child: _buildContent()),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        // Narrow fallback: Drawer-based layout.
        return Scaffold(
          appBar: AppBar(
            title: Text(_selected.label),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 12),
                child: Center(child: _NeedsInternetChip()),
              ),
            ],
          ),
          drawer: Drawer(
            child: SafeArea(
              child: _Sidebar(
                selected: _selected,
                width: null,
                onSelect: (s) {
                  setState(() => _selected = s);
                  Navigator.of(context).pop();
                },
              ),
            ),
          ),
          body: _buildContent(),
        );
      },
    );
  }

  Widget _buildContent() {
    switch (_selected) {
      case _Section.overview:
        return _OverviewPane(
          classes: _classes,
          seatsUsed: _seatsUsed,
          seatsTotal: _seatsTotal,
          onView: (c) => _toast('Opening ${c.name} report…'),
        );
      case _Section.classes:
        return const _ClassesPane(classes: _classes);
      case _Section.assignments:
        return _AssignmentsPane(
          classes: _classes,
          submissions: _submissions,
          onAssign: () => _toast('Assignment created and sent to class.'),
        );
      case _Section.students:
        return const _StudentsPane(students: _students);
      case _Section.licences:
        return _LicencesPane(
          seatsUsed: _seatsUsed,
          seatsTotal: _seatsTotal,
          onAddSeats: () => _toast('Request to add 250 seats submitted.'),
          onManage: () => _toast('Opening licence management…'),
        );
      case _Section.content:
        return _ContentPane(onToast: _toast);
    }
  }
}

// ===========================================================================
// Shared UI bits
// ===========================================================================

class _NeedsInternetChip extends StatelessWidget {
  const _NeedsInternetChip();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_outlined,
              size: 15, color: scheme.onTertiaryContainer),
          const SizedBox(width: 6),
          Text(
            'Needs internet',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: scheme.onTertiaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.selected,
    required this.onSelect,
    this.width = 220,
  });

  final _Section selected;
  final ValueChanged<_Section> onSelect;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      color: scheme.surfaceContainerHighest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.seed,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.public, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 10),
                Text(
                  'BhuGyan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 8),
          for (final s in _Section.values)
            _SidebarItem(
              section: s,
              selected: s == selected,
              onTap: () => onSelect(s),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Admin console',
              style: TextStyle(
                fontSize: 11,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final _Section section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: selected ? scheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(section.icon, size: 20, color: fg),
                const SizedBox(width: 12),
                Text(
                  section.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.institution});
  final String institution;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          // Back affordance: the wide layout has no AppBar, so without this the
          // dashboard would be a dead end on desktop/web.
          if (Navigator.of(context).canPop())
            IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              institution,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const _NeedsInternetChip(),
          const SizedBox(width: 16),
          const CircleAvatar(
            radius: 16,
            backgroundColor: AppTheme.seed,
            child: Text('SP',
                style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

/// A bordered card used throughout the panes.
class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding});
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      padding: padding ?? const EdgeInsets.all(18),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.subtitle});
  final String text;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: scheme.onSurface,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

/// Standard scrollable padding wrapper for content panes.
class _PaneScaffold extends StatelessWidget {
  const _PaneScaffold({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

// ===========================================================================
// Overview
// ===========================================================================

class _OverviewPane extends StatelessWidget {
  const _OverviewPane({
    required this.classes,
    required this.seatsUsed,
    required this.seatsTotal,
    required this.onView,
  });

  final List<_ClassRow> classes;
  final int seatsUsed;
  final int seatsTotal;
  final ValueChanged<_ClassRow> onView;

  @override
  Widget build(BuildContext context) {
    return _PaneScaffold(
      children: [
        const _SectionTitle('Overview',
            subtitle: 'School-wide learning activity at a glance'),
        const SizedBox(height: 20),
        const Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _MetricCard(
                label: 'Students',
                value: '1,240',
                icon: Icons.people_alt_outlined,
                tint: 0),
            _MetricCard(
                label: 'Active this week',
                value: '876',
                icon: Icons.bolt_outlined,
                tint: 2),
            _MetricCard(
                label: 'Avg quiz score',
                value: '72%',
                icon: Icons.quiz_outlined,
                tint: 1),
            _MetricCard(
                label: 'Seats used',
                value: '1,240 / 1,500',
                icon: Icons.workspace_premium_outlined,
                tint: 4),
          ],
        ),
        const SizedBox(height: 24),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Class progress',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              _ClassProgressTable(classes: classes, onView: onView),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
  });

  final String label;
  final String value;
  final IconData icon;
  final int tint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AppTheme.categorical[tint % AppTheme.categorical.length];
    return SizedBox(
      width: 220,
      child: _Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, color: accent, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassProgressTable extends StatelessWidget {
  const _ClassProgressTable({required this.classes, required this.onView});
  final List<_ClassRow> classes;
  final ValueChanged<_ClassRow> onView;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 28,
        headingTextStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: scheme.onSurfaceVariant,
          fontSize: 13,
        ),
        columns: const [
          DataColumn(label: Text('Class')),
          DataColumn(label: Text('Students'), numeric: true),
          DataColumn(label: Text('Avg score'), numeric: true),
          DataColumn(label: Text('Chapters done')),
          DataColumn(label: Text('')),
        ],
        rows: [
          for (final c in classes)
            DataRow(cells: [
              DataCell(Text(c.name,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
              DataCell(Text('${c.students}')),
              DataCell(_ScoreBadge(c.avgScore)),
              DataCell(SizedBox(
                width: 170,
                child: Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: c.progress,
                          minHeight: 8,
                          backgroundColor: scheme.surfaceContainerHighest,
                          valueColor:
                              const AlwaysStoppedAnimation(AppTheme.seed),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${c.chaptersDone}/${c.chaptersTotal}',
                        style: TextStyle(
                            fontSize: 12, color: scheme.onSurfaceVariant)),
                  ],
                ),
              )),
              DataCell(TextButton(
                onPressed: () => onView(c),
                child: const Text('View'),
              )),
            ]),
        ],
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge(this.score);
  final int score;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color c = score >= 80
        ? AppTheme.categorical[2]
        : score >= 70
            ? AppTheme.seed
            : AppTheme.categorical[1];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$score%',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
          color: scheme.brightness == Brightness.dark ? c : c,
        ),
      ),
    );
  }
}

// ===========================================================================
// Classes
// ===========================================================================

class _ClassesPane extends StatelessWidget {
  const _ClassesPane({required this.classes});
  final List<_ClassRow> classes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _PaneScaffold(
      children: [
        const _SectionTitle('Classes',
            subtitle: 'All classes enrolled on BhuGyan'),
        const SizedBox(height: 20),
        _Panel(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 36,
              headingTextStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
                fontSize: 13,
              ),
              columns: const [
                DataColumn(label: Text('Class')),
                DataColumn(label: Text('Students'), numeric: true),
                DataColumn(label: Text('Avg score'), numeric: true),
                DataColumn(label: Text('Chapters done')),
              ],
              rows: [
                for (final c in classes)
                  DataRow(cells: [
                    DataCell(Text(c.name,
                        style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text('${c.students}')),
                    DataCell(_ScoreBadge(c.avgScore)),
                    DataCell(
                        Text('${c.chaptersDone} / ${c.chaptersTotal}')),
                  ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ===========================================================================
// Assignments
// ===========================================================================

class _AssignmentsPane extends StatefulWidget {
  const _AssignmentsPane({
    required this.classes,
    required this.submissions,
    required this.onAssign,
  });
  final List<_ClassRow> classes;
  final List<_SubmissionRow> submissions;
  final VoidCallback onAssign;

  @override
  State<_AssignmentsPane> createState() => _AssignmentsPaneState();
}

class _AssignmentsPaneState extends State<_AssignmentsPane> {
  String? _class;
  String? _chapter;
  String? _quiz;
  final _dueCtrl = TextEditingController();

  static const _chapters = [
    'Resources and Development',
    'Water Resources',
    'Agriculture',
    'Minerals and Energy',
    'Manufacturing Industries',
  ];
  static const _quizzes = [
    'Quiz: Map skills',
    'Quiz: Indian rivers',
    'Quiz: Climate zones',
    'Quiz: Soil types',
  ];

  @override
  void dispose() {
    _dueCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _PaneScaffold(
      children: [
        const _SectionTitle('Assignments',
            subtitle: 'Assign quizzes and chapters to a class'),
        const SizedBox(height: 20),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Create assignment',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: scheme.onSurface)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _formField(
                    label: 'Class',
                    child: DropdownButtonFormField<String>(
                      initialValue: _class,
                      isExpanded: true,
                      decoration: _decoration(context),
                      hint: const Text('Select class'),
                      items: [
                        for (final c in widget.classes)
                          DropdownMenuItem(value: c.name, child: Text(c.name)),
                      ],
                      onChanged: (v) => setState(() => _class = v),
                    ),
                  ),
                  _formField(
                    label: 'Chapter',
                    child: DropdownButtonFormField<String>(
                      initialValue: _chapter,
                      isExpanded: true,
                      decoration: _decoration(context),
                      hint: const Text('Select chapter'),
                      items: [
                        for (final c in _chapters)
                          DropdownMenuItem(value: c, child: Text(c)),
                      ],
                      onChanged: (v) => setState(() => _chapter = v),
                    ),
                  ),
                  _formField(
                    label: 'Quiz',
                    child: DropdownButtonFormField<String>(
                      initialValue: _quiz,
                      isExpanded: true,
                      decoration: _decoration(context),
                      hint: const Text('Select quiz'),
                      items: [
                        for (final q in _quizzes)
                          DropdownMenuItem(value: q, child: Text(q)),
                      ],
                      onChanged: (v) => setState(() => _quiz = v),
                    ),
                  ),
                  _formField(
                    label: 'Due date',
                    child: TextField(
                      controller: _dueCtrl,
                      decoration: _decoration(context).copyWith(
                        hintText: 'YYYY-MM-DD',
                        suffixIcon: const Icon(Icons.calendar_today, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: widget.onAssign,
                icon: const Icon(Icons.send, size: 18),
                label: const Text('Assign'),
                style: FilledButton.styleFrom(backgroundColor: AppTheme.seed),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Recent submissions',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: scheme.onSurface)),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 36,
                  headingTextStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                  columns: const [
                    DataColumn(label: Text('Student')),
                    DataColumn(label: Text('Class')),
                    DataColumn(label: Text('Score'), numeric: true),
                    DataColumn(label: Text('Submitted')),
                  ],
                  rows: [
                    for (final s in widget.submissions)
                      DataRow(cells: [
                        DataCell(Text(s.student,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600))),
                        DataCell(Text(s.className)),
                        DataCell(_ScoreBadge(s.score)),
                        DataCell(Text(s.submitted)),
                      ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _formField({required String label, required Widget child}) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 260,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant)),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }

  InputDecoration _decoration(BuildContext context) {
    return const InputDecoration(
      isDense: true,
      border: OutlineInputBorder(),
      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }
}

// ===========================================================================
// Students
// ===========================================================================

class _StudentsPane extends StatefulWidget {
  const _StudentsPane({required this.students});
  final List<_StudentRow> students;

  @override
  State<_StudentsPane> createState() => _StudentsPaneState();
}

class _StudentsPaneState extends State<_StudentsPane> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filtered = widget.students
        .where((s) =>
            _query.isEmpty ||
            s.name.toLowerCase().contains(_query.toLowerCase()) ||
            s.className.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return _PaneScaffold(
      children: [
        const _SectionTitle('Students',
            subtitle: 'Search and review individual student activity'),
        const SizedBox(height: 20),
        SizedBox(
          width: 360,
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              isDense: true,
              hintText: 'Search students or class…',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _Panel(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              for (int i = 0; i < filtered.length; i++) ...[
                if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                _StudentTile(student: filtered[i]),
              ],
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('No students match "$_query".',
                      style: TextStyle(color: scheme.onSurfaceVariant)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StudentTile extends StatelessWidget {
  const _StudentTile({required this.student});
  final _StudentRow student;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppTheme.seed.withValues(alpha: 0.15),
            child: Text(
              student.name.isNotEmpty ? student.name[0] : '?',
              style: const TextStyle(
                  color: AppTheme.seed, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student.name,
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: scheme.onSurface)),
                const SizedBox(height: 2),
                Text(student.className,
                    style: TextStyle(
                        fontSize: 12.5, color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text('Level ${student.level}',
                style: TextStyle(
                    fontSize: 13, color: scheme.onSurfaceVariant)),
          ),
          Expanded(
            flex: 2,
            child: Text(student.lastActive,
                style: TextStyle(
                    fontSize: 13, color: scheme.onSurfaceVariant)),
          ),
          _ScoreBadge(student.avgScore),
        ],
      ),
    );
  }
}

// ===========================================================================
// Licences
// ===========================================================================

class _LicencesPane extends StatelessWidget {
  const _LicencesPane({
    required this.seatsUsed,
    required this.seatsTotal,
    required this.onAddSeats,
    required this.onManage,
  });
  final int seatsUsed;
  final int seatsTotal;
  final VoidCallback onAddSeats;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ratio = seatsTotal == 0 ? 0.0 : seatsUsed / seatsTotal;
    return _PaneScaffold(
      children: [
        const _SectionTitle('Licences',
            subtitle: 'Seat usage and device deployment'),
        const SizedBox(height: 20),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Seat usage',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: scheme.onSurface)),
                  const Spacer(),
                  Text('$seatsUsed / $seatsTotal seats',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant)),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 14,
                  backgroundColor: scheme.surfaceContainerHighest,
                  valueColor: const AlwaysStoppedAnimation(AppTheme.seed),
                ),
              ),
              const SizedBox(height: 8),
              Text('${(ratio * 100).round()}% of licensed seats in use',
                  style: TextStyle(
                      fontSize: 12.5, color: scheme.onSurfaceVariant)),
              const SizedBox(height: 18),
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: onAddSeats,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add seats'),
                    style:
                        FilledButton.styleFrom(backgroundColor: AppTheme.seed),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: onManage,
                    icon: const Icon(Icons.settings_outlined, size: 18),
                    label: const Text('Manage'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _Panel(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.devices_other_outlined,
                  color: AppTheme.seed, size: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Multi-user, no-login shared-device install',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: scheme.onSurface)),
                    const SizedBox(height: 6),
                    Text(
                      'BhuGyan is licensed per seat but installs once per shared '
                      'device. Students pick a class profile on the device — no '
                      'individual logins required — so a single tablet in a '
                      'computer lab can serve a whole section.',
                      style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ===========================================================================
// Content
// ===========================================================================

class _CustomLayer {
  const _CustomLayer(this.name, this.description, this.enabled);
  final String name;
  final String description;
  final bool enabled;
  _CustomLayer copyWith(bool e) => _CustomLayer(name, description, e);
}

class _ContentPane extends StatefulWidget {
  const _ContentPane({required this.onToast});
  final ValueChanged<String> onToast;

  @override
  State<_ContentPane> createState() => _ContentPaneState();
}

class _ContentPaneState extends State<_ContentPane> {
  bool _statePackEnabled = true;

  List<_CustomLayer> _layers = const [
    _CustomLayer('Rajasthan district boundaries',
        'Administrative district outlines for Rajasthan', true),
    _CustomLayer('Thar desert extent',
        'Arid-zone overlay for environment chapters', true),
    _CustomLayer('State river network',
        'Major rivers and canals of the state', false),
    _CustomLayer('Crop pattern zones',
        'Kharif / Rabi cultivation regions', false),
    _CustomLayer('Mineral belts',
        'Local mining and mineral deposit areas', true),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return _PaneScaffold(
      children: [
        const _SectionTitle('Content',
            subtitle: 'Custom state content packs and map layers'),
        const SizedBox(height: 20),
        _Panel(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.seed.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.map_outlined,
                    color: AppTheme.seed, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Custom state content pack',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: scheme.onSurface)),
                    const SizedBox(height: 4),
                    Text('Rajasthan district layers',
                        style: TextStyle(
                            fontSize: 13, color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Switch(
                value: _statePackEnabled,
                activeThumbColor: AppTheme.seed,
                onChanged: (v) {
                  setState(() => _statePackEnabled = v);
                  widget.onToast(v
                      ? 'State pack enabled for all classes.'
                      : 'State pack disabled.');
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _Panel(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Custom layers',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: scheme.onSurface)),
              const SizedBox(height: 6),
              for (int i = 0; i < _layers.length; i++)
                Column(
                  children: [
                    if (i > 0)
                      Divider(height: 1, color: scheme.outlineVariant),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _layers[i].enabled && _statePackEnabled,
                      activeThumbColor: AppTheme.seed,
                      title: Text(_layers[i].name,
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface)),
                      subtitle: Text(_layers[i].description,
                          style: TextStyle(
                              fontSize: 12.5,
                              color: scheme.onSurfaceVariant)),
                      onChanged: _statePackEnabled
                          ? (v) {
                              setState(() {
                                _layers = [
                                  for (int j = 0; j < _layers.length; j++)
                                    j == i
                                        ? _layers[j].copyWith(v)
                                        : _layers[j],
                                ];
                              });
                            }
                          : null,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
