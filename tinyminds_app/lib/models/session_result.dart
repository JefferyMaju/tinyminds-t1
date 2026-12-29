enum ActivityCompletionStatus { completed, abandoned }

class ActivityResult {
  final String id;
  final String activityId;
  final String domain;
  final int difficultyLevel;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSeconds;
  final ActivityCompletionStatus completionStatus;
  final int totalItems;
  final int correctCount;
  final int firstTryCorrectCount;
  final int wrongCount;
  final List<int?>? attemptsPerItem;
  final Map<String, dynamic> domainData;

  ActivityResult({
    required this.id,
    required this.activityId,
    required this.domain,
    this.difficultyLevel = 1,
    required this.startedAt,
    required this.endedAt,
    int? durationSeconds,
    this.completionStatus = ActivityCompletionStatus.completed,
    this.totalItems = 0,
    this.correctCount = 0,
    this.firstTryCorrectCount = 0,
    this.wrongCount = 0,
    this.attemptsPerItem,
    this.domainData = const {},
  }) : durationSeconds = durationSeconds ?? endedAt.difference(startedAt).inSeconds;

  bool get isCompleted => completionStatus == ActivityCompletionStatus.completed;

  DateTime? get completedAt => isCompleted ? endedAt : null;

  /// Accuracy percentage for evaluable domains (Reading, Writing, Listening, Memory).
  /// For Memory: Represents pair completion rate: (pairsMatched / totalItems) * 100.
  /// Returns `null` for Speaking (or when totalItems == 0) to prevent false evaluation.
  double? get accuracyPercent {
    if (domain == 'speaking' || totalItems == 0) return null;
    final percent = (correctCount / totalItems) * 100;
    return double.parse(percent.toStringAsFixed(1));
  }

  /// First-try accuracy rate for Reading, Writing, Listening.
  /// Returns `null` for Speaking and Memory.
  double? get firstTryAccuracyPercent {
    if (domain == 'speaking' || domain == 'memory' || totalItems == 0) return null;
    final percent = (firstTryCorrectCount / totalItems) * 100;
    return double.parse(percent.toStringAsFixed(1));
  }

  /// Memory matching efficiency rate: pairsMatched / totalPairAttempts.
  /// Reads explicit domainData['totalPairAttempts'] value. Returns null for non-memory domains.
  /// Safely handles missing or zero attempts.
  double? get matchSuccessRate {
    if (domain != 'memory') return null;
    final rawAttempts = domainData['totalPairAttempts'];
    if (rawAttempts is! int || rawAttempts <= 0) return 0.0;
    final rate = (correctCount / rawAttempts) * 100;
    return double.parse(rate.toStringAsFixed(1));
  }

  /// Attempt-based efficiency percentage: correctCount / (correctCount + wrongCount) * 100.
  /// Accurately reflects failed attempts across discrete-choice or arrangement activities.
  /// For Memory: uses matchSuccessRate.
  /// Returns `null` for Speaking (or when total attempts == 0).
  double? get attemptEfficiencyPercent {
    if (domain == 'speaking') return null;
    if (domain == 'memory') {
      return matchSuccessRate;
    }
    final totalAttempts = correctCount + wrongCount;
    if (totalAttempts == 0) return 0.0;
    final percent = (correctCount / totalAttempts) * 100;
    return double.parse(percent.toStringAsFixed(1));
  }

  /// Alias for attemptEfficiencyPercent
  double? get efficiencyPercent => attemptEfficiencyPercent;

  /// Average attempts per attempted item. Safely filters out null (unattempted) entries.
  double? get averageAttemptsPerItem {
    if (attemptsPerItem == null || attemptsPerItem!.isEmpty) return null;
    final attempted = attemptsPerItem!.whereType<int>().toList();
    if (attempted.isEmpty) return null;
    final sum = attempted.reduce((a, b) => a + b);
    return double.parse((sum / attempted.length).toStringAsFixed(2));
  }

  /// Speaking engagement rate: successfully started recordings divided by totalItems.
  double? get micEngagementRate {
    if (domain != 'speaking' || totalItems == 0) return null;
    final started = domainData['recordingStartedCount'];
    if (started is! int || started <= 0) return 0.0;
    final rate = started / totalItems;
    return double.parse(rate.toStringAsFixed(2));
  }

  ActivityResult copyWith({
    String? id,
    String? activityId,
    String? domain,
    int? difficultyLevel,
    DateTime? startedAt,
    DateTime? endedAt,
    int? durationSeconds,
    ActivityCompletionStatus? completionStatus,
    int? totalItems,
    int? correctCount,
    int? firstTryCorrectCount,
    int? wrongCount,
    List<int?>? attemptsPerItem,
    Map<String, dynamic>? domainData,
  }) {
    return ActivityResult(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      domain: domain ?? this.domain,
      difficultyLevel: difficultyLevel ?? this.difficultyLevel,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      completionStatus: completionStatus ?? this.completionStatus,
      totalItems: totalItems ?? this.totalItems,
      correctCount: correctCount ?? this.correctCount,
      firstTryCorrectCount: firstTryCorrectCount ?? this.firstTryCorrectCount,
      wrongCount: wrongCount ?? this.wrongCount,
      attemptsPerItem: attemptsPerItem ?? this.attemptsPerItem,
      domainData: domainData ?? this.domainData,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'activityId': activityId,
      'domain': domain,
      'difficultyLevel': difficultyLevel,
      'startedAt': startedAt.toUtc().toIso8601String(),
      'endedAt': endedAt.toUtc().toIso8601String(),
      'durationSeconds': durationSeconds,
      'completionStatus': completionStatus.name,
      'totalItems': totalItems,
      'correctCount': correctCount,
      'firstTryCorrectCount': firstTryCorrectCount,
      'wrongCount': wrongCount,
      'attemptsPerItem': attemptsPerItem,
      'domainData': domainData,
    };
  }

  factory ActivityResult.fromJson(Map<String, dynamic> json) {
    final startedAt = DateTime.parse(json['startedAt'] as String).toUtc();
    final endedAt = DateTime.parse(json['endedAt'] as String).toUtc();

    return ActivityResult(
      id: json['id'] as String,
      activityId: json['activityId'] as String,
      domain: json['domain'] as String,
      difficultyLevel: json['difficultyLevel'] as int? ?? 1,
      startedAt: startedAt,
      endedAt: endedAt,
      durationSeconds: json['durationSeconds'] as int? ?? endedAt.difference(startedAt).inSeconds,
      completionStatus: ActivityCompletionStatus.values.firstWhere(
        (e) => e.name == json['completionStatus'],
        orElse: () => ActivityCompletionStatus.abandoned,
      ),
      totalItems: json['totalItems'] as int? ?? 0,
      correctCount: json['correctCount'] as int? ?? 0,
      firstTryCorrectCount: json['firstTryCorrectCount'] as int? ?? 0,
      wrongCount: json['wrongCount'] as int? ?? 0,
      attemptsPerItem: (json['attemptsPerItem'] as List<dynamic>?)
          ?.map((e) => e as int?)
          .toList(),
      domainData: Map<String, dynamic>.from(json['domainData'] as Map? ?? {}),
    );
  }
}

typedef SessionResult = ActivityResult;

