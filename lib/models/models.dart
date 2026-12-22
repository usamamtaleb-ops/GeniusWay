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
    this.price = 0,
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
    price: (m['price'] as num?)?.toInt() ?? 0,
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

  /// Price in Libyan dinars. 0 means the course is free.
  final int price;
  final DateTime? createdAt;

  bool get isPaid => price > 0;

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
    'price': price,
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
    int? price,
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
    price: price ?? this.price,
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
    this.freePreview = false,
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
    freePreview: (m['freePreview'] as bool?) ?? false,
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

  /// In a paid course, a lesson anyone signed in can watch as a sample.
  final bool freePreview;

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
    'freePreview': freePreview,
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
    this.viaSubscription = false,
  });

  factory Enrollment.fromMap(Map<String, dynamic> m) => Enrollment(
    userId: (m['userId'] as String?) ?? '',
    courseId: (m['courseId'] as String?) ?? '',
    completedLessons: ((m['completedLessons'] as List?) ?? const [])
        .cast<String>(),
    enrolledAt: _date(m['enrolledAt']),
    viaSubscription: (m['viaSubscription'] as bool?) ?? false,
  );

  static String docId(String userId, String courseId) => '${userId}_$courseId';

  final String userId;
  final String courseId;
  final List<String> completedLessons;
  final DateTime? enrolledAt;

  /// Opened by an all-access subscription rather than a course payment, so
  /// access ends when the subscription does.
  final bool viaSubscription;

  /// Whether the trainee can open the course's lessons now.
  bool grantsAccess(Subscription? sub, [DateTime? now]) =>
      !viaSubscription || (sub?.isActive(now) ?? false);

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'courseId': courseId,
    'completedLessons': completedLessons,
    'enrolledAt': enrolledAt ?? DateTime.now(),
    'viaSubscription': viaSubscription,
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

/// How a trainee pays for a course. Only [transfer] works today; the
/// gateways stay switched off until the academy's merchant details exist.
enum PaymentMethod { transfer, sadad, mobicash }

enum PaymentStatus { pending, approved, rejected }

/// Academy-wide payment settings, edited by an admin (`settings/payments`).
///
/// Nothing here is a secret: gateway API keys never go in Firestore, which
/// every signed-in user can read. Gateways are wired in later on a server.
class PaymentSettings {
  const PaymentSettings({
    this.transferInstructions = '',
    this.sadadLink = '',
    this.mobicashLink = '',
  });

  factory PaymentSettings.fromMap(Map<String, dynamic> m) => PaymentSettings(
    transferInstructions: (m['transferInstructions'] as String?) ?? '',
    sadadLink: (m['sadadLink'] as String?) ?? '',
    mobicashLink: (m['mobicashLink'] as String?) ?? '',
  );

  /// Bank transfer details shown to trainees, written by the admin.
  final String transferInstructions;

  /// Merchant payment page from the bank. Sadad shows as "coming soon"
  /// until the admin saves a link here, then opens by itself.
  final String sadadLink;

  /// Same for MobiCash.
  final String mobicashLink;

  static bool _isLink(String v) =>
      Uri.tryParse(v.trim())?.isScheme('https') ?? false;

  bool get sadadReady => _isLink(sadadLink);
  bool get mobicashReady => _isLink(mobicashLink);

  Map<String, dynamic> toMap() => {
    'transferInstructions': transferInstructions,
    'sadadLink': sadadLink,
    'mobicashLink': mobicashLink,
  };
}

/// A trainee's request to open a paid course after paying (`paymentRequests`).
/// An admin checks the payment and approves it, which enrolls the trainee.
class PaymentRequest {
  const PaymentRequest({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.courseId,
    required this.courseTitle,
    required this.amount,
    this.method = PaymentMethod.transfer,
    this.reference = '',
    this.status = PaymentStatus.pending,
    this.createdAt,
    this.planId = '',
    this.months = 0,
  });

  /// A request for an all-access subscription. Each one gets its own id
  /// (`sub-<planId>-<time>` in place of a course id) so trainees can renew.
  factory PaymentRequest.subscription({
    required AppUser user,
    required SubscriptionPlan plan,
    required PaymentMethod method,
    required String reference,
  }) {
    final key = 'sub-${plan.id}-${DateTime.now().millisecondsSinceEpoch}';
    return PaymentRequest(
      id: docId(user.id, key),
      userId: user.id,
      userName: user.name,
      userEmail: user.email,
      courseId: key,
      courseTitle: plan.name,
      amount: plan.price,
      method: method,
      reference: reference,
      planId: plan.id,
      months: plan.months,
    );
  }

