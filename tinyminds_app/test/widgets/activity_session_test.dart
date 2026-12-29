import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tinyminds/models/session_result.dart';
import 'package:tinyminds/providers/activity_results_provider.dart';
import 'package:tinyminds/screens/child/activity_session_screen.dart';
import 'package:tinyminds/widgets/activities/task_reading.dart';
import 'package:tinyminds/widgets/activities/task_word_explorer.dart';

void main() {
  Widget createTestApp({required String activityId, required ProviderContainer container}) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ActivitySessionScreen(activityId: activityId),
                    ),
                  );
                },
                child: const Text('Start Activity'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  group('ActivitySessionScreen Widget & Navigation Tests', () {
    testWidgets('renders game widget for reading activities (story-quest and word-explorer)', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // 1. Test story-quest -> TaskReading
      await tester.pumpWidget(createTestApp(activityId: 'story-quest', container: container));
      await tester.pump();
      await tester.tap(find.text('Start Activity'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TaskReading), findsOneWidget);
      expect(find.text('Story Quest 📖'), findsOneWidget);
    });

    testWidgets('renders dedicated game widget for word-explorer', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(createTestApp(activityId: 'word-explorer', container: container));
      await tester.pump();
      await tester.tap(find.text('Start Activity'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(TaskWordExplorer), findsOneWidget);
      expect(find.text('Word Explorer'), findsOneWidget);
    });

    testWidgets('AppBar close button captures abandoned result and saves exactly once', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(createTestApp(activityId: 'word-explorer', container: container));
      await tester.pump();

      // Open session
      await tester.tap(find.text('Start Activity'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Tap AppBar close icon
      final closeButton = find.byIcon(Icons.close_rounded);
      expect(closeButton, findsOneWidget);
      await tester.tap(closeButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final history = container.read(activityResultsProvider);
      expect(history.length, 1);
      final abandoned = history.first;
      expect(abandoned.completionStatus, ActivityCompletionStatus.abandoned);
      expect(abandoned.activityId, 'word-explorer');
      expect(abandoned.domain, 'reading');
      expect(abandoned.durationSeconds, greaterThanOrEqualTo(0));

      // Screen has popped back to root
      expect(find.text('Start Activity'), findsOneWidget);
    });

    testWidgets('Android system Back navigation triggers PopScope and records abandoned session', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(createTestApp(activityId: 'word-explorer', container: container));
      await tester.pump();

      // Open session
      await tester.tap(find.text('Start Activity'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Simulate Android system back navigation via tester.binding.handlePopRoute()
      final popHandled = await tester.binding.handlePopRoute();
      expect(popHandled, isTrue);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final history = container.read(activityResultsProvider);
      expect(history.length, 1);
      expect(history.first.completionStatus, ActivityCompletionStatus.abandoned);

      // Verify screen has safely popped back without loop
      expect(find.text('Start Activity'), findsOneWidget);
    });

    testWidgets('Completed activity is stored exactly once in activityResultsProvider', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(createTestApp(activityId: 'story-quest', container: container));
      await tester.pump();

      // Open session
      await tester.tap(find.text('Start Activity'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Simulate onComplete from game widget
      final taskFinder = find.byType(TaskReading);
      expect(taskFinder, findsOneWidget);
      final taskWidget = tester.widget<TaskReading>(taskFinder);

      final completedResult = ActivityResult(
        id: 'completed-1',
        activityId: 'story-quest',
        domain: 'reading',
        startedAt: DateTime.now().toUtc().subtract(const Duration(seconds: 40)),
        endedAt: DateTime.now().toUtc(),
        totalItems: 3,
        correctCount: 3,
        firstTryCorrectCount: 3,
        wrongCount: 0,
      );

      taskWidget.onComplete(completedResult);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify that finish view is visible
      expect(find.text('Quest Complete! 🎉'), findsOneWidget);

      // Verify stored exactly once in history
      final history = container.read(activityResultsProvider);
      expect(history.length, 1);
      expect(history.first.completionStatus, ActivityCompletionStatus.completed);
      expect(history.first.correctCount, 3);

      // Verify that exiting after completion does not re-save as abandoned
      final closeButton = find.byIcon(Icons.close_rounded);
      await tester.tap(closeButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(container.read(activityResultsProvider).length, 1);
      expect(container.read(activityResultsProvider).first.completionStatus, ActivityCompletionStatus.completed);
    });

    testWidgets('Finish view displays genuine stats from completed result', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(createTestApp(activityId: 'story-quest', container: container));
      await tester.pump();

      // Open session
      await tester.tap(find.text('Start Activity'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final taskFinder = find.byType(TaskReading);
      final taskWidget = tester.widget<TaskReading>(taskFinder);

      final testResult = ActivityResult(
        id: 'stats-test',
        activityId: 'story-quest',
        domain: 'reading',
        startedAt: DateTime.now().toUtc().subtract(const Duration(seconds: 75)),
        endedAt: DateTime.now().toUtc(),
        durationSeconds: 75,
        totalItems: 3,
        correctCount: 3,
        firstTryCorrectCount: 2,
        wrongCount: 1,
      );

      taskWidget.onComplete(testResult);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Check genuine stats
      expect(find.text('Quest Complete! 🎉'), findsOneWidget);
      expect(find.text('1m 15s'), findsOneWidget);
      expect(find.text('3/3'), findsOneWidget);
      expect(find.text('100.0%'), findsOneWidget);
      expect(find.text('75.0%'), findsOneWidget);
    });
  });
}
