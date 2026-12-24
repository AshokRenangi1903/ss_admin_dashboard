class DashboardAnalyticsModel {
  final OverviewAnalytics overview;
  final UserAnalytics users;
  final ContentAnalytics content;
  final ReadingAnalytics reading;
  final QuizAnalytics quizzes;
  final AudioAnalytics audio;
  final EngagementAnalytics engagement;

  DashboardAnalyticsModel({
    required this.overview,
    required this.users,
    required this.content,
    required this.reading,
    required this.quizzes,
    required this.audio,
    required this.engagement,
  });

  factory DashboardAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return DashboardAnalyticsModel(
      overview: OverviewAnalytics.fromJson(_map(json['overview'])),
      users: UserAnalytics.fromJson(_map(json['users'])),
      content: ContentAnalytics.fromJson(_map(json['content'])),
      reading: ReadingAnalytics.fromJson(_map(json['reading'])),
      quizzes: QuizAnalytics.fromJson(_map(json['quizzes'])),
      audio: AudioAnalytics.fromJson(_map(json['audio'])),
      engagement: EngagementAnalytics.fromJson(_map(json['engagement'])),
    );
  }
}

class OverviewAnalytics {
  final int totalUsers;
  final int totalEras;
  final int totalStories;
  final int totalQuizzes;
  final int publishedStories;
  final int draftStories;
  final int popularStories;
  final int publishedEras;

  OverviewAnalytics({
    required this.totalUsers,
    required this.totalEras,
    required this.totalStories,
    required this.totalQuizzes,
    required this.publishedStories,
    required this.draftStories,
    required this.popularStories,
    required this.publishedEras,
  });

  factory OverviewAnalytics.fromJson(Map<String, dynamic> json) {
    return OverviewAnalytics(
      totalUsers: _int(json['totalUsers']),
      totalEras: _int(json['totalEras']),
      totalStories: _int(json['totalStories']),
      totalQuizzes: _int(json['totalQuizzes']),
      publishedStories: _int(json['publishedStories']),
      draftStories: _int(json['draftStories']),
      popularStories: _int(json['popularStories']),
      publishedEras: _int(json['publishedEras']),
    );
  }
}

class SeriesPoint {
  final String date;
  final int count;

  String get label => date;

  SeriesPoint({required this.date, required this.count});

  factory SeriesPoint.fromJson(Map<String, dynamic> json) {
    return SeriesPoint(
      date: _string(json['date'] ?? json['label'] ?? json['day'] ?? json['x']),
      count: _int(json['count'] ?? json['value'] ?? json['y']),
    );
  }
}

class DistributionPoint {
  final String label;
  final int count;

  DistributionPoint({required this.label, required this.count});

  factory DistributionPoint.fromJson(Map<String, dynamic> json) {
    return DistributionPoint(
      label: _string(
        json['label'] ?? json['name'] ?? json['subject'] ?? json['difficulty'],
      ),
      count: _int(json['count'] ?? json['value']),
    );
  }
}

class UserAnalytics {
  final int registrations;
  final List<SeriesPoint> registrationSeries;
  final Map<String, int> roleDistribution;
  final Map<String, int> verification;
  final Map<String, int> accountStatus;
  final List<DistributionPoint> gradeDistribution;

  UserAnalytics({
    required this.registrations,
    required this.registrationSeries,
    required this.roleDistribution,
    required this.verification,
    required this.accountStatus,
    required this.gradeDistribution,
  });

  factory UserAnalytics.fromJson(Map<String, dynamic> json) {
    return UserAnalytics(
      registrations: _int(json['registrations']),
      registrationSeries: _series(json['registrationSeries']),
      roleDistribution: _intMap(json['roleDistribution']),
      verification: _intMap(json['verification']),
      accountStatus: _intMap(json['accountStatus']),
      gradeDistribution: _distribution(json['gradeDistribution']),
    );
  }
}

class ContentAnalytics {
  final List<DistributionPoint> subjectDistribution;

