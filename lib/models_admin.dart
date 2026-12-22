/// Схеми для head-only ендпоінтів не задокументовані в API_SPEC.md з точними
/// назвами полів — парсинг тут толерантний (пробує кілька варіантів назв).
/// Якщо щось не підвантажується — скинь реальний JSON, поправлю миттєво.
library;

class AdminUser {
  final String username;
  final String role;
  final String gender;
  final bool online;
  final bool banned;
  final String? lastSeen;
  final String createdAt;

  AdminUser({
    required this.username,
    required this.role,
    required this.gender,
    required this.online,
    required this.banned,
    required this.lastSeen,
    required this.createdAt,
  });

  factory AdminUser.fromJson(Map<String, dynamic> j) => AdminUser(
        username: j['username'] as String? ?? '',
        role: j['role'] as String? ?? 'user',
        gender: j['gender'] as String? ?? '',
        online: j['online'] as bool? ?? false,
        banned: j['banned'] as bool? ?? (j['banned_at'] != null),
        lastSeen: j['last_seen'] as String?,
        createdAt: j['created_at'] as String? ?? '',
      );
}

class UserCardDetail {
  final String username;
  final String role;
  final String gender;
  final String firstName;
  final String lastName;
  final String? birthDate;
  final String createdAt;
  final String? lastSeen;
  final int conversationsCount;
  final int messagesCount;
  final String? bannedAt;
  final String? banReason;

  UserCardDetail({
    required this.username,
    required this.role,
    required this.gender,
    required this.firstName,
    required this.lastName,
    required this.birthDate,
    required this.createdAt,
    required this.lastSeen,
    required this.conversationsCount,
    required this.messagesCount,
    required this.bannedAt,
    required this.banReason,
  });

  bool get isBanned => bannedAt != null;

  factory UserCardDetail.fromJson(Map<String, dynamic> j) => UserCardDetail(
        username: j['username'] as String? ?? '',
        role: j['role'] as String? ?? 'user',
        gender: j['gender'] as String? ?? '',
        firstName: j['first_name'] as String? ?? '',
        lastName: j['last_name'] as String? ?? '',
        birthDate: j['birth_date'] as String?,
        createdAt: j['created_at'] as String? ?? '',
        lastSeen: j['last_seen'] as String?,
        conversationsCount: (j['conversations_count'] ?? j['conversations'] ?? 0) as int,
        messagesCount: (j['messages_count'] ?? j['messages'] ?? 0) as int,
        bannedAt: j['banned_at'] as String?,
        banReason: j['ban_reason'] as String?,
      );
}

class AdminStats {
  final int onlineNow;
  final int regToday;
  final int regTotal;
  final int opensToday;
  final int opensTotal;
  final int msgToday;
  final int msgTotal;
  final double msgAvgDay;
  final double msgAvgMonth;
  final int msgBytesToday;
  final int msgBytesTotal;
  final int randomWaiting;
  final int randomOnlineNow;
  final Map<String, int> loginsToday;
  final Map<String, int> loginsTotal;

  AdminStats({
    required this.onlineNow,
    required this.regToday,
    required this.regTotal,
    required this.opensToday,
    required this.opensTotal,
    required this.msgToday,
    required this.msgTotal,
    required this.msgAvgDay,
    required this.msgAvgMonth,
    required this.msgBytesToday,
    required this.msgBytesTotal,
    required this.randomWaiting,
    required this.randomOnlineNow,
    required this.loginsToday,
    required this.loginsTotal,
  });

  AdminStats copyWith({
    int? onlineNow,
    int? randomWaiting,
    int? randomOnlineNow,
  }) {
    return AdminStats(
      onlineNow: onlineNow ?? this.onlineNow,
      regToday: regToday,
      regTotal: regTotal,
      opensToday: opensToday,
      opensTotal: opensTotal,
      msgToday: msgToday,
      msgTotal: msgTotal,
      msgAvgDay: msgAvgDay,
      msgAvgMonth: msgAvgMonth,
      msgBytesToday: msgBytesToday,
      msgBytesTotal: msgBytesTotal,
      randomWaiting: randomWaiting ?? this.randomWaiting,
      randomOnlineNow: randomOnlineNow ?? this.randomOnlineNow,
      loginsToday: loginsToday,
      loginsTotal: loginsTotal,
    );
  }

