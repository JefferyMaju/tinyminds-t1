import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tinyminds/screens/child/activity_session_screen.dart';
import 'package:tinyminds/widgets/activities/task_memory.dart';
import 'package:tinyminds/widgets/activities/task_sequence_star.dart';
import 'package:tinyminds/widgets/activities/task_writing.dart';
import 'package:tinyminds/widgets/activities/task_letter_tracer.dart';
import 'package:tinyminds/widgets/activities/task_listening.dart';
import 'package:tinyminds/widgets/activities/task_listen_catch.dart';
import 'package:tinyminds/widgets/activities/task_speaking.dart';
import 'package:tinyminds/widgets/activities/task_rhyme_hero.dart';
import 'package:tinyminds/widgets/activities/task_word_explorer.dart';
import 'package:tinyminds/widgets/activities/task_reading.dart';

void main() {
  Widget buildAppWithActivity(String activityId) {
    return ProviderScope(
      child: MaterialApp(
        home: ActivitySessionScreen(activityId: activityId),
      ),
    );
  }

  group('Activity Routing & Differentiation Tests', () {
    testWidgets('memory-quest routes to TaskMemory', (tester) async {
      await tester.pumpWidget(buildAppWithActivity('memory-quest'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TaskMemory), findsOneWidget);
      expect(find.byType(TaskSequenceStar), findsNothing);
    });

    testWidgets('sequence-star routes to TaskSequenceStar', (tester) async {
      await tester.pumpWidget(buildAppWithActivity('sequence-star'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TaskSequenceStar), findsOneWidget);
      expect(find.byType(TaskMemory), findsNothing);
    });

    testWidgets('sound-detective routes to TaskListening', (tester) async {
      await tester.pumpWidget(buildAppWithActivity('sound-detective'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TaskListening), findsOneWidget);
      expect(find.byType(TaskListenCatch), findsNothing);
    });

    testWidgets('listen-catch routes to TaskListenCatch', (tester) async {
      await tester.pumpWidget(buildAppWithActivity('listen-catch'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TaskListenCatch), findsOneWidget);
      expect(find.byType(TaskListening), findsNothing);
    });

    testWidgets('talk-time routes to TaskSpeaking', (tester) async {
      await tester.pumpWidget(buildAppWithActivity('talk-time'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TaskSpeaking), findsOneWidget);
      expect(find.byType(TaskRhymeHero), findsNothing);
    });

    testWidgets('rhyme-hero routes to TaskRhymeHero', (tester) async {
      await tester.pumpWidget(buildAppWithActivity('rhyme-hero'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TaskRhymeHero), findsOneWidget);
      expect(find.byType(TaskSpeaking), findsNothing);
    });

    testWidgets('word-builder routes to TaskWriting', (tester) async {
      await tester.pumpWidget(buildAppWithActivity('word-builder'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TaskWriting), findsOneWidget);
      expect(find.byType(TaskLetterTracer), findsNothing);
    });

    testWidgets('letter-tracer routes to TaskLetterTracer', (tester) async {
      await tester.pumpWidget(buildAppWithActivity('letter-tracer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TaskLetterTracer), findsOneWidget);
      expect(find.byType(TaskWriting), findsNothing);
    });

    testWidgets('word-explorer routes to TaskWordExplorer', (tester) async {
      await tester.pumpWidget(buildAppWithActivity('word-explorer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TaskWordExplorer), findsOneWidget);
      expect(find.byType(TaskReading), findsNothing);
    });

    testWidgets('story-quest routes to TaskReading', (tester) async {
      await tester.pumpWidget(buildAppWithActivity('story-quest'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TaskReading), findsOneWidget);
      expect(find.byType(TaskWordExplorer), findsNothing);
    });
  });
}