  ContentAnalytics({required this.subjectDistribution});

  factory ContentAnalytics.fromJson(Map<String, dynamic> json) {
    return ContentAnalytics(
      subjectDistribution: _distribution(json['subjectDistribution']),
    );
  }
}

class ReadingAnalytics {
  final int startedStories;
  final int completedStories;
  final double completionRate;
  final int totalBlocksRead;
  final List<SeriesPoint> dailyStarts;

  ReadingAnalytics({
    required this.startedStories,
    required this.completedStories,
    required this.completionRate,
    required this.totalBlocksRead,
    required this.dailyStarts,
  });

  factory ReadingAnalytics.fromJson(Map<String, dynamic> json) {
    return ReadingAnalytics(
      startedStories: _int(json['startedStories']),
      completedStories: _int(json['completedStories']),
      completionRate: _double(json['completionRate']),
      totalBlocksRead: _int(json['totalBlocksRead']),
      dailyStarts: _series(json['dailyStarts']),
    );
  }
}

class QuizAnalytics {
  final int totalAttempts;
  final int completedAttempts;
  final int inProgressAttempts;
  final double averageAccuracy;
  final double averageScore;
  final double averageTimeTaken;
  final List<DistributionPoint> difficultyDistribution;

  QuizAnalytics({
    required this.totalAttempts,
    required this.completedAttempts,
    required this.inProgressAttempts,
    required this.averageAccuracy,
    required this.averageScore,
    required this.averageTimeTaken,
    required this.difficultyDistribution,
  });

  factory QuizAnalytics.fromJson(Map<String, dynamic> json) {
    return QuizAnalytics(
      totalAttempts: _int(json['totalAttempts']),
      completedAttempts: _int(json['completedAttempts']),
      inProgressAttempts: _int(json['inProgressAttempts']),
      averageAccuracy: _double(json['averageAccuracy']),
      averageScore: _double(json['averageScore']),
      averageTimeTaken: _double(json['averageTimeTaken']),
      difficultyDistribution: _distribution(json['difficultyDistribution']),
    );
  }
}

class AudioAnalytics {
  final int totalSentences;
  final Map<String, int> status;

  AudioAnalytics({required this.totalSentences, required this.status});

  factory AudioAnalytics.fromJson(Map<String, dynamic> json) {
    return AudioAnalytics(
      totalSentences: _int(json['totalSentences']),
      status: _intMap(json['status']),
    );
  }
}

// -----------------------------------------------------------------------------
// Engagement and leaderboards
// -----------------------------------------------------------------------------

class EngagementAnalytics {
  final List<ReaderLeaderboard> topReaders;
  final List<QuizLeaderboard> topQuizPerformers;
  final List<SubjectEngagement> subjectEngagement;
  final List<EraEngagement> eraEngagement;

  EngagementAnalytics({
    required this.topReaders,
    required this.topQuizPerformers,
    required this.subjectEngagement,
    required this.eraEngagement,
  });

  factory EngagementAnalytics.fromJson(Map<String, dynamic> json) {
    return EngagementAnalytics(
      topReaders: _list(
        json['topReaders'],
      ).map((e) => ReaderLeaderboard.fromJson(_map(e))).toList(),
      topQuizPerformers: _list(
        json['topQuizPerformers'],
      ).map((e) => QuizLeaderboard.fromJson(_map(e))).toList(),
      subjectEngagement: _list(
        json['subjectEngagement'],
      ).map((e) => SubjectEngagement.fromJson(_map(e))).toList(),
      eraEngagement: _list(
        json['eraEngagement'],
      ).map((e) => EraEngagement.fromJson(_map(e))).toList(),
    );
  }
}

class ReaderLeaderboard {
  final int rank;
  final String userId;
  final String name;
  final String? email;
  final String grade;
  final int? age;
  final String role;
  final DateTime? lastActiveAt;
  final int blocksRead;
  final int storiesStarted;
  final int storiesCompleted;

