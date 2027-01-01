import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'all_lucide_icons.dart';

const kIconCategories = <String>[
  'Recent',
  'All',
  'Events',
  'Travel',
  'Study',
  'Work',
  'Health',
  'Home',
  'Vehicle',
  'Money',
  'Love',
  'Celebrate',
  'Nature',
  'Devices',
  'Media',
  'Other',
];

class AppIconChoice {
  const AppIconChoice({
    required this.key,
    required this.label,
    required this.category,
    required this.keywords,
    required this.data,
  });

  final String key;
  final String label;
  final String category;
  final List<String> keywords;
  final IconData data;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (label.toLowerCase().contains(q)) return true;
    if (key.toLowerCase().contains(q)) return true;
    if (category.toLowerCase().contains(q)) return true;
    return keywords.any((k) => k.toLowerCase().contains(q));
  }
}

/// Curated catalog of ~120 crisp Lucide icons across 11 semantic categories + Recent.
/// Zero emojis; stored as stable string keys in SQLite/JSON.
const kAppIconChoices = <AppIconChoice>[
  // Events
  AppIconChoice(key: 'calendar', label: 'Calendar', category: 'Events', keywords: ['date', 'day', 'schedule', 'event'], data: LucideIcons.calendar),
  AppIconChoice(key: 'calendar_days', label: 'Days', category: 'Events', keywords: ['calendar', 'month', 'plan'], data: LucideIcons.calendarDays),
  AppIconChoice(key: 'calendar_check', label: 'Confirmed', category: 'Events', keywords: ['done', 'event', 'booked'], data: LucideIcons.calendarCheck),
  AppIconChoice(key: 'calendar_clock', label: 'Schedule', category: 'Events', keywords: ['deadline', 'time', 'appointment'], data: LucideIcons.calendarClock),
  AppIconChoice(key: 'clock', label: 'Clock', category: 'Events', keywords: ['time', 'timer', 'hour', 'countdown'], data: LucideIcons.clock),
  AppIconChoice(key: 'hourglass', label: 'Hourglass', category: 'Events', keywords: ['wait', 'countdown', 'sand', 'timer'], data: LucideIcons.hourglass),
  AppIconChoice(key: 'bell', label: 'Reminder', category: 'Events', keywords: ['alert', 'notify', 'alarm'], data: LucideIcons.bell),
  AppIconChoice(key: 'flag', label: 'Deadline', category: 'Events', keywords: ['goal', 'milestone', 'finish'], data: LucideIcons.flag),
  AppIconChoice(key: 'bookmark', label: 'Bookmark', category: 'Events', keywords: ['save', 'mark', 'note'], data: LucideIcons.bookmark),
  AppIconChoice(key: 'pin', label: 'Pin', category: 'Events', keywords: ['important', 'top', 'favorite'], data: LucideIcons.pin),
  AppIconChoice(key: 'ticket', label: 'Ticket', category: 'Events', keywords: ['concert', 'show', 'movie', 'pass'], data: LucideIcons.ticket),

  // Travel
  AppIconChoice(key: 'plane', label: 'Flight', category: 'Travel', keywords: ['trip', 'flight', 'travel', 'vacation', 'airport'], data: LucideIcons.plane),
  AppIconChoice(key: 'luggage', label: 'Luggage', category: 'Travel', keywords: ['trip', 'suitcase', 'pack', 'holiday'], data: LucideIcons.luggage),
  AppIconChoice(key: 'map', label: 'Map', category: 'Travel', keywords: ['travel', 'trip', 'route', 'explore'], data: LucideIcons.map),
  AppIconChoice(key: 'map_pin', label: 'Destination', category: 'Travel', keywords: ['location', 'place', 'trip', 'city'], data: LucideIcons.mapPin),
  AppIconChoice(key: 'compass', label: 'Compass', category: 'Travel', keywords: ['adventure', 'explore', 'direction'], data: LucideIcons.compass),
  AppIconChoice(key: 'globe', label: 'World', category: 'Travel', keywords: ['international', 'trip', 'earth', 'abroad'], data: LucideIcons.globe),
  AppIconChoice(key: 'tent', label: 'Camping', category: 'Travel', keywords: ['camp', 'outdoors', 'hike', 'trip'], data: LucideIcons.tent),
  AppIconChoice(key: 'mountain', label: 'Mountain', category: 'Travel', keywords: ['hike', 'trek', 'summit', 'nature'], data: LucideIcons.mountain),
  AppIconChoice(key: 'palm_tree', label: 'Beach', category: 'Travel', keywords: ['island', 'vacation', 'summer', 'resort'], data: LucideIcons.palmtree),
  AppIconChoice(key: 'ship', label: 'Cruise', category: 'Travel', keywords: ['boat', 'ferry', 'sea', 'sail'], data: LucideIcons.ship),
  AppIconChoice(key: 'train', label: 'Train', category: 'Travel', keywords: ['rail', 'commute', 'journey', 'metro'], data: LucideIcons.trainFront),
  AppIconChoice(key: 'camera', label: 'Photo', category: 'Travel', keywords: ['trip', 'memory', 'shoot', 'camera'], data: LucideIcons.camera),

  // Study
  AppIconChoice(key: 'graduation_cap', label: 'Graduation', category: 'Study', keywords: ['exam', 'study', 'degree', 'college', 'school'], data: LucideIcons.graduationCap),
  AppIconChoice(key: 'book_open', label: 'Book', category: 'Study', keywords: ['study', 'read', 'exam', 'chapter'], data: LucideIcons.bookOpen),
  AppIconChoice(key: 'book', label: 'Notebook', category: 'Study', keywords: ['class', 'notes', 'library'], data: LucideIcons.book),
  AppIconChoice(key: 'pencil', label: 'Write', category: 'Study', keywords: ['essay', 'thesis', 'draft', 'test'], data: LucideIcons.pencil),
  AppIconChoice(key: 'pen_tool', label: 'Design', category: 'Study', keywords: ['art', 'sketch', 'draw', 'study'], data: LucideIcons.penTool),
  AppIconChoice(key: 'library', label: 'Library', category: 'Study', keywords: ['research', 'books', 'exam'], data: LucideIcons.library),
  AppIconChoice(key: 'microscope', label: 'Lab', category: 'Study', keywords: ['science', 'research', 'biology', 'neet'], data: LucideIcons.microscope),
  AppIconChoice(key: 'flask_conical', label: 'Chemistry', category: 'Study', keywords: ['lab', 'science', 'experiment'], data: LucideIcons.flaskConical),
  AppIconChoice(key: 'calculator', label: 'Math', category: 'Study', keywords: ['exam', 'jee', 'sat', 'numbers'], data: LucideIcons.calculator),
  AppIconChoice(key: 'languages', label: 'Language', category: 'Study', keywords: ['learn', 'spanish', 'japanese', 'ielts'], data: LucideIcons.languages),
  AppIconChoice(key: 'brain', label: 'Focus', category: 'Study', keywords: ['mind', 'memory', 'quiz', 'learn'], data: LucideIcons.brain),

  // Work
  AppIconChoice(key: 'briefcase', label: 'Job', category: 'Work', keywords: ['work', 'career', 'office', 'interview'], data: LucideIcons.briefcase),
  AppIconChoice(key: 'laptop', label: 'Laptop', category: 'Work', keywords: ['code', 'remote', 'dev', 'work'], data: LucideIcons.laptop),
  AppIconChoice(key: 'code', label: 'Code', category: 'Work', keywords: ['ship', 'release', 'build', 'dev'], data: LucideIcons.code),
  AppIconChoice(key: 'rocket', label: 'Launch', category: 'Work', keywords: ['startup', 'ship', 'product', 'release'], data: LucideIcons.rocket),
  AppIconChoice(key: 'target', label: 'Goal', category: 'Work', keywords: ['target', 'kpi', 'focus', 'milestone'], data: LucideIcons.target),
  AppIconChoice(key: 'presentation', label: 'Pitch', category: 'Work', keywords: ['meeting', 'demo', 'talk', 'deck'], data: LucideIcons.presentation),
  AppIconChoice(key: 'file_text', label: 'Contract', category: 'Work', keywords: ['document', 'report', 'paper', 'tax'], data: LucideIcons.fileText),
  AppIconChoice(key: 'mail', label: 'Email', category: 'Work', keywords: ['message', 'reply', 'letter'], data: LucideIcons.mail),
  AppIconChoice(key: 'users', label: 'Team', category: 'Work', keywords: ['people', 'meeting', 'offsite'], data: LucideIcons.users),
  AppIconChoice(key: 'building', label: 'Office', category: 'Work', keywords: ['company', 'hq', 'work'], data: LucideIcons.building2),
  AppIconChoice(key: 'award', label: 'Promotion', category: 'Work', keywords: ['prize', 'review', 'bonus'], data: LucideIcons.award),

  // Health
  AppIconChoice(key: 'dumbbell', label: 'Workout', category: 'Health', keywords: ['gym', 'fitness', 'exercise', 'lift'], data: LucideIcons.dumbbell),
  AppIconChoice(key: 'activity', label: 'Streak', category: 'Health', keywords: ['health', 'pulse', 'habit', 'run'], data: LucideIcons.activity),
  AppIconChoice(key: 'heart_pulse', label: 'Cardio', category: 'Health', keywords: ['health', 'doctor', 'checkup'], data: LucideIcons.heartPulse),
  AppIconChoice(key: 'footprints', label: 'Run', category: 'Health', keywords: ['walk', 'steps', 'marathon', 'jog'], data: LucideIcons.footprints),
  AppIconChoice(key: 'droplets', label: 'Water', category: 'Health', keywords: ['hydrate', 'drink', 'filter', 'clean'], data: LucideIcons.droplets),
  AppIconChoice(key: 'moon', label: 'Sleep', category: 'Health', keywords: ['rest', 'night', 'bedtime', 'fast'], data: LucideIcons.moon),
  AppIconChoice(key: 'apple', label: 'Diet', category: 'Health', keywords: ['food', 'eat', 'nutrition', 'sugar'], data: LucideIcons.apple),
  AppIconChoice(key: 'coffee', label: 'Caffeine', category: 'Health', keywords: ['coffee', 'quit', 'tea', 'morning'], data: LucideIcons.coffee),
  AppIconChoice(key: 'pill', label: 'Medicine', category: 'Health', keywords: ['vitamins', 'dose', 'rx', 'health'], data: LucideIcons.pill),
  AppIconChoice(key: 'stethoscope', label: 'Checkup', category: 'Health', keywords: ['doctor', 'clinic', 'dentist'], data: LucideIcons.stethoscope),
  AppIconChoice(key: 'smile', label: 'Dentist', category: 'Health', keywords: ['mood', 'floss', 'happy', 'teeth'], data: LucideIcons.smile),

  // Home
  AppIconChoice(key: 'home', label: 'Home', category: 'Home', keywords: ['house', 'move', 'rent', 'lease'], data: LucideIcons.home),
  AppIconChoice(key: 'key', label: 'Keys', category: 'Home', keywords: ['move', 'apartment', 'house', 'rent'], data: LucideIcons.key),
  AppIconChoice(key: 'sofa', label: 'Furniture', category: 'Home', keywords: ['living', 'delivery', 'home'], data: LucideIcons.sofa),
  AppIconChoice(key: 'lamp', label: 'Lamp', category: 'Home', keywords: ['light', 'desk', 'room'], data: LucideIcons.lamp),
  AppIconChoice(key: 'hammer', label: 'Repair', category: 'Home', keywords: ['fix', 'renovate', 'build', 'diy'], data: LucideIcons.hammer),
  AppIconChoice(key: 'paintbrush', label: 'Paint', category: 'Home', keywords: ['wall', 'decor', 'room', 'clean'], data: LucideIcons.paintbrush),
  AppIconChoice(key: 'scissors', label: 'Haircut', category: 'Home', keywords: ['trim', 'salon', 'barber', 'last'], data: LucideIcons.scissors),
  AppIconChoice(key: 'shirt', label: 'Laundry', category: 'Home', keywords: ['clothes', 'wash', 'dryclean'], data: LucideIcons.shirt),
  AppIconChoice(key: 'utensils', label: 'Dinner', category: 'Home', keywords: ['cook', 'meal', 'restaurant', 'food'], data: LucideIcons.utensils),
  AppIconChoice(key: 'package', label: 'Delivery', category: 'Home', keywords: ['order', 'box', 'parcel', 'ship'], data: LucideIcons.package),
  AppIconChoice(key: 'wifi', label: 'Internet', category: 'Home', keywords: ['bill', 'router', 'offline'], data: LucideIcons.wifi),

  // Vehicle
  AppIconChoice(key: 'wrench', label: 'Service', category: 'Vehicle', keywords: ['maintenance', 'bike', 'car', 'oil', 'repair'], data: LucideIcons.wrench),
  AppIconChoice(key: 'bike', label: 'Bike', category: 'Vehicle', keywords: ['service', 'ride', 'cycle', 'motorcycle'], data: LucideIcons.bike),
  AppIconChoice(key: 'car', label: 'Car', category: 'Vehicle', keywords: ['auto', 'service', 'drive', 'oil', 'tire'], data: LucideIcons.car),
  AppIconChoice(key: 'fuel', label: 'Fuel', category: 'Vehicle', keywords: ['gas', 'petrol', 'tank', 'mileage'], data: LucideIcons.fuel),
  AppIconChoice(key: 'gauge', label: 'Mileage', category: 'Vehicle', keywords: ['speed', 'km', 'odometer', 'service'], data: LucideIcons.gauge),
  AppIconChoice(key: 'cog', label: 'Parts', category: 'Vehicle', keywords: ['gear', 'engine', 'chain', 'mechanic'], data: LucideIcons.cog),
  AppIconChoice(key: 'shield_check', label: 'Insurance', category: 'Vehicle', keywords: ['renew', 'policy', 'registration'], data: LucideIcons.shieldCheck),
  AppIconChoice(key: 'zap', label: 'Battery', category: 'Vehicle', keywords: ['ev', 'charge', 'electric', 'power'], data: LucideIcons.zap),

  // Money
  AppIconChoice(key: 'receipt', label: 'Bill', category: 'Money', keywords: ['bill', 'due', 'rent', 'invoice', 'tax'], data: LucideIcons.receipt),
  AppIconChoice(key: 'wallet', label: 'Wallet', category: 'Money', keywords: ['pay', 'salary', 'cash', 'budget'], data: LucideIcons.wallet),
  AppIconChoice(key: 'credit_card', label: 'Card', category: 'Money', keywords: ['payment', 'credit', 'due', 'subscription'], data: LucideIcons.creditCard),
  AppIconChoice(key: 'banknote', label: 'Payday', category: 'Money', keywords: ['salary', 'money', 'rent', 'bonus'], data: LucideIcons.banknote),
  AppIconChoice(key: 'piggy_bank', label: 'Savings', category: 'Money', keywords: ['save', 'goal', 'fund', 'money'], data: LucideIcons.piggyBank),
  AppIconChoice(key: 'trending_up', label: 'Invest', category: 'Money', keywords: ['stock', 'growth', 'sip', 'return'], data: LucideIcons.trendingUp),
  AppIconChoice(key: 'percent', label: 'Tax', category: 'Money', keywords: ['loan', 'emi', 'interest', 'discount'], data: LucideIcons.percent),
  AppIconChoice(key: 'coins', label: 'Coins', category: 'Money', keywords: ['expense', 'cash', 'budget'], data: LucideIcons.coins),

  // Love
  AppIconChoice(key: 'heart', label: 'Love', category: 'Love', keywords: ['anniversary', 'wedding', 'date', 'partner'], data: LucideIcons.heart),
  AppIconChoice(key: 'gem', label: 'Wedding', category: 'Love', keywords: ['ring', 'engaged', 'marriage', 'anniversary'], data: LucideIcons.gem),
  AppIconChoice(key: 'gift', label: 'Gift', category: 'Love', keywords: ['present', 'birthday', 'surprise'], data: LucideIcons.gift),
  AppIconChoice(key: 'baby', label: 'Baby', category: 'Love', keywords: ['due', 'birth', 'family', 'kid'], data: LucideIcons.baby),
  AppIconChoice(key: 'dog', label: 'Dog', category: 'Love', keywords: ['pet', 'vet', 'walk', 'puppy'], data: LucideIcons.dog),
  AppIconChoice(key: 'cat', label: 'Cat', category: 'Love', keywords: ['pet', 'vet', 'kitten'], data: LucideIcons.cat),
  AppIconChoice(key: 'phone', label: 'Call', category: 'Love', keywords: ['family', 'mom', 'dad', 'catchup'], data: LucideIcons.phone),
  AppIconChoice(key: 'message_circle', label: 'Message', category: 'Love', keywords: ['friend', 'talk', 'reunion'], data: LucideIcons.messageCircle),

  // Celebrate
  AppIconChoice(key: 'cake', label: 'Birthday', category: 'Celebrate', keywords: ['birthday', 'party', 'cake', 'bday'], data: LucideIcons.cake),
  AppIconChoice(key: 'party_popper', label: 'Party', category: 'Celebrate', keywords: ['celebrate', 'new year', 'festival', 'event'], data: LucideIcons.partyPopper),
  AppIconChoice(key: 'trophy', label: 'Trophy', category: 'Celebrate', keywords: ['win', 'milestone', 'streak', 'award'], data: LucideIcons.trophy),
  AppIconChoice(key: 'sparkles', label: 'Milestone', category: 'Celebrate', keywords: ['special', 'personal', 'magic', 'new'], data: LucideIcons.sparkles),
  AppIconChoice(key: 'star', label: 'Star', category: 'Celebrate', keywords: ['favorite', 'special', 'goal'], data: LucideIcons.star),
  AppIconChoice(key: 'crown', label: 'Crown', category: 'Celebrate', keywords: ['best', 'champion', 'king'], data: LucideIcons.crown),
  AppIconChoice(key: 'music', label: 'Concert', category: 'Celebrate', keywords: ['show', 'festival', 'song', 'band'], data: LucideIcons.music),
  AppIconChoice(key: 'film', label: 'Movie', category: 'Celebrate', keywords: ['release', 'cinema', 'premiere'], data: LucideIcons.film),
  AppIconChoice(key: 'gamepad', label: 'Game', category: 'Celebrate', keywords: ['launch', 'play', 'esports'], data: LucideIcons.gamepad2),
  AppIconChoice(key: 'clapperboard', label: 'Show', category: 'Celebrate', keywords: ['season', 'series', 'release'], data: LucideIcons.clapperboard),
  AppIconChoice(key: 'wine', label: 'Toast', category: 'Celebrate', keywords: ['cheers', 'dinner', 'celebrate'], data: LucideIcons.wine),

  // Nature
  AppIconChoice(key: 'sprout', label: 'Habit', category: 'Nature', keywords: ['quit', 'grow', 'plant', 'sober', 'start'], data: LucideIcons.sprout),
  AppIconChoice(key: 'leaf', label: 'Leaf', category: 'Nature', keywords: ['nature', 'eco', 'autumn', 'calm'], data: LucideIcons.leaf),
  AppIconChoice(key: 'flower', label: 'Flower', category: 'Nature', keywords: ['spring', 'bloom', 'garden'], data: LucideIcons.flower2),
  AppIconChoice(key: 'sun', label: 'Summer', category: 'Nature', keywords: ['sunny', 'morning', 'day', 'heat'], data: LucideIcons.sun),
  AppIconChoice(key: 'cloud', label: 'Weather', category: 'Nature', keywords: ['rain', 'monsoon', 'sky'], data: LucideIcons.cloud),
  AppIconChoice(key: 'snowflake', label: 'Winter', category: 'Nature', keywords: ['snow', 'ski', 'cold', 'december'], data: LucideIcons.snowflake),
  AppIconChoice(key: 'flame', label: 'Streak', category: 'Nature', keywords: ['fire', 'habit', 'hot', 'days'], data: LucideIcons.flame),
  AppIconChoice(key: 'waves', label: 'Ocean', category: 'Nature', keywords: ['sea', 'surf', 'swim', 'beach'], data: LucideIcons.waves),
  AppIconChoice(key: 'tree_pine', label: 'Forest', category: 'Nature', keywords: ['pine', 'holiday', 'woods', 'camp'], data: LucideIcons.treePine),
  AppIconChoice(key: 'feather', label: 'Calm', category: 'Nature', keywords: ['light', 'journal', 'mindful'], data: LucideIcons.feather),
  AppIconChoice(key: 'tag', label: 'Tag', category: 'Nature', keywords: ['label', 'category', 'other'], data: LucideIcons.tag),
];

