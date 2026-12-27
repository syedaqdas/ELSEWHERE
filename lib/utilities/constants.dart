abstract final class AppConstants {
  static const String appName = 'ELSEWHERE';
  static const String tagline = "24 hours in someone else's world.";
  static const String appVersion = '1.0.0';
  static const String appId = 'com.elsewhere.app';

  static const int maxFeedItems = 24;
  static const int maxInterests = 8;
  static const int minInterests = 2;
  static const int recentPartnerAvoidanceLimit = 7;

  static const List<String> interestsCatalog = [
    'Indie Music',
    'Vinyl & Hi-Fi',
    'Cinema',
    'A24 & Arthouse',
    'Literature',
    'Poetry',
    'Street Food',
    'Specialty Coffee',
    'Architecture',
    'Photography',
    'Design',
    'Memes',
    'Late-Night Walks',
    'Thrifting',
    'Travel',
    'Local History',
    'Philosophy',
    'Science',
    'Tech & AI',
    'Gaming',
    'Anime',
    'Football',
    'Running',
    'Cooking',
    'Art Museums',
    'Journaling',
  ];

  static const List<String> contentPreferencesCatalog = [
    'Thoughtful notes',
    'Music discoveries',
    'Memes & humour',
    'Books & essays',
    'Film picks',
    'Local gems',
    'Everyday routines',
    'Unpopular opinions',
  ];

  static const List<String> moodTags = [
    'Calm',
    'Reflective',
    'Chaotic',
    'Nostalgic',
    'Curious',
    'Cozy',
    'Restless',
    'Dreamy',
    'Wry',
    'Electric',
  ];

  static const List<String> reportReasons = [
    'Harassment or hate speech',
    'Explicit or unsafe imagery',
    'Personal info / doxxing attempt',
    'Spam, scam, or malicious link',
    'Self-harm or dangerous content',
    'Suspected underage user (<18)',
    'Other safety concern',
  ];
}