  factory AdminStats.fromJson(Map<String, dynamic> j) {
    final regs = j['registrations'] as Map<String, dynamic>? ?? {};
    final opens = j['opens'] as Map<String, dynamic>? ?? {};
    final msgs = j['messages'] as Map<String, dynamic>? ?? {};
    final random = j['random'] as Map<String, dynamic>? ?? {};
    Map<String, int> parseLogins(dynamic raw) {
      final m = raw as Map<String, dynamic>? ?? {};
      return {
        for (final e in m.entries) e.key: (e.value as num?)?.toInt() ?? 0,
      };
    }
    return AdminStats(
      onlineNow: (j['online_now'] as num?)?.toInt() ?? 0,
      regToday: (regs['today'] as num?)?.toInt() ?? 0,
      regTotal: (regs['total'] as num?)?.toInt() ?? 0,
      opensToday: (opens['today'] as num?)?.toInt() ?? 0,
      opensTotal: (opens['total'] as num?)?.toInt() ?? 0,
      msgToday: (msgs['today'] as num?)?.toInt() ?? 0,
      msgTotal: (msgs['total'] as num?)?.toInt() ?? 0,
      msgAvgDay: (msgs['avg_day'] as num?)?.toDouble() ?? 0,
      msgAvgMonth: (msgs['avg_month'] as num?)?.toDouble() ?? 0,
      msgBytesToday: (msgs['bytes_today'] as num?)?.toInt() ?? 0,
      msgBytesTotal: (msgs['bytes_total'] as num?)?.toInt() ?? 0,
      randomWaiting: (random['waiting'] as num?)?.toInt() ?? 0,
      randomOnlineNow: (random['online_now'] as num?)?.toInt() ??
          (random['total'] as num?)?.toInt() ??
          0,
      loginsToday: parseLogins(j['logins_today']),
      loginsTotal: parseLogins(j['logins_total']),
    );
  }
}

class StatsPerson {
  final String username;
  final String gender;
  final String? createdAt;
  final String? lastSeen;
  final String? platform;
  final int messages;
  final String? age;
  final String? seekGender;
  final String? seekAge;
  final String? status;
  final bool today;

  StatsPerson({
    required this.username,
    required this.gender,
    this.createdAt,
    this.lastSeen,
    this.platform,
    this.messages = 0,
    this.age,
    this.seekGender,
    this.seekAge,
    this.status,
    this.today = false,
  });

  factory StatsPerson.fromJson(Map<String, dynamic> j) => StatsPerson(
        username: j['username'] as String? ?? '',
        gender: j['gender'] as String? ?? '',
        createdAt: j['created_at'] as String?,
        lastSeen: j['last_seen'] as String?,
        platform: j['platform'] as String?,
        messages: (j['messages'] as num?)?.toInt() ?? 0,
        age: j['age'] as String?,
        seekGender: j['seek_gender'] as String?,
        seekAge: j['seek_age'] as String?,
        status: j['status'] as String?,
        today: j['today'] == true,
      );
}

class FeedbackItem {
  final int id;
  final String username;
  final String text;
  final String createdAt;
  final bool read;

  FeedbackItem({
    required this.id,
    required this.username,
    required this.text,
    required this.createdAt,
    required this.read,
  });

  factory FeedbackItem.fromJson(Map<String, dynamic> j) => FeedbackItem(
        id: (j['id'] ?? 0) as int,
        username: (j['username'] ?? j['from'] ?? '') as String,
        text: j['text'] as String? ?? '',
        createdAt: j['created_at'] as String? ?? '',
        read: j['read'] as bool? ?? false,
      );
}

class AdminAnnouncement {
  final int id;
  final String text;
  final String createdBy;
  final String createdAt;

  AdminAnnouncement({
    required this.id,
    required this.text,
    required this.createdBy,
    required this.createdAt,
  });

  factory AdminAnnouncement.fromJson(Map<String, dynamic> j) => AdminAnnouncement(
        id: (j['id'] ?? 0) as int,
        text: j['text'] as String? ?? '',
        createdBy: j['created_by'] as String? ?? '',
        createdAt: j['created_at'] as String? ?? '',
      );
}
