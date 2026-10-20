class Child {
  final String id;
  final String name;
  final int age;
  final String grade;
  final String buddy;
  final String avatar;
  final String joined;
  final int streak;
  final int stars;
  final int adventuresDone;

  const Child({
    required this.id, required this.name, required this.age,
    required this.grade, required this.buddy, required this.avatar,
    required this.joined, required this.streak, required this.stars,
    required this.adventuresDone,
  });

  Child copyWith({String? name, int? age, String? buddy, int? stars, int? streak, int? adventuresDone}) => Child(
    id: id, name: name ?? this.name, age: age ?? this.age,
    grade: grade, buddy: buddy ?? this.buddy, avatar: avatar,
    joined: joined, streak: streak ?? this.streak,
    stars: stars ?? this.stars, adventuresDone: adventuresDone ?? this.adventuresDone,
  );
}
