class LearningDomain {
  final String id;
  final String label;
  final String childLabel;
  final String superpower;
  final String icon;
  final int color; // ARGB hex

  const LearningDomain({
    required this.id,
    required this.label,
    required this.childLabel,
    required this.superpower,
    required this.icon,
    required this.color,
  });
}

const kDomains = [
  LearningDomain(id: 'reading',   label: 'Reading',          childLabel: 'Reading Quest',     superpower: 'Story Explorer 📚',   icon: '📖', color: 0xFF6E5BF0),
  LearningDomain(id: 'writing',   label: 'Writing',          childLabel: 'Word Builder',       superpower: 'Letter Master ✏️',    icon: '✏️', color: 0xFFFF7B6B),
  LearningDomain(id: 'listening', label: 'Listening',        childLabel: 'Sound Detective',    superpower: 'Super Ears 👂',       icon: '👂', color: 0xFF37B4F0),
  LearningDomain(id: 'speaking',  label: 'Speaking',         childLabel: 'Talk Time',          superpower: 'Voice Hero 🗣️',       icon: '🗣️', color: 0xFFFF8FC0),
  LearningDomain(id: 'memory',    label: 'Memory',           childLabel: 'Memory Quest',       superpower: 'Brain Power 🧠',      icon: '🧠', color: 0xFF1FBF8F),
  LearningDomain(id: 'attention', label: 'Attention',        childLabel: 'Focus Mission',      superpower: 'Laser Focus 🎯',      icon: '🎯', color: 0xFFFFC542),
  LearningDomain(id: 'problem',   label: 'Problem Solving',  childLabel: 'Number Quest',       superpower: 'Math Wizard 🔢',      icon: '🔢', color: 0xFF7DCB4B),
];

LearningDomain domainById(String id) =>
    kDomains.firstWhere((d) => d.id == id, orElse: () => kDomains[0]);
