import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geniusway/core/owner.dart';
import 'package:geniusway/app.dart';
import 'package:geniusway/core/offline/downloads.dart';
import 'package:geniusway/core/progress.dart';
import 'package:geniusway/core/reminders.dart';
import 'package:geniusway/core/utils.dart';
import 'package:geniusway/data/backend.dart';
import 'package:geniusway/data/demo_backend.dart';
import 'package:geniusway/data/providers.dart';
import 'package:geniusway/data/starter_catalog.dart';
import 'package:geniusway/features/certificates/certificate_screen.dart';
import 'package:geniusway/l10n/app_localizations.dart';
import 'package:geniusway/models/models.dart';
import 'package:geniusway/widgets/common.dart';
import 'package:geniusway/widgets/site_footer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('DemoBackend', () {
    test(
      'admin adds and removes the sample trainee and other admins',
      () async {
        final b = DemoBackend();
        await b.createDemoTrainee();
        final users = await b.allUsers();
        expect(users.any((u) => u.id == demoTraineeId), isTrue);
        final certs = await b.allCertificates();
        expect(certs.where((c) => c.userId == demoTraineeId), hasLength(1));
        expect(
          (await b.myEnrollments(demoTraineeId)).length,
          greaterThanOrEqualTo(1),
        );
        final learner = users.firstWhere((u) => u.role == UserRole.student);
        await b.setUserRole(learner.id, UserRole.admin);
        expect(
          (await b.allUsers()).firstWhere((u) => u.id == learner.id).role,
          UserRole.admin,
        );
        await b.deleteDemoTrainee();
        expect((await b.allUsers()).any((u) => u.id == demoTraineeId), isFalse);
        expect(
          (await b.allCertificates()).where((c) => c.userId == demoTraineeId),
          isEmpty,
        );
      },
    );

    test('signs in with demo credentials and rejects wrong ones', () async {
      final b = DemoBackend();
      await expectLater(
        b.signIn('student@geniusway.app', 'wrong'),
        throwsA(isA<Object>()),
      );
      await b.signIn('student@geniusway.app', DemoBackend.demoPassword);
      expect((await b.authChanges().first)?.role, UserRole.student);
    });

    test('new trainers start pending and admin can approve', () async {
      final b = DemoBackend();
      await b.register(
        name: 'T',
        email: 't@x.com',
        password: '123456',
        asTrainer: true,
      );
      final pending = await b.pendingTrainers();
      final t = pending.firstWhere((u) => u.email == 't@x.com');
      expect(t.canTeach, isFalse);
      await b.setTrainerStatus(t.id, TrainerStatus.approved);
      expect(await b.pendingTrainers(), isNot(contains(t)));
    });

    test('enroll and progress', () async {
      final b = DemoBackend();
      await b.enroll('student1', 'c4');
      await b.setLessonDone('student1', 'c4', 'l4', done: true);
      final e = (await b.myEnrollments('student1'))
          .firstWhere((e) => e.courseId == 'c4');
      expect(e.completedLessons, ['l4']);
    });
  });

  group('paid courses', () {
    test('activation request is approved into an enrollment', () async {
      final b = DemoBackend();
      final course = (await b.publishedCourses()).firstWhere((c) => c.isPaid);
      await b.requestPayment(
        PaymentRequest(
          id: '',
          userId: 'student1',
          userName: 'S',
          userEmail: 's@x.com',
          courseId: course.id,
          courseTitle: course.title,
          amount: course.price,
          reference: 'T-1',
        ),
      );
      final pending = await b.pendingPaymentRequests();
      expect(pending.single.reference, 'T-1');
      await b.decidePayment(pending.single, approve: true);
      expect(await b.pendingPaymentRequests(), isEmpty);
      final mine = await b.myEnrollments('student1');
      expect(mine.map((e) => e.courseId), contains(course.id));
      final notes = await b.myNotifications('student1');
      expect(notes.single.courseId, course.id);
      expect(notes.single.read, isFalse);
      await b.markNotificationsRead(notes);
      expect((await b.myNotifications('student1')).single.read, isTrue);
    });

    test('a gateway opens by itself once its https link is saved', () {
      expect(const PaymentSettings().sadadReady, isFalse);
      expect(
        const PaymentSettings(sadadLink: 'not a link').sadadReady,
        isFalse,
      );
      expect(
        const PaymentSettings(sadadLink: 'http://pay.example').sadadReady,
        isFalse,
      );
      expect(
        const PaymentSettings(mobicashLink: 'https://pay.example')
            .mobicashReady,
        isTrue,
      );
    });
  });

  group('reviews', () {
    test('only enrolled trainees can review, one review each', () async {
      final b = DemoBackend();
      Review r(int stars) => Review(
        userId: 'student1',
        courseId: 'c4',
        userName: 'S',
        stars: stars,
      );
      await expectLater(b.saveReview(r(5)), throwsA(isA<BackendException>()));
      await b.enroll('student1', 'c4');
      await b.saveReview(r(5));
      await b.saveReview(r(3));
      final list = await b.reviews('c4');
      expect(list.single.stars, 3);
    });

    test('summary averages the stars', () {
      const a = Review(userId: 'a', courseId: 'c', userName: 'A', stars: 5);
      const b = Review(userId: 'b', courseId: 'c', userName: 'B', stars: 4);
      final s = RatingSummary.of(const [a, b]);
      expect(s.average, 4.5);
      expect(s.count, 2);
      expect(RatingSummary.of(const []).count, 0);
    });
  });

  group('progress and certificate', () {
    const lessons = [
      Lesson(id: 'a', courseId: 'c', trainerId: 't', title: 'A'),
      Lesson(id: 'b', courseId: 'c', trainerId: 't', title: 'B'),
    ];
    const quiz = Quiz(id: 'q', courseId: 'c', trainerId: 't', title: 'Q');
    QuizAttempt attempt(int score) => QuizAttempt(
      id: 'x',
      quizId: 'q',
      courseId: 'c',
      userId: 'u',
      userName: 'U',
      score: score,
      total: 10,
    );

    test('counts lessons and finds the next one', () {
      const p = CourseProgress(
        lessons: lessons,
        enrollment: Enrollment(
          userId: 'u',
          courseId: 'c',
          completedLessons: ['a'],
        ),
      );
      expect(p.done, 1);
      expect(p.fraction, 0.5);
      expect(p.nextLesson?.id, 'b');
      expect(p.certificateEarned, isFalse);
    });

    test('certificate needs all lessons and a passing quiz', () {
      const done = Enrollment(
        userId: 'u',
        courseId: 'c',
        completedLessons: ['a', 'b'],
      );
      CourseProgress with_(List<QuizAttempt> a) => CourseProgress(
        lessons: lessons,
        enrollment: done,
        quizzes: const [quiz],
        attempts: a,
      );
      expect(with_(const []).certificateEarned, isFalse);
      expect(with_([attempt(5)]).certificateEarned, isFalse);
      expect(with_([attempt(5), attempt(6)]).certificateEarned, isTrue);
    });

    test('certificate number is stable per trainee and course', () {
      expect(certificateNumber('u', 'c'), certificateNumber('u', 'c'));
      expect(certificateNumber('u', 'c'), isNot(certificateNumber('u', 'd')));
      expect(certificateNumber('u', 'c'), startsWith('GW-'));
    });
  });

  group('certificate check and reminders', () {
    test(
      'an enrolled trainee records a certificate anyone can look up',
      () async {
        final b = DemoBackend();
        await b.signIn('student@geniusway.app', DemoBackend.demoPassword);
        final me = (await b.authChanges().first)!;
        final mine = {for (final e in await b.myEnrollments(me.id)) e.courseId};
        final course = (await b.publishedCourses()).firstWhere(
          (c) => !c.isPaid && !mine.contains(c.id),
        );
        final record = CertificateRecord(
          number: certificateNumber(me.id, course.id),
          userId: me.id,
          traineeName: me.name,
          courseId: course.id,
          courseTitle: course.title,
          trainerName: course.trainerName,
          completedAt: DateTime(2026, 12, 16),
        );
        await expectLater(b.issueCertificate(record), throwsA(isA<Object>()));
        await b.enroll(me.id, course.id);
        await b.issueCertificate(record);
        expect((await b.certificate(record.number))?.courseTitle, course.title);
        expect(await b.certificate('GW-00000000'), isNull);
        expect(CertificateRecord.pattern.hasMatch(record.number), isTrue);
      },
    );

    test('reminders show my live lessons within a day or on now', () {
      final now = DateTime(2030, 1, 1, 12);
      Lesson live(String id, String course, DateTime at) => Lesson(
        id: id,
        courseId: course,
        trainerId: 't',
        title: id,
        type: LessonType.live,
        liveAt: at,
      );
      final lessons = [
        live('soon', 'mine', now.add(const Duration(hours: 5))),
        live('on', 'mine', now.subtract(const Duration(minutes: 5))),
        live('later', 'mine', now.add(const Duration(days: 3))),
        live('over', 'mine', now.subtract(const Duration(hours: 5))),
        live('other', 'theirs', now.add(const Duration(hours: 1))),
      ];
      expect(liveReminders(lessons, {'mine'}, now).map((l) => l.id), [
        'on',
        'soon',
      ]);
    });
  });

  group('subscriptions, site content, downloads', () {
    test('an approved plan opens paid courses until it ends', () async {
      final b = DemoBackend();
      await b.savePlan(
        const SubscriptionPlan(id: '', name: 'شهري', months: 1, price: 50),
      );
      final plan = (await b.plans()).single;
      final paid = (await b.publishedCourses()).firstWhere((c) => c.isPaid);
      await expectLater(
        b.enroll('student1', paid.id, viaSubscription: true),
        throwsA(isA<Object>()),
      );
      await b.requestPayment(
        PaymentRequest.subscription(
          user: const AppUser(id: 'student1', name: 'S', email: 's@x.com'),
          plan: plan,
          method: PaymentMethod.transfer,
          reference: 'T-9',
        ),
      );
      final req = (await b.pendingPaymentRequests()).single;
      expect(req.isSubscription, isTrue);
      await b.decidePayment(req, approve: true);
      final sub = await b.mySubscription('student1');
      expect(sub?.isActive(), isTrue);
      await b.enroll('student1', paid.id, viaSubscription: true);
      final e = (await b.myEnrollments('student1'))
          .firstWhere((e) => e.courseId == paid.id);
      expect(e.grantsAccess(sub), isTrue);
      expect(
        e.grantsAccess(sub, sub!.expiresAt.add(const Duration(days: 1))),
        isFalse,
      );
      expect(
        (await b.myNotifications('student1')).single.kind,
        NotificationKind.subscriptionActivated,
      );
    });

    test('renewing adds months to a subscription that is still on', () {
      final now = DateTime(2027, 1, 10);
      final req = PaymentRequest(
        id: 'r',
        userId: 'u',
        userName: '',
        userEmail: '',
        courseId: 'sub-p-1',
        courseTitle: 'P',
        amount: 10,
        months: 3,
      );
      final fresh = Subscription.extend(null, req, now);
      expect(fresh.expiresAt, DateTime(2027, 4, 10));
      expect(
        Subscription.extend(fresh, req, now).expiresAt,
        DateTime(2027, 7, 10),
      );
    });

    test('site content round-trips and starts empty', () async {
      final b = DemoBackend();
      expect((await b.siteContent()).page('about'), isEmpty);
      await b.saveSiteContent(
        const SiteContent(
          pages: {'about': 'نحن'},
          socials: {'whatsapp': '218900000000'},
          achievements: [Achievement(title: 'جائزة')],
        ),
      );
      final site = SiteContent.fromMap((await b.siteContent()).toMap());
      expect(site.page('about'), 'نحن');
      expect(site.achievements.single.title, 'جائزة');
      expect(
        socialUrl('whatsapp', site.social('whatsapp')),
        'https://wa.me/218900000000',
      );
    });

    test('only direct video files can be saved offline', () {
      expect(isDownloadableVideo('https://cdn.example.com/a/b.MP4'), isTrue);
      expect(isDownloadableVideo('http://cdn.example.com/b.mp4'), isFalse);
      expect(isDownloadableVideo('https://youtu.be/abc'), isFalse);
      expect(
        isDownloadableVideo('https://drive.google.com/file/d/x/view'),
        isFalse,
      );
    });
  });

  testWidgets('visitors can browse free lessons without an account', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [backendProvider.overrideWithValue(DemoBackend())],
        child: const GeniusWayApp(),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('تصفّح الدروس المجانية'));
    await settle(tester);
    expect(find.text('سجّل لتكمل التعلم'), findsOneWidget);
    expect(find.byIcon(Icons.play_circle_fill_rounded), findsWidgets);
  });

  group('utils', () {
    test('youTubeId parses common URL shapes', () {
      expect(youTubeId('https://www.youtube.com/watch?v=abc123'), 'abc123');
      expect(youTubeId('https://youtu.be/abc123'), 'abc123');
      expect(youTubeId('https://youtube.com/embed/abc123'), 'abc123');
      expect(youTubeId('https://vimeo.com/123'), isNull);
    });

    test('live state windows', () {
      final start = DateTime(2030, 1, 1, 10);
      final l = Lesson(
        id: 'x',
        courseId: 'c',
        trainerId: 't',
        title: 'x',
        type: LessonType.live,
        liveAt: start,
        durationMin: 60,
      );
      expect(liveState(l, DateTime(2030, 1, 1, 9)), LiveState.upcoming);
      expect(liveState(l, DateTime(2030, 1, 1, 9, 55)), LiveState.now);
      expect(liveState(l, DateTime(2030, 1, 1, 12)), LiveState.ended);
    });
  });

  testWidgets('shows the login screen in demo mode', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [backendProvider.overrideWithValue(DemoBackend())],
        child: const GeniusWayApp(),
      ),
    );
    await settle(tester);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('تصفّح الدروس المجانية'), findsOneWidget);
  });

  testWidgets('opens in Arabic and switches to English', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [backendProvider.overrideWithValue(DemoBackend())],
        child: const GeniusWayApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('الدخول بحساب Google'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
  });

  test('Google sign-in explains it needs Firebase in demo mode', () async {
    await expectLater(
      DemoBackend().signInWithGoogle(),
      throwsA(
        isA<BackendException>().having(
          (e) => e.code,
          'code',
          'google-needs-firebase',
        ),
      ),
    );
  });

  testWidgets('trainee sees course cards and the paid-course payment sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = DemoBackend();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [backendProvider.overrideWithValue(backend)],
        child: const GeniusWayApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => backend.signIn('student@geniusway.app', DemoBackend.demoPassword),
    );
    await settle(tester);

    expect(find.text('سجّل الآن'), findsWidgets);
    expect(find.text('دروس تعليمية'), findsOneWidget);
    expect(find.text('م. أسامة بن طالب'), findsWidgets);

    final paid = (await tester.runAsync(backend.publishedCourses))!
        .firstWhere((c) => c.isPaid);
    await tester.scrollUntilVisible(
      find.text(paid.title).last,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text(paid.title).last);
    await settle(tester);
    await tester.tap(find.text(paid.title).last);
    await settle(tester);
    await tester.tap(find.textContaining('سجّل الآن ·'));
    await settle(tester);
    expect(find.text('أرسل طلب التفعيل'), findsOneWidget);
    expect(find.text('سداد'), findsOneWidget);
    expect(find.text('قريبًا'), findsNWidgets(2));
  });

  for (final lang in ['ar', 'en']) {
    testWidgets('certificate lays out in $lang', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FittedBox(
            child: CertificateView(
              traineeName: 'أسامة بن طالب',
              course: const Course(
                id: 'c',
                title: 'Revit للمعماريين: من الصفر إلى الاحتراف',
                description: '',
                trainerId: 't',
                trainerName: 'م. أسامة بن طالب',
                software: 'Revit',
                category: 'eng_bim',
              ),
              date: DateTime(2026, 12, 16),
              number: certificateNumber('u', 'c'),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('أسامة بن طالب'), findsOneWidget);
    });
  }

  for (final found in [true, false]) {
    testWidgets('verify page shows ${found ? 'a valid' : 'no'} certificate', (
      tester,
    ) async {
      final b = DemoBackend();
      String number = 'GW-00000000';
      if (found) {
        await tester.runAsync(() async {
          await b.signIn('student@geniusway.app', DemoBackend.demoPassword);
          final me = (await b.authChanges().first)!;
          await b.enroll(me.id, 'c1');
          final course = (await b.course('c1'))!;
          number = certificateNumber(me.id, course.id);
          await b.issueCertificate(
            CertificateRecord(
              number: number,
              userId: me.id,
              traineeName: 'متدرب تجريبي',
              courseId: course.id,
              courseTitle: course.title,
              trainerName: course.trainerName,
              completedAt: DateTime(2026, 12, 16),
            ),
          );
        });
      }
      await tester.pumpWidget(
        ProviderScope(
          overrides: [backendProvider.overrideWithValue(b)],
          child: GeniusWayApp(verifyNumber: number),
        ),
      );
      await settle(tester);
      if (found) {
        expect(find.text('هذه الشهادة صحيحة'), findsOneWidget);
        expect(find.text('متدرب تجريبي'), findsOneWidget);
      } else {
        expect(find.text('لا توجد شهادة بهذا الرقم'), findsOneWidget);
      }
      await tester.ensureVisible(find.text('افتح GeniusWay'));
      await tester.tap(find.text('افتح GeniusWay'));
      await settle(tester);
      expect(find.text('هذه الشهادة صحيحة'), findsNothing);
    });
  }

  testWidgets('filters by trainer and opens the trainer page', (tester) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = DemoBackend();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [backendProvider.overrideWithValue(backend)],
        child: const GeniusWayApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => backend.signIn('student@geniusway.app', DemoBackend.demoPassword),
    );
    await settle(tester);

    expect(find.text('المدربون'), findsOneWidget);
    await tester.tap(find.text('المدربون'));
    await settle(tester);
    await tester.tap(find.text(ibrahimName).first);
    await settle(tester);
    Finder onCards(String text) =>
        find.descendant(of: find.byType(CourseCard), matching: find.text(text));
    expect(onCards(usamaName), findsNothing);
    expect(onCards(ibrahimName), findsWidgets);

    await tester.tap(find.widgetWithText(TrainerLink, ibrahimName).first);
    await settle(tester);
    expect(find.text('AutoCAD · Civil 3D · SketchUp'), findsOneWidget);
  });

  testWidgets('visitor registers from a shared form link', (tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = DemoBackend();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [backendProvider.overrideWithValue(backend)],
        child: const GeniusWayApp(registerForm: 'revit-lecture'),
      ),
    );
    await settle(tester);

    expect(find.textContaining('صمّم بذكاء'), findsOneWidget);
    expect(find.textContaining('أسامة بن طالب'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'سالم علي');
    await tester.enterText(fields.at(1), '0912345678');
    await tester.enterText(fields.at(3), 'طرابلس');
    await tester.tap(find.text('تسجيل'));
    await settle(tester);

    expect(find.text('تم استلام تسجيلك'), findsOneWidget);
    expect(find.text('تأكيد التسجيل على واتساب'), findsOneWidget);
    final saved = (await tester.runAsync(backend.registrations))!;
    expect(saved, hasLength(1));
    expect(saved.single.name, 'سالم علي');
    expect(saved.single.formId, 'revit-lecture');
    expect(saved.single.city, 'طرابلس');
    expect(saved.single.phone, '0912345678');
  });

  test('only the verified owner account is made admin', () {
    expect(isOwnerAccount('someone@example.com', verified: true), isFalse);
    expect(isOwnerAccount('', verified: true), isFalse);
    expect(isOwnerAccount(null, verified: true), isFalse);
    expect(ownerEmailSha256, hasLength(64));
  });
}

/// Lets demo-backend delays and route animations finish without waiting for
/// endless animations (progress spinners) to stop.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }
}
