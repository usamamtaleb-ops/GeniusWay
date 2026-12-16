/// Data models for the GeniusWay platform.
///
/// Every model maps to one Firestore collection (see `firestore.rules`):
/// `users`, `courses`, `lessons`, `quizzes`, `enrollments`, `attempts`.
library;

enum UserRole { student, trainer, admin }

enum TrainerStatus { none, pending, approved, rejected }

enum LessonType { recorded, live }

enum QuizType { internal, external }

T _enum<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

DateTime? _date(Object? v) {
  if (v == null) return null;
  if (v is DateTime) return v;
  if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
  if (v is String) return DateTime.tryParse(v);
  // Firestore Timestamp (kept dynamic so models stay Firebase-free).
  try {
    return (v as dynamic).toDate() as DateTime;
  } on Object {
    return null;
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.role = UserRole.student,
    this.trainerStatus = TrainerStatus.none,
    this.bio = '',
    this.specialty = '',
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> m) => AppUser(
    id: id,
    name: (m['name'] as String?) ?? '',
    email: (m['email'] as String?) ?? '',
    role: _enum(UserRole.values, m['role'], UserRole.student),
    trainerStatus: _enum(
      TrainerStatus.values,
      m['trainerStatus'],
      TrainerStatus.none,
    ),
    bio: (m['bio'] as String?) ?? '',
    specialty: (m['specialty'] as String?) ?? '',
  );

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final TrainerStatus trainerStatus;
  final String bio;
  final String specialty;

  bool get isAdmin => role == UserRole.admin;

  /// A trainer can publish content only after an admin approves the account.
  bool get canTeach =>
      isAdmin ||
      (role == UserRole.trainer && trainerStatus == TrainerStatus.approved);

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'role': role.name,
    'trainerStatus': trainerStatus.name,
    'bio': bio,
    'specialty': specialty,
  };

  AppUser copyWith({
    String? name,
    UserRole? role,
    TrainerStatus? trainerStatus,
    String? bio,
    String? specialty,
  }) => AppUser(
    id: id,
    name: name ?? this.name,
    email: email,
    role: role ?? this.role,
    trainerStatus: trainerStatus ?? this.trainerStatus,
    bio: bio ?? this.bio,
    specialty: specialty ?? this.specialty,
  );
}

class Course {
  const Course({
    required this.id,
    required this.title,
    required this.description,
    required this.trainerId,
    required this.trainerName,
    this.category = 'other',
    this.software = '',
    this.level = 'beginner',
    this.language = 'ar',
    this.coverUrl = '',
    this.published = false,
    this.createdAt,
  });

  factory Course.fromMap(String id, Map<String, dynamic> m) => Course(
    id: id,
    title: (m['title'] as String?) ?? '',
    description: (m['description'] as String?) ?? '',
    trainerId: (m['trainerId'] as String?) ?? '',
    trainerName: (m['trainerName'] as String?) ?? '',
    category: (m['category'] as String?) ?? 'other',
    software: (m['software'] as String?) ?? '',
    level: (m['level'] as String?) ?? 'beginner',
    language: (m['language'] as String?) ?? 'ar',
    coverUrl: (m['coverUrl'] as String?) ?? '',
    published: (m['published'] as bool?) ?? false,
    createdAt: _date(m['createdAt']),
  );

  final String id;
  final String title;
  final String description;
  final String trainerId;
  final String trainerName;

  /// A key of `TrainingCategory.all`, e.g. `eng_bim`, `management`.
  final String category;

  /// The program taught, e.g. `Revit`, `Lumion` (engineering courses).
  final String software;

  /// One of `beginner`, `intermediate`, `advanced`.
  final String level;

  /// Teaching language code, e.g. `ar`, `en`.
  final String language;
  final String coverUrl;
  final bool published;
  final DateTime? createdAt;

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'trainerId': trainerId,
    'trainerName': trainerName,
    'category': category,
    'software': software,
    'level': level,
    'language': language,
    'coverUrl': coverUrl,
    'published': published,
    'createdAt': createdAt ?? DateTime.now(),
  };

  Course copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? software,
    String? level,
    String? language,
    String? coverUrl,
    bool? published,
  }) => Course(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    trainerId: trainerId,
    trainerName: trainerName,
    category: category ?? this.category,
    software: software ?? this.software,
    level: level ?? this.level,
    language: language ?? this.language,
    coverUrl: coverUrl ?? this.coverUrl,
    published: published ?? this.published,
    createdAt: createdAt,
  );
}

class Lesson {
  const Lesson({
    required this.id,
    required this.courseId,
    required this.trainerId,
    required this.title,
    this.description = '',
    this.type = LessonType.recorded,
    this.videoUrl = '',
    this.durationMin = 0,
    this.liveAt,
    this.meetingUrl = '',
    this.order = 0,
  });

  factory Lesson.fromMap(String id, Map<String, dynamic> m) => Lesson(
    id: id,
    courseId: (m['courseId'] as String?) ?? '',
    trainerId: (m['trainerId'] as String?) ?? '',
    title: (m['title'] as String?) ?? '',
    description: (m['description'] as String?) ?? '',
    type: _enum(LessonType.values, m['type'], LessonType.recorded),
    videoUrl: (m['videoUrl'] as String?) ?? '',
    durationMin: (m['durationMin'] as num?)?.toInt() ?? 0,
    liveAt: _date(m['liveAt']),
    meetingUrl: (m['meetingUrl'] as String?) ?? '',
    order: (m['order'] as num?)?.toInt() ?? 0,
  );

