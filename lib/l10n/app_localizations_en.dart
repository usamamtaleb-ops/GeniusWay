// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'GeniusWay';

  @override
  String get tagline => 'Training & Development';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get retry => 'Retry';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get confirmDelete => 'Delete this item? This cannot be undone.';

  @override
  String get requiredField => 'This field is required';

  @override
  String get saved => 'Saved';

  @override
  String get login => 'Sign in';

  @override
  String get register => 'Create account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full name';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetSent => 'A password reset link was sent to your email.';

  @override
  String get noAccount => 'New to GeniusWay? Create an account';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get iAmTrainer => 'I want to join as a trainer';

  @override
  String get specialty => 'Specialty';

  @override
  String get trainerPendingNote =>
      'Trainer accounts are reviewed by the admin before you can publish courses.';

  @override
  String get demoBanner =>
      'Demo mode: data is not saved. Try student@geniusway.app, ibrahim@geniusway.app, usama@geniusway.app or admin@geniusway.app with password 123456.';

  @override
  String get errInvalidCredential => 'Incorrect email or password.';

  @override
  String get errEmailInUse => 'This email is already registered.';

  @override
  String get errWeakPassword => 'Password must be at least 6 characters.';

  @override
  String get errInvalidEmail => 'Enter a valid email address.';

  @override
  String get errNetwork => 'No internet connection.';

  @override
  String get errPermission => 'You don\'t have permission to do this.';

  @override
  String get navExplore => 'Explore';

  @override
  String get navMyLearning => 'My learning';

  @override
  String get navLive => 'Live';

  @override
  String get navProfile => 'Profile';

  @override
  String get navDashboard => 'Teach';

  @override
  String get navAdmin => 'Admin';

  @override
  String get searchCourses => 'Search courses';

  @override
  String get allCategories => 'All';

  @override
  String get noCourses => 'No courses yet.';

  @override
  String welcomeUser(String name) {
    return 'Welcome, $name';
  }

  @override
  String get exploreHeadline => 'What do you want to learn today?';

  @override
  String lessonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
      zero: 'No lessons',
    );
    return '$_temp0';
  }

  @override
  String studentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
      zero: 'No students',
    );
    return '$_temp0';
  }

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String byTrainer(String name) {
    return 'By $name';
  }

  @override
  String get enroll => 'Enroll for free';

  @override
  String get enrolled => 'Enrolled';

  @override
  String get enrolledSuccess => 'You are enrolled. Enjoy learning!';

  @override
  String get aboutCourse => 'About this course';

  @override
  String get lessons => 'Lessons';

  @override
  String get quizzes => 'Quizzes';

  @override
  String get recorded => 'Recorded';

  @override
  String get liveSession => 'Live session';

  @override
  String progress(int percent) {
    return '$percent% complete';
  }

  @override
  String get share => 'Share';

  @override
  String shareText(String title) {
    return 'Join me on GeniusWay: $title';
  }

  @override
  String get enrollToAccess => 'Enroll to access lessons and quizzes.';

  @override
  String get noLessons => 'No lessons yet.';

  @override
  String get noQuizzes => 'No quizzes yet.';

  @override
  String get noEnrollments => 'You haven\'t enrolled in any course yet.';

  @override
  String get browseCourses => 'Browse courses';

  @override
  String get markComplete => 'Mark as complete';

  @override
  String get completed => 'Completed';

  @override
  String get openVideo => 'Open video';

  @override
  String get videoUnavailable => 'No video link for this lesson.';

  @override
  String get joinLive => 'Join live session';

  @override
  String get addToCalendar => 'Add to Google Calendar';

  @override
  String startsAt(String date) {
    return 'Starts $date';
  }

  @override
  String get liveNow => 'Live now';

  @override
  String get liveEnded => 'Ended';

  @override
  String get liveUpcoming => 'Upcoming';

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get poweredByJitsi =>
      'Free video room powered by Jitsi Meet — works in the browser and the Jitsi app.';

  @override
  String get startQuiz => 'Start quiz';

  @override
  String get externalQuiz => 'External quiz';

  @override
  String get openQuizLink => 'Open quiz link';

  @override
  String questionOf(int index, int total) {
    return 'Question $index of $total';
  }

  @override
  String get next => 'Next';

  @override
  String get previous => 'Previous';

  @override
  String get submit => 'Submit';

  @override
  String yourScore(int score, int total, int percent) {
    return 'Your score: $score/$total ($percent%)';
  }

  @override
  String get passed => 'Passed — well done!';

  @override
  String get failed => 'Not passed yet. Review the lessons and try again.';

  @override
  String get retake => 'Retake';

  @override
  String get answerAll => 'Please answer every question.';

  @override
  String questionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String passMarkLabel(int percent) {
    return 'Pass mark: $percent%';
  }

  @override
  String get upcomingLive => 'Live sessions';

  @override
  String get noLiveSessions => 'No live sessions scheduled for your courses.';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'Device language';

  @override
  String get signOut => 'Sign out';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get bio => 'Bio';

  @override
  String get roleStudent => 'Learner';

  @override
  String get roleTrainer => 'Trainer';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get pendingApproval => 'Pending approval';

  @override
  String get myResults => 'My quiz results';

  @override
  String get noResults => 'No quiz attempts yet.';

  @override
  String get about => 'About GeniusWay';

  @override
  String get myCourses => 'My courses';

  @override
  String get newCourse => 'New course';

  @override
  String get published => 'Published';

  @override
  String get draft => 'Draft';

  @override
  String get editCourse => 'Edit course';

  @override
  String get courseTitle => 'Course title';

  @override
  String get description => 'Description';

  @override
  String get category => 'Category';

  @override
  String get level => 'Level';

  @override
  String get teachingLanguage => 'Teaching language';

  @override
  String get coverUrl => 'Cover image URL (optional)';

  @override
  String get publishCourse => 'Publish (visible to learners)';

  @override
  String get addLesson => 'Add lesson';

  @override
  String get editLesson => 'Edit lesson';

  @override
  String get lessonTitle => 'Lesson title';

  @override
  String get lessonType => 'Lesson type';

  @override
  String get videoUrl => 'Video link';

  @override
  String get videoUrlHint => 'YouTube, Vimeo, Google Drive or any video link';

  @override
  String get durationMin => 'Duration (minutes)';

  @override
  String get liveDateTime => 'Date and time';

  @override
  String get pickDateTime => 'Pick date and time';

  @override
  String get meetingUrl => 'Meeting link (optional)';

  @override
  String get meetingUrlHint =>
      'Leave empty for a free Jitsi Meet room, or paste a Zoom / Google Meet link';

  @override
  String get order => 'Order';

  @override
  String get addQuiz => 'Add quiz';

  @override
  String get editQuiz => 'Edit quiz';

  @override
  String get quizTitle => 'Quiz title';

  @override
  String get quizType => 'Quiz type';

  @override
  String get internalQuiz => 'Built-in quiz (auto-graded)';

  @override
  String get externalLink => 'External link';

  @override
  String get externalUrl => 'Quiz link';

  @override
  String get externalUrlHint => 'Google Forms, Microsoft Forms, Kahoot…';

  @override
  String get passMark => 'Pass mark (%)';

  @override
  String get addQuestion => 'Add question';

  @override
  String questionN(int n) {
    return 'Question $n';
  }

  @override
  String optionN(int n) {
    return 'Option $n';
  }

  @override
  String get correctAnswerHint => 'Select the correct option';

  @override
  String get addOption => 'Add option';

  @override
  String get results => 'Results';

  @override
  String get accountPending =>
      'Your trainer account is awaiting admin approval. You\'ll be able to create courses once approved.';

  @override
  String get accountRejected =>
      'Your trainer application was not approved. Contact the GeniusWay team for details.';

  @override
  String get emptyTrainerCourses =>
      'Create your first course to start teaching.';

  @override
  String get pendingTrainers => 'Trainer applications';

  @override
  String get allTrainersTitle => 'All trainers';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get noPending => 'No pending applications.';

  @override
  String get approved => 'Approved';

  @override
  String get rejected => 'Rejected';

  @override
  String get saveCourseFirst => 'Save the course details first.';

  @override
  String get catEngCad => 'CAD & 3D modeling';

  @override
  String get catEngBim => 'BIM & architecture';

  @override
  String get catEngCivil => 'Civil & infrastructure';

  @override
  String get catEngRender => 'Visualization & rendering';

  @override
  String get catEngStructural => 'Structural engineering';

  @override
  String get catManagement => 'Management & leadership';

  @override
  String get catHumanDev => 'Human development';

  @override
  String get catLanguages => 'Languages';

  @override
  String get catMedical => 'Medical & health';

  @override
  String get catMethodologies => 'Methodologies & curricula';

  @override
  String get catOther => 'Other';

  @override
  String get engineeringSoftware => 'Engineering software';

  @override
  String get software => 'Software (optional)';

  @override
  String get noSoftware => 'None';

  @override
  String get fieldsTitle => 'Training fields';

  @override
  String get catEngAi => 'Architectural AI';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get orDivider => 'or';

  @override
  String get errGoogleNotReady =>
      'Google sign-in will work once the platform is connected to Firebase. For now, try the demo accounts.';

  @override
  String get errPopupBlocked =>
      'The browser blocked the Google window. Allow pop-ups for this site and try again.';

  @override
  String get errGoogleNotEnabled =>
      'Google sign-in isn\'t enabled for this site yet.';

  @override
  String get errAccountOtherMethod =>
      'This email is already registered with a password. Sign in with your email and password instead.';
}
