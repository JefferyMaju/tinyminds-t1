class SessionResult {
  final String activityId;
  final String domain;
  final double accuracy;
  final int taskCount;
  final DateTime completedAt;

  const SessionResult({
    required this.activityId, required this.domain,
    required this.accuracy, required this.taskCount, required this.completedAt,
  });
}