  final String id;
  final String courseId;
  final String trainerId;
  final String title;
  final String description;
  final LessonType type;

  /// YouTube / Vimeo / direct link for recorded lessons.
  final String videoUrl;
  final int durationMin;

  /// Start time for live lessons.
  final DateTime? liveAt;

  /// Live session room. Empty means an auto-generated Jitsi Meet room.
  final String meetingUrl;
  final int order;

  bool get isLive => type == LessonType.live;

  /// The room students join: the trainer's custom link (Zoom/Meet) when given,
  /// otherwise a free Jitsi Meet room derived from the lesson id.
  String get joinUrl => meetingUrl.isNotEmpty
      ? meetingUrl
      : 'https://meet.jit.si/GeniusWay-${courseId.hashCode.abs()}-$id';

  Map<String, dynamic> toMap() => {
    'courseId': courseId,
    'trainerId': trainerId,
    'title': title,
    'description': description,
    'type': type.name,
    'videoUrl': videoUrl,
    'durationMin': durationMin,
    'liveAt': liveAt,
    'meetingUrl': meetingUrl,
    'order': order,
  };
}

class QuizQuestion {
  const QuizQuestion({
    required this.text,
    required this.options,
    required this.answer,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> m) => QuizQuestion(
    text: (m['text'] as String?) ?? '',
    options: ((m['options'] as List?) ?? const []).cast<String>(),
    answer: (m['answer'] as num?)?.toInt() ?? 0,
  );

  final String text;
  final List<String> options;

  /// Index into [options] of the correct option.
  final int answer;

  Map<String, dynamic> toMap() => {
    'text': text,
    'options': options,
    'answer': answer,
  };
}

class Quiz {
  const Quiz({
    required this.id,
    required this.courseId,
    required this.trainerId,
    required this.title,
    this.type = QuizType.internal,
    this.externalUrl = '',
    this.questions = const [],
    this.passMark = 60,
  });

  factory Quiz.fromMap(String id, Map<String, dynamic> m) => Quiz(
    id: id,
    courseId: (m['courseId'] as String?) ?? '',
    trainerId: (m['trainerId'] as String?) ?? '',
    title: (m['title'] as String?) ?? '',
    type: _enum(QuizType.values, m['type'], QuizType.internal),
    externalUrl: (m['externalUrl'] as String?) ?? '',
    questions: ((m['questions'] as List?) ?? const [])
        .map((e) => QuizQuestion.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList(),
    passMark: (m['passMark'] as num?)?.toInt() ?? 60,
  );

  final String id;
  final String courseId;
  final String trainerId;
  final String title;
  final QuizType type;

  /// Google Forms / Microsoft Forms / Kahoot link for external quizzes.
  final String externalUrl;
  final List<QuizQuestion> questions;

  /// Percentage required to pass.
  final int passMark;

  bool get isExternal => type == QuizType.external;

  Map<String, dynamic> toMap() => {
    'courseId': courseId,
    'trainerId': trainerId,
    'title': title,
    'type': type.name,
    'externalUrl': externalUrl,
    'questions': questions.map((q) => q.toMap()).toList(),
    'passMark': passMark,
  };
}

class Enrollment {
  const Enrollment({
    required this.userId,
    required this.courseId,
    this.completedLessons = const [],
    this.enrolledAt,
  });

  factory Enrollment.fromMap(Map<String, dynamic> m) => Enrollment(
    userId: (m['userId'] as String?) ?? '',
    courseId: (m['courseId'] as String?) ?? '',
    completedLessons: ((m['completedLessons'] as List?) ?? const [])
        .cast<String>(),
    enrolledAt: _date(m['enrolledAt']),
  );

  static String docId(String userId, String courseId) => '${userId}_$courseId';

  final String userId;
  final String courseId;
  final List<String> completedLessons;
  final DateTime? enrolledAt;

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'courseId': courseId,
    'completedLessons': completedLessons,
    'enrolledAt': enrolledAt ?? DateTime.now(),
  };
}

class QuizAttempt {
  const QuizAttempt({
    required this.id,
    required this.quizId,
    required this.courseId,
    required this.userId,
    required this.userName,
    required this.score,
    required this.total,
    this.at,
  });

  factory QuizAttempt.fromMap(String id, Map<String, dynamic> m) => QuizAttempt(
    id: id,
    quizId: (m['quizId'] as String?) ?? '',
    courseId: (m['courseId'] as String?) ?? '',
    userId: (m['userId'] as String?) ?? '',
    userName: (m['userName'] as String?) ?? '',
    score: (m['score'] as num?)?.toInt() ?? 0,
    total: (m['total'] as num?)?.toInt() ?? 0,
    at: _date(m['at']),
  );

  final String id;
  final String quizId;
  final String courseId;
  final String userId;
  final String userName;
  final int score;
  final int total;
  final DateTime? at;

  int get percent => total == 0 ? 0 : (score * 100 / total).round();

  Map<String, dynamic> toMap() => {
    'quizId': quizId,
    'courseId': courseId,
    'userId': userId,
    'userName': userName,
    'score': score,
    'total': total,
    'at': at ?? DateTime.now(),
  };
}
