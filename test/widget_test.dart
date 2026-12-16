import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geniusway/app.dart';
import 'package:geniusway/core/utils.dart';
import 'package:geniusway/data/backend.dart';
import 'package:geniusway/data/demo_backend.dart';
import 'package:geniusway/data/providers.dart';
import 'package:geniusway/models/models.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('DemoBackend', () {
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
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));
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
}