  factory PaymentRequest.fromMap(String id, Map<String, dynamic> m) =>
      PaymentRequest(
        id: id,
        userId: (m['userId'] as String?) ?? '',
        userName: (m['userName'] as String?) ?? '',
        userEmail: (m['userEmail'] as String?) ?? '',
        courseId: (m['courseId'] as String?) ?? '',
        courseTitle: (m['courseTitle'] as String?) ?? '',
        amount: (m['amount'] as num?)?.toInt() ?? 0,
        method: _enum(
          PaymentMethod.values,
          m['method'],
          PaymentMethod.transfer,
        ),
        reference: (m['reference'] as String?) ?? '',
        status: _enum(PaymentStatus.values, m['status'], PaymentStatus.pending),
        createdAt: _date(m['createdAt']),
        planId: (m['planId'] as String?) ?? '',
        months: (m['months'] as num?)?.toInt() ?? 0,
      );

  /// One request per trainee and course: `<userId>_<courseId>`.
  static String docId(String userId, String courseId) => '${userId}_$courseId';

  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String courseId;
  final String courseTitle;

  /// Price in Libyan dinars when the request was made.
  final int amount;
  final PaymentMethod method;

  /// Transfer number or note the trainee typed so the admin can match it.
  final String reference;
  final PaymentStatus status;
  final DateTime? createdAt;

  /// Set for subscription requests: the plan and how many months it adds.
  final String planId;
  final int months;

  bool get isSubscription => months > 0;

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'userName': userName,
    'userEmail': userEmail,
    'courseId': courseId,
    'courseTitle': courseTitle,
    'amount': amount,
    'method': method.name,
    'reference': reference,
    'status': status.name,
    'createdAt': createdAt ?? DateTime.now(),
    'planId': planId,
    'months': months,
  };
}

/// A trainee's rating of a course (`reviews`). Document id is
/// `<userId>_<courseId>`, so each trainee has one review per course.
class Review {
  const Review({
    required this.userId,
    required this.courseId,
    required this.userName,
    required this.stars,
    this.comment = '',
    this.createdAt,
  });

  factory Review.fromMap(Map<String, dynamic> m) => Review(
    userId: (m['userId'] as String?) ?? '',
    courseId: (m['courseId'] as String?) ?? '',
    userName: (m['userName'] as String?) ?? '',
    stars: ((m['stars'] as num?)?.toInt() ?? 0).clamp(1, 5),
    comment: (m['comment'] as String?) ?? '',
    createdAt: _date(m['createdAt']),
  );

  static String docId(String userId, String courseId) => '${userId}_$courseId';

  /// Longest comment the rules accept.
  static const maxComment = 500;

  final String userId;
  final String courseId;
  final String userName;

  /// 1 to 5.
  final int stars;
  final String comment;
  final DateTime? createdAt;

  String get id => docId(userId, courseId);

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'courseId': courseId,
    'userName': userName,
    'stars': stars,
    'comment': comment,
    'createdAt': createdAt ?? DateTime.now(),
  };
}

/// Average and count of a course's reviews.
class RatingSummary {
  const RatingSummary(this.average, this.count);

  factory RatingSummary.of(List<Review> reviews) => reviews.isEmpty
      ? const RatingSummary(0, 0)
      : RatingSummary(
          reviews.fold<int>(0, (s, r) => s + r.stars) / reviews.length,
          reviews.length,
        );

  final double average;
  final int count;
}

/// Public profile of a trainer (`trainerProfiles`), edited by an admin.
///
/// Keyed by the trainer's display name as it appears on courses, so the
/// starter courses (added by the admin) link to the right trainer too.
class TrainerProfile {
  const TrainerProfile({
    required this.name,
    this.bio = '',
    this.specialty = '',
    this.photoUrl = '',
  });

  factory TrainerProfile.fromMap(Map<String, dynamic> m) => TrainerProfile(
    name: (m['name'] as String?) ?? '',
    bio: (m['bio'] as String?) ?? '',
    specialty: (m['specialty'] as String?) ?? '',
    photoUrl: (m['photoUrl'] as String?) ?? '',
  );

