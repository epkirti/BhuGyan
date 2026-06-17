// Behavioural verification for the stakeholder entitlements and the swipeable
// Fact of the day. Unlike the screenshot harness (which only proves screens
// render), this asserts the actual per-plan feature gating and swipe logic.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ncert_geo_explorer/models/entitlements.dart';
import 'package:ncert_geo_explorer/models/user_profile.dart';
import 'package:ncert_geo_explorer/widgets/fact_of_the_day.dart';

/// The exact gated-feature set each plan should expose, transcribed from the
/// "Plans & Features" PDF. Core/ungated features (map, chapter quizzes, etc.)
/// are not in the Feature enum so they don't appear here.
final Map<Plan, Set<Feature>> _expected = {
  Plan.free: {
    Feature.leaderboard,
  },
  Plan.student: {
    Feature.mixedMock,
    Feature.answerExplanations,
    Feature.bookmarks,
    Feature.notes,
    Feature.exportPdf,
    Feature.studyReminders,
    Feature.parentProgress,
    Feature.leaderboard,
  },
  Plan.aspirantPro: {
    Feature.mixedMock,
    Feature.answerExplanations,
    Feature.bookmarks,
    Feature.notes,
    Feature.exportPdf,
    Feature.studyReminders,
    Feature.crossClassMock,
    Feature.fullMockExam,
    Feature.pyqQuestions,
    Feature.analytics,
    Feature.flashcards,
    Feature.prelimsTags,
    Feature.leaderboard,
  },
  Plan.educator: {
    Feature.mixedMock,
    Feature.answerExplanations,
    Feature.bookmarks,
    Feature.notes,
    Feature.exportPdf,
    Feature.studyReminders,
    Feature.customQuizBuilder,
    Feature.presentationMode,
    Feature.annotate,
    Feature.assignQuiz,
    Feature.scheduler,
    Feature.exportHandout,
    Feature.customLayerEditor,
    Feature.parentProgress,
    Feature.leaderboard,
  },
  Plan.institutional: {
    // Everything EXCEPT studyReminders (Institutional shows "-" in the PDF).
    Feature.mixedMock,
    Feature.answerExplanations,
    Feature.bookmarks,
    Feature.notes,
    Feature.exportPdf,
    Feature.customQuizBuilder,
    Feature.crossClassMock,
    Feature.fullMockExam,
    Feature.pyqQuestions,
    Feature.analytics,
    Feature.flashcards,
    Feature.prelimsTags,
    Feature.presentationMode,
    Feature.annotate,
    Feature.assignQuiz,
    Feature.scheduler,
    Feature.exportHandout,
    Feature.customLayerEditor,
    Feature.parentProgress,
    Feature.adminDashboard,
    Feature.customStateContent,
    Feature.multiUserInstall,
    Feature.leaderboard,
  },
};

void main() {
  group('Entitlements match the Plans & Features matrix', () {
    for (final plan in Plan.values) {
      test('${plan.label} exposes exactly the right features', () {
        final ent = Entitlements.forPlan(plan, Persona.student);
        final got = {
          for (final f in Feature.values)
            if (ent.can(f)) f,
        };
        expect(got, _expected[plan],
            reason: 'Plan ${plan.label} feature set diverged from the PDF.');
      });
    }

    test('class access policy is correct per plan', () {
      expect(Entitlements.forPlan(Plan.free, Persona.student).canOpenAllClasses,
          isFalse);
      expect(
          Entitlements.forPlan(Plan.student, Persona.student).canOpenAllClasses,
          isFalse);
      expect(
          Entitlements.forPlan(Plan.aspirantPro, Persona.aspirant)
              .canOpenAllClasses,
          isTrue);
      expect(
          Entitlements.forPlan(Plan.educator, Persona.teacher)
              .canOpenAllClasses,
          isTrue);
      expect(
          Entitlements.forPlan(Plan.institutional, Persona.teacher)
              .canOpenAllClasses,
          isTrue);
    });

    test('minPlanFor points each feature at its cheapest unlocking plan', () {
      expect(Entitlements.minPlanFor(Feature.bookmarks), Plan.student);
      expect(Entitlements.minPlanFor(Feature.flashcards), Plan.aspirantPro);
      expect(Entitlements.minPlanFor(Feature.assignQuiz), Plan.educator);
      expect(Entitlements.minPlanFor(Feature.adminDashboard),
          Plan.institutional);
      expect(Entitlements.minPlanFor(Feature.leaderboard), Plan.free);
    });
  });

  group('Swipeable Fact of the day', () {
    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(padding: EdgeInsets.all(14), child: FactOfTheDay()),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('renders a deck with a counter starting at 1', (tester) async {
      await pump(tester);
      expect(find.text('Fact of the day'), findsOneWidget);
      // Counter reads "1/N" on first card.
      expect(find.textContaining('1/'), findsOneWidget);
    });

    testWidgets('swiping left advances to the next fact', (tester) async {
      await pump(tester);
      final page = find.byType(PageView);
      expect(page, findsOneWidget);
      await tester.drag(page, const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.textContaining('2/'), findsOneWidget);
    });

    testWidgets('the deck holds more than one distinct fact', (tester) async {
      await pump(tester);
      // If there were only one fact the counter would be hidden; assert the
      // multi-card affordance is present.
      expect(find.textContaining('/'), findsOneWidget);
    });
  });
}
