class LearningProfile {
  final String childId;
  final String updated;
  final Map<String, int> scores;
  final String focus;
  final String focusNote;
  final List<String> sources;

  const LearningProfile({
    required this.childId, required this.updated, required this.scores,
    required this.focus, required this.focusNote, required this.sources,
  });

  LearningProfile copyWith({Map<String, int>? scores, String? focus, String? updated}) => LearningProfile(
    childId: childId, updated: updated ?? this.updated,
    scores: scores ?? this.scores, focus: focus ?? this.focus,
    focusNote: focusNote, sources: sources,
  );
}