  /// Firestore document id for a trainer name (ids cannot contain `/`).
  static String docId(String name) =>
      name.trim().replaceAll('/', '-').replaceAll(RegExp(r'\s+'), '_');

  final String name;
  final String bio;
  final String specialty;

  /// Link to a photo (e.g. from Google Drive or the trainer's site).
  final String photoUrl;

  Map<String, dynamic> toMap() => {
    'name': name,
    'bio': bio,
    'specialty': specialty,
    'photoUrl': photoUrl,
  };
}

/// An issued certificate (`certificates/{number}`), readable by anyone so the
/// QR code printed on it can be checked on the public verification page.
class CertificateRecord {
  const CertificateRecord({
    required this.number,
    required this.userId,
    required this.traineeName,
    required this.courseId,
    required this.courseTitle,
    required this.trainerName,
    required this.completedAt,
  });

  factory CertificateRecord.fromMap(String number, Map<String, dynamic> m) =>
      CertificateRecord(
        number: number,
        userId: (m['userId'] as String?) ?? '',
        traineeName: (m['traineeName'] as String?) ?? '',
        courseId: (m['courseId'] as String?) ?? '',
        courseTitle: (m['courseTitle'] as String?) ?? '',
        trainerName: (m['trainerName'] as String?) ?? '',
        completedAt: _date(m['completedAt']) ?? DateTime.now(),
      );

  /// Shape of a certificate number, e.g. `GW-1A2B3C4D`.
  static final pattern = RegExp(r'^GW-[0-9A-F]{8}$');

  final String number;
  final String userId;
  final String traineeName;
  final String courseId;
  final String courseTitle;
  final String trainerName;
  final DateTime completedAt;

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'traineeName': traineeName,
    'courseId': courseId,
    'courseTitle': courseTitle,
    'trainerName': trainerName,
    'completedAt': completedAt,
  };
}

/// Kinds of stored in-app notifications.
enum NotificationKind { courseActivated, subscriptionActivated }

/// A message for one trainee (`notifications`), written by an admin action.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.kind,
    required this.courseId,
    required this.courseTitle,
    this.read = false,
    this.createdAt,
  });

  factory AppNotification.fromMap(String id, Map<String, dynamic> m) =>
      AppNotification(
        id: id,
        userId: (m['userId'] as String?) ?? '',
        kind: NotificationKind.values.firstWhere(
          (k) => k.name == m['kind'],
          orElse: () => NotificationKind.courseActivated,
        ),
        courseId: (m['courseId'] as String?) ?? '',
        courseTitle: (m['courseTitle'] as String?) ?? '',
        read: (m['read'] as bool?) ?? false,
        createdAt: _date(m['createdAt']),
      );

  /// The notification sent when a payment request is approved.
  factory AppNotification.activated(PaymentRequest r) => AppNotification(
    id: 'activated_${r.id}',
    userId: r.userId,
    kind: r.isSubscription
        ? NotificationKind.subscriptionActivated
        : NotificationKind.courseActivated,
    courseId: r.courseId,
    courseTitle: r.courseTitle,
    createdAt: DateTime.now(),
  );

  final String id;
  final String userId;
  final NotificationKind kind;
  final String courseId;
  final String courseTitle;
  final bool read;
  final DateTime? createdAt;

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'kind': kind.name,
    'courseId': courseId,
    'courseTitle': courseTitle,
    'read': read,
    'createdAt': createdAt ?? DateTime.now(),
  };
}

/// An all-access plan (`plans`), named and priced by the admin.
class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.months,
    required this.price,
    this.active = true,
  });

  factory SubscriptionPlan.fromMap(String id, Map<String, dynamic> m) =>
      SubscriptionPlan(
        id: id,
        name: (m['name'] as String?) ?? '',
        months: (m['months'] as num?)?.toInt() ?? 1,
        price: (m['price'] as num?)?.toInt() ?? 0,
        active: (m['active'] as bool?) ?? true,
      );

  final String id;
  final String name;

  /// How long one payment lasts.
  final int months;

  /// Price in Libyan dinars.
  final int price;

  /// Hidden from trainees when false.
  final bool active;

  Map<String, dynamic> toMap() => {
    'name': name,
    'months': months,
    'price': price,
    'active': active,
  };
}

