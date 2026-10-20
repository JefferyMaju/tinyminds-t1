class Student {
  final String id;
  final String name;
  final int age;
  final String avatar;
  final String grade;
  final String last;
  final Map<String, int> scores;
  final bool observed;

  const Student({
    required this.id, required this.name, required this.age,
    required this.avatar, required this.grade, required this.last,
    required this.scores, required this.observed,
  });

  Student copyWith({bool? observed}) => Student(
    id: id, name: name, age: age, avatar: avatar, grade: grade,
    last: last, scores: scores, observed: observed ?? this.observed,
  );
}
