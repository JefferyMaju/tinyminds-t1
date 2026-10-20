class AppBadge {
  final String id;
  final String title;
  final String icon;
  final int color;
  final bool earned;
  final String how;

  const AppBadge({required this.id, required this.title, required this.icon,
               required this.color, required this.earned, required this.how});

  AppBadge copyWith({bool? earned}) => AppBadge(id: id, title: title, icon: icon, color: color, earned: earned ?? this.earned, how: how);
}

const kBadges = [
  AppBadge(id: 'first',   title: 'First Adventure',  icon: '🏆', color: 0xFFFFC542, earned: true,  how: 'Finished your very first activity'),
  AppBadge(id: 'five',    title: '5 Activities',      icon: '⭐', color: 0xFF6E5BF0, earned: true,  how: 'Completed five adventures'),
  AppBadge(id: 'word',    title: 'Word Explorer',     icon: '📖', color: 0xFF37B4F0, earned: true,  how: 'Played Word Explorer three times'),
  AppBadge(id: 'memory',  title: 'Memory Master',     icon: '🧠', color: 0xFFFF8FC0, earned: true,  how: 'Finished a memory sequence'),
  AppBadge(id: 'focus',   title: 'Focus Hero',        icon: '🎯', color: 0xFF1FBF8F, earned: true,  how: 'Stayed on a focus mission to the end'),
  AppBadge(id: 'streak',  title: '7-Day Streak',      icon: '🔥', color: 0xFFFF7B6B, earned: true,  how: 'Came back seven days in a row'),
  AppBadge(id: 'brave',   title: 'Brave Try',         icon: '💪', color: 0xFF7DCB4B, earned: true,  how: 'Tried a tricky activity twice'),
  AppBadge(id: 'star',    title: 'Reading Star',      icon: '🌟', color: 0xFFFFC542, earned: false, how: 'Finish Story Quest'),
  AppBadge(id: 'builder', title: 'Word Builder',      icon: '🔤', color: 0xFF6E5BF0, earned: false, how: 'Build ten words'),
];