/// A trainee's all-access subscription (`subscriptions/{userId}`), written
/// by an admin when a subscription payment is approved.
class Subscription {
  const Subscription({
    required this.userId,
    required this.planName,
    required this.expiresAt,
  });

  factory Subscription.fromMap(String userId, Map<String, dynamic> m) =>
      Subscription(
        userId: userId,
        planName: (m['planName'] as String?) ?? '',
        expiresAt: _date(m['expiresAt']) ?? DateTime(2000),
      );

  /// The subscription after approving [request]: months are added to the
  /// current expiry if it hasn't passed, otherwise to [now].
  static Subscription extend(
    Subscription? current,
    PaymentRequest request, [
    DateTime? now,
  ]) {
    final t = now ?? DateTime.now();
    final base = current != null && current.expiresAt.isAfter(t)
        ? current.expiresAt
        : t;
    return Subscription(
      userId: request.userId,
      planName: request.courseTitle,
      expiresAt: DateTime(
        base.year,
        base.month + request.months,
        base.day,
        base.hour,
        base.minute,
      ),
    );
  }

  final String userId;
  final String planName;
  final DateTime expiresAt;

  bool isActive([DateTime? now]) => expiresAt.isAfter(now ?? DateTime.now());

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'planName': planName,
    'expiresAt': expiresAt,
  };
}

/// One award or recognition shown on the home page.
class Achievement {
  const Achievement({
    required this.title,
    this.year = '',
    this.description = '',
    this.imageUrl = '',
  });

  factory Achievement.fromMap(Map<String, dynamic> m) => Achievement(
    title: (m['title'] as String?) ?? '',
    year: (m['year'] as String?) ?? '',
    description: (m['description'] as String?) ?? '',
    imageUrl: (m['imageUrl'] as String?) ?? '',
  );

  final String title;
  final String year;
  final String description;
  final String imageUrl;

  Map<String, dynamic> toMap() => {
    'title': title,
    'year': year,
    'description': description,
    'imageUrl': imageUrl,
  };
}

/// Public site content (`settings/site`): info pages, social links and
/// achievements, all edited by the admin and empty until filled in.
class SiteContent {
  const SiteContent({
    this.pages = const {},
    this.socials = const {},
    this.achievements = const [],
    this.apps = defaultApps,
    this.videos = const {},
    this.forms = RegistrationForm.defaults,
    this.notify = const {},
  });

  factory SiteContent.fromMap(Map<String, dynamic> m) => SiteContent(
    pages: {
      for (final e in ((m['pages'] as Map?) ?? const {}).entries)
        '${e.key}': '${e.value ?? ''}',
    },
    socials: {
      for (final e in ((m['socials'] as Map?) ?? const {}).entries)
        '${e.key}': '${e.value ?? ''}',
    },
    achievements: [
      for (final a in (m['achievements'] as List?) ?? const [])
        if (a is Map) Achievement.fromMap(a.cast<String, dynamic>()),
    ],
    apps: m['apps'] is Map
        ? {
            for (final e in (m['apps'] as Map).entries)
              '${e.key}': '${e.value ?? ''}',
          }
        : defaultApps,
    videos: {
      for (final e in ((m['videos'] as Map?) ?? const {}).entries)
        '${e.key}': '${e.value ?? ''}',
    },
    forms: m['forms'] is List
        ? [
            for (final f in m['forms'] as List)
              if (f is Map)
                RegistrationForm.fromMap(Map<String, dynamic>.from(f)),
          ]
        : RegistrationForm.defaults,
    notify: {
      for (final e in ((m['notify'] as Map?) ?? const {}).entries)
        '${e.key}': '${e.value ?? ''}',
    },
  );

  /// Platform video slots: `intro` (home page) and `free`
  /// (top of the free lessons page). Admin-editable, no rebuild needed.
  static const videoKeys = ['intro', 'free'];

  /// Bundled fallback for the intro video, e.g. `assets/videos/intro.mp4`.
  /// Used until the admin saves a link. Empty: no fallback.
  static const bundledIntroVideo = 'assets/videos/intro.mp4';

  /// The newest Android app built by CI, published as a GitHub release.
  static const androidApkUrl =
      'https://github.com/usamamtaleb-ops/GeniusWay/releases/download/'
      'android-latest/geniusway.apk';

  /// App download keys, in button order.
  static const appKeys = ['android', 'ios'];

