import 'dart:math';
import '../models/child.dart';
import '../models/learning_profile.dart';
import '../models/activity.dart';
import '../models/badge.dart';
import '../models/student.dart';
import '../models/session_result.dart';

/// Mock API — identical structure to the React api object.
/// Every method mirrors: GET /children/:id, etc.
/// Swap the body of each method for a Dio HTTP call when the backend is ready.
class MockApi {
  static Future<T> _delay<T>(T value, [int ms = 180]) async {
    await Future.delayed(Duration(milliseconds: ms));
    return value;
  }

  static const defaultChild = Child(
    id: 'c-001', name: 'Alex', age: 8, grade: 'Grade 3',
    buddy: 'milo', avatar: '🦊', joined: 'March 2026',
    streak: 7, stars: 120, adventuresDone: 23,
  );

  static Future<Child> getChild() => _delay(defaultChild);

  static Future<LearningProfile> getLearningProfile() => _delay(const LearningProfile(
    childId: 'c-001', updated: '12 Sept 2026',
    scores: {
      'reading': 46, 'writing': 61, 'listening': 52, 'speaking': 80,
      'memory': 58, 'attention': 78, 'problem': 64,
    },
    focus: 'reading',
    focusNote: "Let's spend a little more time building reading confidence. Short, daily word games are working well.",
    sources: ['8 activity sessions', 'Parent observations', 'Teacher observations'],
  ));

  static Future<Map<String, List<int>>> getProgress() => _delay({
    'reading':   [58, 64, 71, 79],
    'writing':   [52, 55, 61, 66],
    'listening': [50, 56, 62, 68],
    'speaking':  [74, 76, 79, 82],
    'memory':    [49, 54, 56, 62],
    'attention': [70, 73, 77, 81],
    'problem':   [55, 59, 62, 68],
  });

  static Future<List<AppBadge>> getBadges() => _delay(List<AppBadge>.from(kBadges));

  static Future<List<Student>> getStudents() => _delay(const [
    Student(id: 'c-001', name: 'Alex',  age: 8,  avatar: '🦊', grade: 'Grade 3', last: 'Today',     observed: true,  scores: {'reading':46,'writing':61,'memory':58,'attention':78,'speaking':80,'reasoning':75,'problem':64}),
    Student(id: 'c-002', name: 'Meera', age: 9,  avatar: '🐨', grade: 'Grade 3', last: 'Yesterday', observed: true,  scores: {'reading':74,'writing':52,'memory':70,'attention':60,'speaking':85,'reasoning':78,'problem':71}),
    Student(id: 'c-003', name: 'Rohan', age: 7,  avatar: '🐢', grade: 'Grade 2', last: '3 days ago', observed: false, scores: {'reading':58,'writing':49,'memory':63,'attention':44,'speaking':66,'reasoning':61,'problem':57}),
    Student(id: 'c-004', name: 'Zoya',  age: 8,  avatar: '🦋', grade: 'Grade 3', last: 'Today',     observed: true,  scores: {'reading':86,'writing':79,'memory':81,'attention':75,'speaking':88,'reasoning':84,'problem':80}),
    Student(id: 'c-005', name: 'Ishan', age: 10, avatar: '🐧', grade: 'Grade 4', last: '6 days ago', observed: false, scores: {'reading':63,'writing':57,'memory':52,'attention':68,'speaking':72,'reasoning':66,'problem':60}),
  ]);

  /// Recommendation engine — weakest domain first, then variety.
  /// Replace with POST /api/recommend for the ML service.
  static Future<Map<String, dynamic>> getRecommendations(LearningProfile profile) async {
    await Future.delayed(const Duration(milliseconds: 220));
    final ranked = List<Activity>.from(kActivities)
      ..sort((a, b) => (profile.scores[a.domain] ?? 70).compareTo(profile.scores[b.domain] ?? 70));
    final primary = ranked.firstWhere((a) => !a.locked, orElse: () => ranked[0]);
    return {
      'primary': primary,
      'next': ranked.where((a) => a.id != primary.id).take(4).toList(),
      'reason': 'Chosen because ${primary.domain} is this week\'s focus',
    };
  }

  /// Adaptive difficulty: nudge level by 1 based on last-session accuracy.
  static int nextLevel(int level, double accuracy) {
    if (accuracy >= 0.85) return min(5, level + 1);
    if (accuracy < 0.50)  return max(1, level - 1);
    return level;
  }

  static Future<void> postActivityResult(SessionResult result) async {
    await Future.delayed(const Duration(milliseconds: 150));
    // TODO: POST /sessions with result
  }

  static Future<void> postObservations(String kind, Map<String, int> answers) async {
    await Future.delayed(const Duration(milliseconds: 200));
    // TODO: POST /observations
  }
}