final Map<String, IconData> _iconMap = {
  for (final c in kAppIconChoices) c.key: c.data,
};

String _inferIconCategory(String key) {
  final k = key.toLowerCase();
  bool has(List<String> words) => words.any((w) => k.contains(w));

  if (has(['calendar', 'clock', 'alarm', 'timer', 'hourglass', 'bell', 'schedule', 'watch', 'history'])) {
    return 'Events';
  }
  if (has(['plane', 'flight', 'luggage', 'baggage', 'map', 'compass', 'globe', 'earth', 'tent', 'mountain', 'palm', 'ship', 'anchor', 'train', 'bus', 'passport', 'ticket', 'route', 'navigation', 'milestone', 'signpost', 'hotel', 'bed_double', 'island', 'lighthouse', 'tower', 'castle', 'landmark'])) {
    return 'Travel';
  }
  if (has(['book', 'graduation', 'school', 'pencil', 'pen_', 'library', 'microscope', 'flask', 'calculator', 'language', 'brain', 'notebook', 'ruler', 'eraser', 'highlighter', 'atom', 'dna', 'sigma', 'pi_', 'compass_drafting', 'backpack', 'study', 'dictionary', 'test_tube'])) {
    return 'Study';
  }
  if (has(['briefcase', 'laptop', 'code', 'terminal', 'git_', 'rocket', 'target', 'presentation', 'file', 'folder', 'mail', 'inbox', 'send', 'users', 'user', 'building', 'office', 'award', 'badge', 'clipboard', 'chart', 'graph', 'kanban', 'workflow', 'database', 'server', 'cpu', 'bug', 'wrench_work'])) {
    return 'Work';
  }
  if (has(['dumbbell', 'activity', 'heart_pulse', 'pulse', 'foot', 'droplet', 'water', 'moon', 'apple', 'coffee', 'tea', 'pill', 'stethoscope', 'syringe', 'bandage', 'thermometer', 'bone', 'eye', 'ear', 'accessibility', 'salad', 'carrot', 'banana', 'citrus', 'cup_soda', 'flame', 'biohazard', 'hospital', 'cross'])) {
    return 'Health';
  }
  if (has(['home', 'house', 'door', 'window', 'key', 'lock', 'sofa', 'armchair', 'lamp', 'light', 'hammer', 'paint', 'brush', 'scissors', 'shirt', 'utensil', 'fork', 'spoon', 'knife', 'chef', 'oven', 'microwave', 'fridge', 'washing', 'bath', 'shower', 'toilet', 'couch', 'broom', 'trash', 'package', 'box', 'bed', 'chair', 'table', 'fan', 'heater', 'plug', 'bulb', 'fence'])) {
    return 'Home';
  }
  if (has(['car', 'bike', 'bicycle', 'truck', 'fuel', 'gauge', 'cog', 'gear', 'wrench', 'tool', 'tire', 'wheel', 'tractor', 'ambulance', 'taxi', 'van', 'bus', 'motor', 'parking', 'traffic', 'road', 'scooter', 'tram'])) {
    return 'Vehicle';
  }
  if (has(['dollar', 'euro', 'pound', 'indian_rupee', 'rupee', 'yen', 'bitcoin', 'wallet', 'credit_card', 'banknote', 'piggy', 'coin', 'receipt', 'invoice', 'percent', 'badge_dollar', 'badge_percent', 'trending', 'scale', 'shopping', 'cart', 'store', 'gem', 'diamond', 'tag', 'barcode', 'qr_code', 'calculator'])) {
    return 'Money';
  }
  if (has(['heart', 'smile', 'laugh', 'frown', 'meh', 'baby', 'dog', 'cat', 'paw', 'bird', 'fish', 'rabbit', 'turtle', 'snail', 'phone', 'message', 'chat', 'handshake', 'hug', 'kiss', 'ring', 'family'])) {
    return 'Love';
  }
  if (has(['cake', 'party', 'gift', 'trophy', 'medal', 'crown', 'sparkle', 'star', 'music', 'guitar', 'drum', 'piano', 'mic', 'film', 'video', 'movie', 'game', 'dice', 'popcorn', 'wine', 'beer', 'martini', 'pizza', 'ice_cream', 'candy', 'cookie', 'balloon', 'confetti', 'ticket', 'tv', 'clapper', 'drama'])) {
    return 'Celebrate';
  }
  if (has(['sprout', 'leaf', 'flower', 'tree', 'plant', 'sun', 'cloud', 'rain', 'snow', 'wind', 'tornado', 'rainbow', 'wave', 'ocean', 'feather', 'bug', 'butterfly', 'clover', 'wheat', 'grape', 'cherry', 'nut', 'shell', 'sunrise', 'sunset', 'umbrella', 'zap', 'bolt', 'cactus', 'palm'])) {
    return 'Nature';
  }
  if (has(['wifi', 'bluetooth', 'radio', 'signal', 'battery', 'usb', 'cable', 'router', 'monitor', 'screen', 'tablet', 'smartphone', 'mouse', 'keyboard', 'printer', 'scanner', 'webcam', 'headphone', 'speaker', 'volume', 'cast', 'airplay', 'nfc', 'rss', 'circuit', 'chip', 'hard_drive', 'memory', 'gamepad', 'joystick'])) {
    return 'Devices';
  }
  if (has(['play', 'pause', 'stop', 'skip', 'rewind', 'fast_forward', 'camera', 'image', 'photo', 'picture', 'gallery', 'aperture', 'focus', 'crop', 'rotate', 'flip', 'zoom', 'sliders', 'settings', 'palette', 'layers', 'shape', 'circle', 'square', 'triangle', 'hexagon', 'octagon', 'diamond', 'pentagon'])) {
    return 'Media';
  }
  return 'Other';
}