  /// Until the admin saves links: the Android build, and iOS "coming soon".
  static const defaultApps = {'android': androidApkUrl, 'ios': ''};

  /// Page keys, in footer order.
  static const pageKeys = ['about', 'help', 'contact', 'privacy', 'terms'];

  /// Social link keys, in footer order.
  static const socialKeys = [
    'facebook',
    'instagram',
    'youtube',
    'tiktok',
    'linkedin',
    'x',
    'telegram',
    'whatsapp',
    'email',
  ];

  /// Page key to its text. Missing or empty means not written yet.
  final Map<String, String> pages;

  /// Social key to its link (or address, for email).
  final Map<String, String> socials;
  final List<Achievement> achievements;

  /// App key (android / ios) to its download link. Empty means coming soon.
  final Map<String, String> apps;

  /// Video key (see [videoKeys]) to a YouTube, direct or `assets/` link.
  final Map<String, String> videos;

  String page(String key) => (pages[key] ?? '').trim();
  String social(String key) => (socials[key] ?? '').trim();
  String app(String key) => (apps[key] ?? '').trim();

  /// The video for a slot. The free-lessons slot falls back to the intro
  /// video, and the intro video to the bundled file.
  String video(String key) {
    final own = (videos[key] ?? '').trim();
    if (own.isNotEmpty) return own;
    if (key == 'free') return video('intro');
    return key == 'intro' ? bundledIntroVideo : '';
  }

  /// Registration forms shared by link (`?register=<id>`), like a
  /// Google Form: an event or course with its own page.
  final List<RegistrationForm> forms;

  /// Where new registrations are sent: `email` and `whatsapp` keys.
  final Map<String, String> notify;

  /// WhatsApp number that registrants send their details to. Falls back to
  /// the site's WhatsApp link, then to the training center's number.
  String get notifyWhatsapp {
    for (final v in [notify['whatsapp'], socials['whatsapp']]) {
      var d = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
      if (d.startsWith('00')) d = d.substring(2);
      if (d.startsWith('0')) d = '218${d.substring(1)}';
      if (d.length >= 9) return d;
    }
    return defaultNotifyWhatsapp;
  }

  /// Email that receives each registration (sent through FormSubmit).
  /// Empty: no email.
  String get notifyEmail => (notify['email'] ?? '').trim();

  /// The training center's phone (0927826309) in international form.
  static const defaultNotifyWhatsapp = '218927826309';

  RegistrationForm? form(String id) =>
      forms.where((f) => f.id == id).firstOrNull;

  SiteContent copyWith({
    Map<String, String>? pages,
    Map<String, String>? socials,
    List<Achievement>? achievements,
    Map<String, String>? apps,
    Map<String, String>? videos,
    List<RegistrationForm>? forms,
    Map<String, String>? notify,
  }) => SiteContent(
    pages: pages ?? this.pages,
    socials: socials ?? this.socials,
    achievements: achievements ?? this.achievements,
    apps: apps ?? this.apps,
    videos: videos ?? this.videos,
    forms: forms ?? this.forms,
    notify: notify ?? this.notify,
  );

  Map<String, dynamic> toMap() => {
    'pages': pages,
    'socials': socials,
    'achievements': [for (final a in achievements) a.toMap()],
    'apps': apps,
    'videos': videos,
    'forms': [for (final f in forms) f.toMap()],
    'notify': notify,
  };
}

/// A shareable registration page (`?register=<id>`): a free lecture, a
/// course intake, a workshop. Visitors register without an account.
class RegistrationForm {
  const RegistrationForm({
    required this.id,
    required this.title,
    this.description = '',
    this.trainer = '',
    this.when = '',
    this.place = '',
    this.price = '',
    this.image = '',
    this.courseId = '',
    this.open = true,
  });

  factory RegistrationForm.fromMap(Map<String, dynamic> m) => RegistrationForm(
    id: '${m['id'] ?? ''}',
    title: '${m['title'] ?? ''}',
    description: '${m['description'] ?? ''}',
    trainer: '${m['trainer'] ?? ''}',
    when: '${m['when'] ?? ''}',
    place: '${m['place'] ?? ''}',
    price: '${m['price'] ?? ''}',
    image: '${m['image'] ?? ''}',
    courseId: '${m['courseId'] ?? ''}',
    open: m['open'] != false,
  );