  ReaderLeaderboard({
    required this.rank,
    required this.userId,
    required this.name,
    required this.email,
    required this.grade,
    required this.age,
    required this.role,
    required this.lastActiveAt,
    required this.blocksRead,
    required this.storiesStarted,
    required this.storiesCompleted,
  });

  factory ReaderLeaderboard.fromJson(Map<String, dynamic> json) {
    return ReaderLeaderboard(
      rank: _int(json['rank']),
      userId: _string(json['userId']),
      name: _string(json['name'], fallback: 'Unknown student'),
      email: _nullableString(json['email']),
      grade: _string(json['grade'], fallback: '-'),
      age: json['age'] == null ? null : _int(json['age']),
      role: _string(json['role']),
      lastActiveAt: _date(json['lastActiveAt']),
      blocksRead: _int(json['blocksRead']),
      storiesStarted: _int(json['storiesStarted']),
      storiesCompleted: _int(json['storiesCompleted']),
    );
  }
}

class QuizLeaderboard {
  final int rank;
  final String userId;
  final String name;
  final String? email;
  final String grade;
  final int attempts;
  final double averageAccuracy;
  final double totalScore;

  QuizLeaderboard({
    required this.rank,
    required this.userId,
    required this.name,
    required this.email,
    required this.grade,
    required this.attempts,
    required this.averageAccuracy,
    required this.totalScore,
  });

  factory QuizLeaderboard.fromJson(Map<String, dynamic> json) {
    return QuizLeaderboard(
      rank: _int(json['rank']),
      userId: _string(json['userId']),
      name: _string(json['name'], fallback: 'Unknown student'),
      email: _nullableString(json['email']),
      grade: _string(json['grade'], fallback: '-'),
      attempts: _int(json['attempts']),
      averageAccuracy: _double(json['averageAccuracy']),
      totalScore: _double(json['totalScore']),
    );
  }
}

class SubjectEngagement {
  final String subject;
  final int storiesStarted;
  final int blocksRead;

  SubjectEngagement({
    required this.subject,
    required this.storiesStarted,
    required this.blocksRead,
  });

  factory SubjectEngagement.fromJson(Map<String, dynamic> json) {
    return SubjectEngagement(
      subject: _string(json['subject'], fallback: 'Other'),
      storiesStarted: _int(json['storiesStarted']),
      blocksRead: _int(json['blocksRead']),
    );
  }
}

class EraEngagement {
  final String era;
  final int storiesStarted;
  final int blocksRead;

  EraEngagement({
    required this.era,
    required this.storiesStarted,
    required this.blocksRead,
  });

  factory EraEngagement.fromJson(Map<String, dynamic> json) {
    return EraEngagement(
      era: _string(json['era'], fallback: 'Unknown era'),
      storiesStarted: _int(json['storiesStarted']),
      blocksRead: _int(json['blocksRead']),
    );
  }
}

// -----------------------------------------------------------------------------
// Safe JSON parsing helpers
// -----------------------------------------------------------------------------

Map<String, dynamic> _map(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

List<dynamic> _list(dynamic value) {
  if (value is List) return value;
  return <dynamic>[];
}

String _string(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  final result = value.toString();
  return result.isEmpty ? fallback : result;
}

String? _nullableString(dynamic value) {
  if (value == null) return null;
  final result = value.toString().trim();
  return result.isEmpty ? null : result;
}

int _int(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _double(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0.0;
}

DateTime? _date(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}

List<SeriesPoint> _series(dynamic value) {
  return _list(value).map((e) => SeriesPoint.fromJson(_map(e))).toList();
}

List<DistributionPoint> _distribution(dynamic value) {
  return _list(value).map((e) => DistributionPoint.fromJson(_map(e))).toList();
}

Map<String, int> _intMap(dynamic value) {
  final map = _map(value);
  return map.map((key, item) => MapEntry(key, _int(item)));
}