/// Complete searchable list: curated tagged icons first, plus all remaining 2,400+ Lucide icons
/// automatically organized into semantic categories. Computed on demand so hot reload always
/// picks up category changes immediately.
List<AppIconChoice> buildAllIconChoices() {
  final curatedKeys = {for (final c in kAppIconChoices) c.key};
  final extras = <AppIconChoice>[];
  for (final entry in kAllLucideIcons.entries) {
    if (curatedKeys.contains(entry.key)) continue;
    final words = entry.key.split('_').where((w) => w.isNotEmpty).toList();
    extras.add(
      AppIconChoice(
        key: entry.key,
        label: lucideIconLabel(entry.key),
        category: _inferIconCategory(entry.key),
        keywords: words,
        data: entry.value,
      ),
    );
  }
  return [...kAppIconChoices, ...extras];
}

IconData appIconData(String key) {
  return _iconMap[key] ??
      kAllLucideIcons[key] ??
      switch (key) {
        '✈️' => LucideIcons.plane,
        '📚' => LucideIcons.bookOpen,
        '🎓' => LucideIcons.graduationCap,
        '🎂' => LucideIcons.cake,
        '💛' || '❤️' => LucideIcons.heart,
        '💼' => LucideIcons.briefcase,
        '🌱' => LucideIcons.sprout,
        '🔧' => LucideIcons.wrench,
        '🧾' => LucideIcons.receipt,
        '🏠' => LucideIcons.home,
        '🎵' => LucideIcons.music,
        '🏃' => LucideIcons.dumbbell,
        '☕' => LucideIcons.coffee,
        '💧' => LucideIcons.droplets,
        '🚀' => LucideIcons.rocket,
        '🎯' => LucideIcons.target,
        '✨' || '🎉' => LucideIcons.sparkles,
        '🏷️' => LucideIcons.tag,
        _ => LucideIcons.calendar,
      };
}

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.iconKey, {
    super.key,
    this.size = 20,
    this.color,
  });

  final String iconKey;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      appIconData(iconKey),
      size: size,
      color: color,
    );
  }
}
