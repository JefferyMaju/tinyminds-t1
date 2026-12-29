import 'package:flutter_test/flutter_test.dart';
import 'package:tinyminds/models/session_result.dart';

void main() {
  group('ActivityResult Model Tests', () {
    test('first-try correctness vs eventual correctness', () {
      final started = DateTime.utc(2026, 10, 24, 12, 0, 0);
      final ended = DateTime.utc(2026, 10, 24, 12, 2, 0);

      // Scenario: 3 items. Item 1 correct on 1st try; Item 2 correct on 3rd try (2 wrong attempts); Item 3 correct on 1st try.
      final result = ActivityResult(
        id: 'test-1',
        activityId: 'word-explorer',
        domain: 'reading',
        startedAt: started,
        endedAt: ended,
        totalItems: 3,
        correctCount: 3,
        firstTryCorrectCount: 2,
        wrongCount: 2,
        attemptsPerItem: [1, 3, 1],
      );

      expect(result.correctCount, 3);
      expect(result.firstTryCorrectCount, 2);
      expect(result.wrongCount, 2);
      expect(result.accuracyPercent, 100.0);
      expect(result.firstTryAccuracyPercent, 66.7);
      expect(result.attemptEfficiencyPercent, 60.0); // 3 / (3 + 2) * 100 = 60.0%
      expect(result.efficiencyPercent, 60.0);
      expect(result.averageAttemptsPerItem, 1.67);
      expect(result.durationSeconds, 120);
      expect(result.isCompleted, isTrue);
    });

    test('attemptEfficiencyPercent distinguishes accuracy from efficiency across attempt profiles', () {
      final now = DateTime.utc(2026, 10, 24, 12, 0, 0);

      // Scenario A: 3 items, all correct on first try
      final perfect = ActivityResult(
        id: 'perfect',
        activityId: 'sound-detective',
        domain: 'listening',
        startedAt: now,
        endedAt: now.add(const Duration(seconds: 30)),
        totalItems: 3,
        correctCount: 3,
        firstTryCorrectCount: 3,
        wrongCount: 0,
      );
      expect(perfect.accuracyPercent, 100.0);
      expect(perfect.attemptEfficiencyPercent, 100.0);

      // Scenario B: 3 items, one wrong attempt before correct answer
      final oneWrong = ActivityResult(
        id: 'one-wrong',
        activityId: 'sound-detective',
        domain: 'listening',
        startedAt: now,
        endedAt: now.add(const Duration(seconds: 45)),
        totalItems: 3,
        correctCount: 3,
        firstTryCorrectCount: 2,
        wrongCount: 1,
      );
      expect(oneWrong.accuracyPercent, 100.0);
      expect(oneWrong.attemptEfficiencyPercent, 75.0); // 3 / (3 + 1) * 100 = 75.0%

      // Scenario C: 3 items, multiple wrong attempts before correct answers
      final multiWrong = ActivityResult(
        id: 'multi-wrong',
        activityId: 'word-builder',
        domain: 'writing',
        startedAt: now,
        endedAt: now.add(const Duration(seconds: 60)),
        totalItems: 3,
        correctCount: 3,
        firstTryCorrectCount: 1,
        wrongCount: 3,
      );
      expect(multiWrong.accuracyPercent, 100.0);
      expect(multiWrong.attemptEfficiencyPercent, 50.0); // 3 / (3 + 3) * 100 = 50.0%

      // Scenario D: Partial completion with wrong attempts
      final partial = ActivityResult(
        id: 'partial',
        activityId: 'word-builder',
        domain: 'writing',
        startedAt: now,
        endedAt: now.add(const Duration(seconds: 40)),
        totalItems: 3,
        correctCount: 2,
        firstTryCorrectCount: 1,
        wrongCount: 2,
      );
      expect(partial.accuracyPercent, 66.7); // 2 / 3 * 100 = 66.7%
      expect(partial.attemptEfficiencyPercent, 50.0); // 2 / (2 + 2) * 100 = 50.0%

      // Scenario E: Zero attempts safety
      final zeroAttempts = ActivityResult(
        id: 'zero',
        activityId: 'sound-detective',
        domain: 'listening',
        startedAt: now,
        endedAt: now,
        totalItems: 3,
        correctCount: 0,
        wrongCount: 0,
      );
      expect(zeroAttempts.attemptEfficiencyPercent, 0.0);
    });

    test('Speaking accuracy is not applicable and returns null', () {
      final started = DateTime.utc(2026, 10, 24, 12, 0, 0);
      final ended = DateTime.utc(2026, 10, 24, 12, 1, 15);

      final result = ActivityResult(
        id: 'test-speaking',
        activityId: 'talk-time',
        domain: 'speaking',
        startedAt: started,
        endedAt: ended,
        totalItems: 3,
        correctCount: 0,
        firstTryCorrectCount: 0,
        wrongCount: 0,
        attemptsPerItem: null,
        domainData: {
          'promptsAttempted': 3,
          'micInteractionCount': 4,
          'recordingStartedCount': 3,
          'recordingCompletedCount': 3,
          'permissionStatus': 'granted',
          'permissionDenied': false,
        },
      );

      // Verify that speech accuracy is not evaluable and never implied
      expect(result.accuracyPercent, isNull);
      expect(result.firstTryAccuracyPercent, isNull);
      expect(result.correctCount, 0);
      expect(result.wrongCount, 0);
      expect(result.micEngagementRate, 1.0);
      expect(result.domainData['micInteractionCount'], 4);
      expect(result.domainData['recordingStartedCount'], 3);
      expect(result.domainData['recordingCompletedCount'], 3);
    });

    test('Speaking engagement with permission denial does not count as recording', () {
      final started = DateTime.utc(2026, 10, 24, 12, 0, 0);
      final ended = DateTime.utc(2026, 10, 24, 12, 1, 0);

      final result = ActivityResult(
        id: 'test-speaking-denied',
        activityId: 'talk-time',
        domain: 'speaking',
        startedAt: started,
        endedAt: ended,
        totalItems: 3,
        correctCount: 0,
        firstTryCorrectCount: 0,
        wrongCount: 0,
        domainData: {
          'promptsAttempted': 3,
          'micInteractionCount': 3,
          'recordingStartedCount': 0,
          'recordingCompletedCount': 0,
          'permissionStatus': 'denied',
          'permissionDenied': true,
        },
      );

      expect(result.accuracyPercent, isNull);
      expect(result.micEngagementRate, 0.0);
      expect(result.domainData['micInteractionCount'], 3);
      expect(result.domainData['recordingStartedCount'], 0);
      expect(result.domainData['permissionDenied'], isTrue);
    });

    test('Memory metrics: pair completion rate vs matching efficiency with zero-division safety', () {
      final started = DateTime.utc(2026, 10, 24, 12, 0, 0);
      final ended = DateTime.utc(2026, 10, 24, 12, 2, 0);

      final result = ActivityResult(
        id: 'test-memory',
        activityId: 'memory-quest',
        domain: 'memory',
        startedAt: started,
        endedAt: ended,
        totalItems: 3,
        correctCount: 3,
        firstTryCorrectCount: 0,
        wrongCount: 4,
        attemptsPerItem: null,
        domainData: {
          'totalFlips': 14,
          'totalPairAttempts': 7,
          'pairsMatched': 3,
          'wrongMatches': 4,
          'gameResets': 0,
        },
      );

      // Pair completion rate: 3 / 3 = 100.0%
      expect(result.accuracyPercent, 100.0);
      // Matching efficiency: 3 / 7 = 42.9%
      expect(result.matchSuccessRate, 42.9);
      expect(result.attemptsPerItem, isNull);
      expect(result.firstTryAccuracyPercent, isNull);

      // Zero-division safety test: handles missing or 0 attempts safely
      final zeroAttemptsResult = ActivityResult(
        id: 'test-mem-zero',
        activityId: 'memory-quest',
        domain: 'memory',
        startedAt: started,
        endedAt: ended,
        totalItems: 3,
        correctCount: 0,
        domainData: {
          'totalPairAttempts': 0,
        },
      );
      expect(zeroAttemptsResult.matchSuccessRate, 0.0);

      // Missing domainData key test: handles gracefully without crashing
      final missingKeyResult = ActivityResult(
        id: 'test-mem-missing',
        activityId: 'memory-quest',
        domain: 'memory',
        startedAt: started,
        endedAt: ended,
        totalItems: 3,
        correctCount: 1,
        domainData: const {},
      );
      expect(missingKeyResult.matchSuccessRate, 0.0);
    });

    test('Nullable per-item attempts preserves unattempted items as null', () {
      final started = DateTime.utc(2026, 10, 24, 12, 0, 0);
      final ended = DateTime.utc(2026, 10, 24, 12, 1, 0);

      final result = ActivityResult(
        id: 'test-abandoned-partial',
        activityId: 'word-explorer',
        domain: 'reading',
        startedAt: started,
        endedAt: ended,
        completionStatus: ActivityCompletionStatus.abandoned,
        totalItems: 3,
        correctCount: 1,
        firstTryCorrectCount: 1,
        wrongCount: 1,
        attemptsPerItem: [2, 1, null],
      );

      expect(result.attemptsPerItem, [2, 1, null]);
      // Average should average only non-null entries: (2 + 1) / 2 = 1.5
      expect(result.averageAttemptsPerItem, 1.5);
      expect(result.isCompleted, isFalse);
      expect(result.completedAt, isNull);
    });

    test('Abandoned session records exact non-null elapsed duration', () {
      final started = DateTime.utc(2026, 10, 24, 12, 0, 0);
      final ended = DateTime.utc(2026, 10, 24, 12, 0, 48);

      final result = ActivityResult(
        id: 'test-abandon-duration',
        activityId: 'memory-quest',
        domain: 'memory',
        startedAt: started,
        endedAt: ended,
        completionStatus: ActivityCompletionStatus.abandoned,
        totalItems: 3,
        correctCount: 1,
      );

      expect(result.durationSeconds, 48);
      expect(result.isCompleted, isFalse);
      expect(result.completedAt, isNull);
      expect(result.endedAt, ended);
    });

    test('Writing distinguishes wrong arrangements from total tile placements', () {
      final started = DateTime.utc(2026, 10, 24, 12, 0, 0);
      final ended = DateTime.utc(2026, 10, 24, 12, 2, 0);

      final result = ActivityResult(
        id: 'test-writing',
        activityId: 'magic-letters',
        domain: 'writing',
        startedAt: started,
        endedAt: ended,
        totalItems: 3,
        correctCount: 3,
        firstTryCorrectCount: 2,
        wrongCount: 1,
        attemptsPerItem: [1, 2, 1],
        domainData: {
          'wordsCompleted': 3,
          'wrongArrangements': 1,
          'totalTilePlacements': 14,
        },
      );

      expect(result.correctCount, 3);
      expect(result.firstTryCorrectCount, 2);
      expect(result.wrongCount, 1);
      expect(result.domainData['wrongArrangements'], 1);
      expect(result.domainData['totalTilePlacements'], 14);
    });

    test('Full JSON serialization round-trip with UTC dates and nulls', () {
      final started = DateTime.utc(2026, 10, 24, 17, 32, 10);
      final ended = DateTime.utc(2026, 10, 24, 17, 34, 42);

      final original = ActivityResult(
        id: 'uuid-1234',
        activityId: 'sound-detective',
        domain: 'listening',
        difficultyLevel: 1,
        startedAt: started,
        endedAt: ended,
        completionStatus: ActivityCompletionStatus.completed,
        totalItems: 3,
        correctCount: 3,
        firstTryCorrectCount: 1,
        wrongCount: 3,
        attemptsPerItem: [1, 3, 2],
        domainData: {
          'initialAudioPlays': 3,
          'audioReplaysTotal': 2,
          'totalAudioPlays': 5,
          'replaysPerQuestion': [0, 1, 1],
        },
      );

      final json = original.toJson();
      expect(json['id'], 'uuid-1234');
      expect(json['startedAt'], '2026-10-24T17:32:10.000Z');
      expect(json['endedAt'], '2026-10-24T17:34:42.000Z');
      expect(json['durationSeconds'], 152);
      expect(json['completionStatus'], 'completed');
      expect(json['attemptsPerItem'], [1, 3, 2]);

      final restored = ActivityResult.fromJson(json);
      expect(restored.id, original.id);
      expect(restored.activityId, original.activityId);
      expect(restored.domain, original.domain);
      expect(restored.difficultyLevel, original.difficultyLevel);
      expect(restored.startedAt, original.startedAt);
      expect(restored.endedAt, original.endedAt);
      expect(restored.durationSeconds, original.durationSeconds);
      expect(restored.completionStatus, original.completionStatus);
      expect(restored.totalItems, original.totalItems);
      expect(restored.correctCount, original.correctCount);
      expect(restored.firstTryCorrectCount, original.firstTryCorrectCount);
      expect(restored.wrongCount, original.wrongCount);
      expect(restored.attemptsPerItem, original.attemptsPerItem);
      expect(restored.domainData['initialAudioPlays'], 3);
      expect(restored.domainData['audioReplaysTotal'], 2);
    });

    test('SessionResult typedef alias works identically', () {
      final started = DateTime.utc(2026, 10, 24, 12, 0, 0);
      final ended = DateTime.utc(2026, 10, 24, 12, 1, 0);

      final SessionResult session = ActivityResult(
        id: 'alias-test',
        activityId: 'word-explorer',
        domain: 'reading',
        startedAt: started,
        endedAt: ended,
      );

      expect(session, isA<ActivityResult>());
      expect(session.id, 'alias-test');
    });
  });
}