  /// A form for a course, used by `?register=<courseId>` links.
  factory RegistrationForm.forCourse(Course c, {required String price}) =>
      RegistrationForm(
        id: c.id,
        title: c.title,
        description: c.description,
        trainer: c.trainerName,
        price: price,
        courseId: c.id,
      );

  final String id;
  final String title;
  final String description;
  final String trainer;

  /// Date and time as written for people, e.g. "الأربعاء 31 ديسمبر – 4:00 مساءً".
  final String when;
  final String place;

  /// "مجانية", "150 د.ل"…; empty hides it.
  final String price;

  /// Poster: an `assets/` path or an https link.
  final String image;
  final String courseId;

  /// Closed forms show a message instead of the fields.
  final bool open;

  RegistrationForm copyWith({bool? open}) => RegistrationForm(
    id: id,
    title: title,
    description: description,
    trainer: trainer,
    when: when,
    place: place,
    price: price,
    image: image,
    courseId: courseId,
    open: open ?? this.open,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'trainer': trainer,
    'when': when,
    'place': place,
    'price': price,
    'image': image,
    'courseId': courseId,
    'open': open,
  };

  /// Free Revit lecture of 31 December 2026, announced on Facebook.
  static const revitLecture = RegistrationForm(
    id: 'revit-lecture',
    title: 'محاضرة مجانية: صمّم بذكاء بالـ BIM.. ووفّر وقتك بالريفت',
    description:
        'المحاضرة المجانية لدورة الريفت المعماري (Revit Architecture).\n'
        '• الفارق الحقيقي بين العمل التقليدي والعمل بتقنية الـ BIM عبر الريفت.\n'
        '• استعراض محاور الدورة والمشاريع العملية التي ستُطبَّق.\n'
        '• لقاء المدرب وطرح استفساراتك حول البرنامج ومستقبله في سوق العمل.\n'
        '• تفاصيل الدورة وأسلوب التدريب قبل قرار التسجيل.\n'
        'الدخول مجاني بالكامل، والمقاعد محدودة.',
    trainer: 'م. أسامة بن طالب',
    when: 'الأربعاء 31 ديسمبر 2026 – الساعة 4:00 مساءً',
    place: 'مقر طريق العباقرة – طرابلس، السبعة، مقابل الحرس البلدي',
    price: 'مجانية',
    image: 'assets/images/forms/revit_lecture.jpg',
  );

  static const defaults = [revitLecture];
}

/// One person's registration, sent from a [RegistrationForm].
class CourseRegistration {
  const CourseRegistration({
    required this.id,
    required this.formId,
    required this.formTitle,
    required this.name,
    required this.phone,
    required this.createdAt,
    this.courseId = '',
    this.email = '',
    this.city = '',
    this.specialty = '',
    this.notes = '',
  });

  factory CourseRegistration.fromMap(String id, Map<String, dynamic> m) =>
      CourseRegistration(
        id: id,
        formId: '${m['formId'] ?? ''}',
        formTitle: '${m['formTitle'] ?? ''}',
        courseId: '${m['courseId'] ?? ''}',
        name: '${m['name'] ?? ''}',
        phone: '${m['phone'] ?? ''}',
        email: '${m['email'] ?? ''}',
        city: '${m['city'] ?? ''}',
        specialty: '${m['specialty'] ?? ''}',
        notes: '${m['notes'] ?? ''}',
        createdAt: _date(m['createdAt']) ?? DateTime.now(),
      );

  final String id;
  final String formId;
  final String formTitle;
  final String courseId;
  final String name;
  final String phone;
  final String email;
  final String city;

  /// Field of study or work, e.g. "مهندس معماري".
  final String specialty;
  final String notes;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
    'formId': formId,
    'formTitle': formTitle,
    'courseId': courseId,
    'name': name,
    'phone': phone,
    'email': email,
    'city': city,
    'specialty': specialty,
    'notes': notes,
    'createdAt': createdAt,
  };

  /// Plain-text summary for WhatsApp and email, label: value per line.
  String summary(Map<String, String> labels) => [
    for (final (k, v) in [
      ('form', formTitle),
      ('name', name),
      ('phone', phone),
      ('email', email),
      ('city', city),
      ('specialty', specialty),
      ('notes', notes),
    ])
      if (v.trim().isNotEmpty) '${labels[k] ?? k}: ${v.trim()}',
  ].join('\n');
}
