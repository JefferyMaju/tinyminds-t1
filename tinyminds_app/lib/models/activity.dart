class Activity {
  final String id;
  final String title;
  final String domain;
  final String icon;
  final int level;
  final String tagline;
  final int mins;
  final String type;
  final bool locked;
  final int? unlockIn;
  final String description;

  const Activity({
    required this.id,
    required this.title,
    required this.domain,
    required this.icon,
    required this.level,
    required this.tagline,
    required this.mins,
    required this.type,
    this.locked = false,
    this.unlockIn,
    this.description = '',
  });
}

const kActivities = [
  // 📖 Reading
  Activity(
    id: 'word-explorer',
    title: 'Word Explorer',
    domain: 'reading',
    icon: '🧩',
    level: 2,
    tagline: "Let's become word detectives!",
    description: 'Find matching sight words, phonics sounds, and double vowels.',
    mins: 5,
    type: 'reading',
  ),
  Activity(
    id: 'story-quest',
    title: 'Story Quest',
    domain: 'reading',
    icon: '📖',
    level: 3,
    tagline: 'Read short stories & answer fun questions',
    description: 'Read an illustrated mini-adventure with Milo and tap the answers!',
    mins: 7,
    type: 'reading',
  ),

  // ✏️ Writing
  Activity(
    id: 'word-builder',
    title: 'Word Builder',
    domain: 'writing',
    icon: '✏️',
    level: 1,
    tagline: 'Build words letter by letter',
    description: 'Tap and arrange letter tiles to spell magical words.',
    mins: 5,
    type: 'writing',
  ),
  Activity(
    id: 'letter-tracer',
    title: 'Letter Tracer',
    domain: 'writing',
    icon: '🔤',
    level: 1,
    tagline: 'Trace letters with sparkle trails',
    description: 'Practice handwriting by tracing letter paths on the screen.',
    mins: 4,
    type: 'writing',
  ),

  // 👂 Listening
  Activity(
    id: 'sound-detective',
    title: 'Sound Detective',
    domain: 'listening',
    icon: '👂',
    level: 2,
    tagline: 'Listen closely and find the match',
    description: 'Hear sounds and words spoken aloud and pick the matching object.',
    mins: 4,
    type: 'listening',
  ),
  Activity(
    id: 'listen-catch',
    title: 'Listen & Catch',
    domain: 'listening',
    icon: '🎧',
    level: 1,
    tagline: 'Follow Milo\'s audio instructions',
    description: 'Listen to the secret sound clues to catch the right item.',
    mins: 4,
    type: 'listening',
  ),

  // 🗣️ Speaking
  Activity(
    id: 'talk-time',
    title: 'Echo Star',
    domain: 'speaking',
    icon: '🗣️',
    level: 1,
    tagline: 'Practice saying words with Milo',
    description: 'Tap the microphone and speak aloud to help Milo on his quest!',
    mins: 3,
    type: 'speaking',
  ),
  Activity(
    id: 'rhyme-hero',
    title: 'Rhyme Hero',
    domain: 'speaking',
    icon: '🎵',
    level: 2,
    tagline: 'Say words that rhyme and sing along',
    description: 'Find and speak rhyming words to power up your voice star.',
    mins: 4,
    type: 'speaking',
  ),

  // 🧠 Memory
  Activity(
    id: 'memory-quest',
    title: 'Memory Quest',
    domain: 'memory',
    icon: '🧠',
    level: 2,
    tagline: 'Remember where friends are hiding',
    description: 'Flip cards and find all the matching pairs before time runs out!',
    mins: 5,
    type: 'memory',
  ),
  Activity(
    id: 'sequence-star',
    title: 'Sequence Star',
    domain: 'memory',
    icon: '🌟',
    level: 2,
    tagline: 'Remember the light & sound pattern',
    description: 'Watch the sequence of glowing gems and repeat the exact order.',
    mins: 4,
    type: 'memory',
  ),
];

Activity activityById(String id) =>
    kActivities.firstWhere((a) => a.id == id, orElse: () => kActivities[0]);
