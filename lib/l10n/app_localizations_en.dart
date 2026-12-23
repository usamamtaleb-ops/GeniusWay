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
  String get noEnrollments => 'Not enrolled in any course yet.';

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
  String get publishCourse => 'Publish';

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

  @override
  String get registerNow => 'Register now';

  @override
  String get free => 'Free';

  @override
  String priceLyd(int price) {
    return '$price LYD';
  }

  @override
  String get videoLessons => 'Video lessons';

  @override
  String get paidCourseTitle => 'Paid course';

  @override
  String paidCourseBody(int price) {
    return 'This course costs $price LYD. Pay, then send an activation request and we\'ll open it for you.';
  }

  @override
  String get freePreview => 'Free preview';

  @override
  String get coursePrice => 'Course price (LYD)';

  @override
  String get coursePriceHint => '0 means the course is free';

  @override
  String get lessonFreePreview => 'Free preview lesson';

  @override
  String get lessonFreePreviewHint =>
      'Visitors can watch it on the free lessons page without an account';

  @override
  String get paidLocked => 'Part of a paid course';

  @override
  String get starterCoursesTitle => 'Starter courses';

  @override
  String get starterCoursesBody =>
      'Add GeniusWay\'s starter courses (AutoCAD, Civil 3D, SketchUp, Revit, ArchiCAD, 3ds Max, Lumion, V-Ray, Corona, Enscape and more) with their trainers\' names. Courses already added are skipped.';

  @override
  String get addStarterCourses => 'Add starter courses';

  @override
  String starterCoursesAdded(int count) {
    return '$count courses added.';
  }

  @override
  String get certificate => 'Certificate';

  @override
  String get certificateTitle => 'Certificate of Completion';

  @override
  String get certifyThat => 'GeniusWay certifies that';

  @override
  String get completedCourse =>
      'has successfully completed the training course';

  @override
  String get trainerLabel => 'Trainer';

  @override
  String get dateLabel => 'Date';

  @override
  String get certificateNo => 'Certificate no.';

  @override
  String get downloadCertificate => 'Download certificate (PDF)';

  @override
  String get viewCertificate => 'View your certificate';

  @override
  String get certificateReady => 'Congratulations! Your certificate is ready.';

  @override
  String get certificateHint =>
      'Finish all lessons and pass the course quizzes to get your completion certificate.';

  @override
  String get payToOpen => 'Pay to open the course';

  @override
  String get paymentMethods => 'Payment method';

  @override
  String get payByTransfer => 'Bank transfer';

  @override
  String get payBySadad => 'Sadad';

  @override
  String get payByMobicash => 'MobiCash';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get transferNotSet =>
      'The GeniusWay team will add the transfer details soon. You can send your request now and we\'ll contact you.';

  @override
  String payGatewayOpen(String name) {
    return 'Open the $name payment page, pay, then send your request below.';
  }

  @override
  String get openPaymentPage => 'Open payment page';

  @override
  String get paymentReference => 'Transfer number or note';

  @override
  String get paymentReferenceHint => 'Helps us match your payment';

  @override
  String get sendActivationRequest => 'Send activation request';

  @override
  String get paymentRequestSent =>
      'Request sent. The course opens once your payment is confirmed.';

  @override
  String get paymentPending => 'Your activation request is being reviewed';

  @override
  String get paymentRejected =>
      'Your activation request wasn\'t accepted. Contact the team or send it again.';

  @override
  String get paymentRequestsTitle => 'Activation requests';

  @override
  String get noPaymentRequests => 'No requests waiting.';

  @override
  String get activate => 'Activate';

  @override
  String get paymentActivated =>
      'Activated. The trainee can open the course now.';

  @override
  String get paymentSettingsTitle => 'Payment settings';

  @override
  String get transferInstructionsLabel =>
      'Bank transfer details shown to trainees';

  @override
  String get transferInstructionsHint => 'Bank, account name, account number…';

  @override
  String gatewayLinkLabel(String name) {
    return '$name payment page link (from the bank)';
  }

  @override
  String get gatewayHint =>
      'Leave empty to show it as \"coming soon\". Once you paste the https payment page link from your bank and save, trainees can use it.';

  @override
  String lessonsDoneOf(int done, int total) {
    return '$done of $total lessons';
  }

  @override
  String nextLesson(String title) {
    return 'Next: $title';
  }

  @override
  String get allLessonsDone => 'All lessons done';

  @override
  String get passQuizForCertificate =>
      'Pass the course quiz to get your certificate.';

  @override
  String get courseRequirements => 'Certificate requirements';

  @override
  String get filterByTrainer => 'Trainers';

  @override
  String get noRatingsYet => 'New';

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String reviewsCount(int count) {
    return '$count reviews';
  }

  @override
  String get noReviews => 'No reviews yet.';

  @override
  String get rateCourse => 'Rate this course';

  @override
  String get editYourReview => 'Edit your review';

  @override
  String get yourComment => 'Your comment (optional)';

  @override
  String get reviewSaved => 'Thanks, your review is saved.';

  @override
  String get pickStars => 'Choose 1 to 5 stars';

  @override
  String starsOf5(int stars) {
    return '$stars of 5 stars';
  }

  @override
  String get trainerProfileTitle => 'Trainer';

  @override
  String get trainerCourses => 'Courses';

  @override
  String get trainerProfilesTitle => 'Trainer profiles';

  @override
  String get trainerProfilesHint =>
      'Choose a trainer to edit their photo and bio.';

  @override
  String get photoUrl => 'Photo link';

  @override
  String get photoUrlHint => 'A direct link to a picture (https://…)';

  @override
  String get scanToVerify => 'Scan to verify';

  @override
  String get verifyTitle => 'Certificate check';

  @override
  String get verifyValid => 'This certificate is valid';

  @override
  String get verifyNotFound => 'No certificate with this number';

  @override
  String get verifyNotFoundHint =>
      'Check the number printed under the QR code, or ask the trainee for a new copy.';

  @override
  String get traineeLabel => 'Trainee';

  @override
  String get courseLabel => 'Course';

  @override
  String get openGeniusWay => 'Open GeniusWay';

  @override
  String get certificateNotRecorded =>
      'The QR check could not be recorded yet. It will work once you open the certificate again.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get noNotifications => 'Nothing new for now';

  @override
  String get courseActivatedTitle => 'Your course is active';

  @override
  String courseActivatedBody(String course) {
    return '$course is open now. You can start the lessons.';
  }

  @override
  String get liveReminderTitle => 'Live lesson soon';

  @override
  String get liveNowTitle => 'Live lesson on now';

  @override
  String liveReminderBody(String lesson, String time) {
    return '$lesson · $time';
  }

  @override
  String get upcomingLiveSection => 'Coming up';

  @override
  String get earlierSection => 'Earlier';

  @override
  String get browseFreeLessons => 'Browse free lessons';

  @override
  String get noFreeLessons => 'No free lessons yet';

  @override
  String get freeLessonsHint =>
      'Watch sample lessons from our courses, no account needed.';

  @override
  String get signUpToContinue => 'Sign up to continue';

  @override
  String get subscribeAll => 'All-access subscription';

  @override
  String get subscribeAllHint =>
      'Opens every paid course for the length of your plan.';

  @override
  String get noPlansYet => 'Subscription plans aren\'t available yet.';

  @override
  String planMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get orSubscribeAll => 'Or subscribe to all courses';

  @override
  String get startWithSubscription => 'Start with your subscription';

  @override
  String subscriptionEnded(String date) {
    return 'Your subscription ended on $date';
  }

  @override
  String subscriptionUntil(String date) {
    return 'Active until $date';
  }

  @override
  String subscriptionActive(String plan) {
    return 'Subscription: $plan';
  }

  @override
  String get allAccessTitle => 'All-access subscription';

  @override
  String get noSubscription => 'No subscription';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get renewSubscription => 'Renew';

  @override
  String get subscriptionActivatedTitle => 'Your subscription is active';

  @override
  String subscriptionActivatedBody(String plan) {
    return '$plan is on. Every paid course is open to you now.';
  }

  @override
  String get plansTitle => 'Subscription plans';

  @override
  String get plansHint =>
      'Each plan opens all paid courses for its months. Trainees pay the same way as for a course, and you activate the request.';

  @override
  String get addPlan => 'Add a plan';

  @override
  String get planName => 'Plan name';

  @override
  String get planDurationMonths => 'Length (months)';

  @override
  String get planPrice => 'Price (LYD)';

  @override
  String get planInvalid => 'Enter a name, months and a price above 0.';

  @override
  String get siteContentTitle => 'Site pages and links';

  @override
  String get siteContentHint =>
      'Pages with text show as links at the bottom of the site. Empty ones stay hidden.';

  @override
  String get pageAbout => 'About us';

  @override
  String get pageHelp => 'Help and FAQ';

  @override
  String get pageContact => 'Contact us';

  @override
  String get pagePrivacy => 'Privacy policy';

  @override
  String get pageTerms => 'Terms of use';

  @override
  String get pageTextHint =>
      'Plain text. Leave a blank line between paragraphs.';

  @override
  String get notWrittenYet => 'Not written yet';

  @override
  String get socialLinksTitle => 'Social links';

  @override
  String socialLinksCount(int count) {
    return '$count filled in';
  }

  @override
  String get whatsappHint => 'A number with country code, e.g. 2189…';

  @override
  String get achievementsTitle => 'Achievements and recognition';

  @override
  String get addAchievement => 'Add an achievement';

  @override
  String get achievementTitle => 'Title';

  @override
  String get achievementYear => 'Year';

  @override
  String get downloadForOffline => 'Save to watch offline';

  @override
  String get removeDownload => 'Remove saved copy';

  @override
  String get savedForOffline => 'Saved. You can watch it without internet.';

  @override
  String downloading(int percent) {
    return 'Saving… $percent%';
  }

  @override
  String get downloadsTitle => 'Saved lessons';

  @override
  String get noDownloads =>
      'No saved lessons. Open a lesson and tap \"Save to watch offline\".';

  @override
  String get getTheApp => 'Get the GeniusWay app';

  @override
  String get appAndroid => 'Android';

  @override
  String get appIos => 'iPhone (iOS)';

  @override
  String get appLinksTitle => 'App download links';

  @override
  String get appLinkHint =>
      'Leave empty to show the button as \"coming soon\".';

  @override
  String get downloadApp => 'Download the app';

  @override
  String get coursesAndLessons => 'Courses & lessons';

  @override
  String get coursesAndLessonsHint =>
      'Add a lesson with “Add lesson”. “Lessons & quizzes” lets you edit or delete lessons and edit the course. “Hide” takes a course off the site without deleting it.';

  @override
  String get allCoursesTitle => 'All courses';

  @override
  String get siteVideosTitle => 'Platform videos';

  @override
  String get introVideoLabel => 'Welcome video (home page)';

  @override
  String get freeVideoLabel => 'Free lessons video';

  @override
  String get videoLinkHint =>
      'YouTube link, direct .mp4 link, or empty to hide';

  @override
  String get welcomeVideo => 'Meet GeniusWay';

  @override
  String get playVideo => 'Play';

  @override
  String get pauseVideo => 'Pause';

  @override
  String get adminTabOverview => 'Overview';

  @override
  String get adminTabCourses => 'Courses & lessons';

  @override
  String get adminTabUsers => 'Users';

  @override
  String get adminTabCertificates => 'Certificates';

  @override
  String get adminTabSettings => 'Settings';

  @override
  String get statCourses => 'Courses';

  @override
  String get statPublished => 'Published';

  @override
  String get statTrainees => 'Trainees';

  @override
  String get statTrainers => 'Trainers';

  @override
  String get statAdmins => 'Admins';

  @override
  String get statCertificates => 'Certificates';

  @override
  String get statPendingPayments => 'Activation requests';

  @override
  String get adminsTitle => 'Platform admins';

  @override
  String get adminsHint =>
      'Add an admin by the Google email they use. They must have signed in to GeniusWay once.';

  @override
  String get addAdmin => 'Add admin';

  @override
  String get adminEmailLabel => 'Google email';

  @override
  String get adminNotFound =>
      'No account uses this email yet. Ask them to sign in to GeniusWay once, then add them.';

  @override
  String adminAdded(String name) {
    return '$name is now an admin';
  }

  @override
  String get removeAdmin => 'Remove admin';

  @override
  String confirmRemoveAdmin(String name) {
    return 'Remove $name from the admins? They become a learner.';
  }

  @override
  String get ownerBadge => 'Site owner';

  @override
  String get youBadge => 'You';

  @override
  String get usersTitle => 'All users';

  @override
  String get searchUsers => 'Search by name or email';

  @override
  String get changeRole => 'Change role';

  @override
  String get roleChanged => 'Role updated';

  @override
  String get noUsersFound => 'No matching users.';

  @override
  String get certificatesAdminTitle => 'Issued certificates';

  @override
  String get certificatesAdminEmpty =>
      'No certificates yet. A trainee gets one on finishing a course.';

  @override
  String get verifyCertificate => 'Verify';

  @override
  String get manageLessons => 'Lessons & quizzes';

  @override
  String get unpublishCourse => 'Hide';

  @override
  String get courseHidden => 'Course hidden from visitors';

  @override
  String get coursePublished => 'Course published';

  @override
  String get demoTraineeTitle => 'Sample trainee';

  @override
  String get demoTraineeHint =>
      'Adds a fictional trainee, marked “Sample”, who is halfway through the Civil 3D course and holds a sample certificate, so you can see how progress and certificates look. Remove it any time.';

  @override
  String get addDemoTrainee => 'Add sample trainee';

  @override
  String get removeDemoTrainee => 'Remove sample trainee';

  @override
  String get demoBadge => 'Sample';

  @override
  String get demoAdded => 'Sample trainee added';

  @override
  String get demoRemoved => 'Sample trainee removed';

  @override
  String get traineeCourses => 'Courses and progress';

  @override
  String get traineeCertificates => 'Certificates';

  @override
  String lessonsProgress(int done, int total) {
    return '$done of $total lessons';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get refreshed => 'Everything is up to date';

  @override
  String get regFormTitle => 'Registration';

  @override
  String get regOpenForm => 'Register for a course or lecture';

  @override
  String get regChoose => 'What are you registering for?';

  @override
  String get regOtherCourse => 'Another course / not decided yet';

  @override
  String get regTrainer => 'Trainer';

  @override
  String get regWhen => 'Date & time';

  @override
  String get regPlace => 'Place';

  @override
  String get regFullName => 'Full name';

  @override
  String get regPhone => 'WhatsApp / phone number';

  @override
  String get regPhoneHint => 'e.g. 0912345678 or +218 91…';

  @override
  String get regEmail => 'Email (optional)';

  @override
  String get regCity => 'City';

  @override
  String get regSpecialty => 'Field of study / work (optional)';

  @override
  String get regSpecialtyHint => 'e.g. architect, civil engineering student';

  @override
  String get regNotes => 'Notes (optional)';

  @override
  String get regSubmit => 'Register';

  @override
  String get regRequired => 'Required';

  @override
  String get regInvalidPhone => 'Enter a valid phone number';

  @override
  String get regInvalidEmail => 'Enter a valid email';

  @override
  String get regClosed => 'Registration for this form is closed.';

  @override
  String get regNotFound => 'This registration form was not found.';

  @override
  String get regDoneTitle => 'Registration received';

  @override
  String regDoneBody(String name) {
    return 'Thank you $name. Your registration is saved; please confirm it on WhatsApp so we can reach you.';
  }

  @override
  String get regConfirmWhatsapp => 'Confirm on WhatsApp';

  @override
  String get regAnother => 'Register another person';

  @override
  String get regMessageHeader => 'New registration — GeniusWay';

  @override
  String get regLabelForm => 'Registering for';

  @override
  String get adminTabRegistrations => 'Registrations';

  @override
  String get regFormsTitle => 'Registration forms';

  @override
  String get regFormsHint =>
      'Share a form\'s link in posts and groups (in place of Google Forms). People register without an account.';

  @override
  String get regGeneralForm => 'General form (all courses)';

  @override
  String get regAddForm => 'Add a form';

  @override
  String get regEditForm => 'Edit form';

  @override
  String get regFieldTitle => 'Title';

  @override
  String get regFieldDescription => 'Description';

  @override
  String get regFieldWhen => 'Date & time (as written)';

  @override
  String get regFieldPlace => 'Place';

  @override
  String get regFieldPrice => 'Price (e.g. free, 150 LYD)';

  @override
  String get regFieldImage => 'Poster image link (optional)';

  @override
  String get regFormOpen => 'Open for registration';

  @override
  String get regNotifyTitle => 'Where registrations are sent';

  @override
  String get regNotifyWhatsapp => 'WhatsApp number';

  @override
  String get regNotifyEmail => 'Email (sent automatically)';

  @override
  String get regNotifyEmailHint =>
      'The first registration asks you by email to confirm this address once.';

  @override
  String get regListTitle => 'Registrations received';

  @override
  String get regNone => 'No registrations yet.';

  @override
  String regCount(int count) {
    return '$count registrations';
  }

  @override
  String get regCopyAll => 'Copy as table';

  @override
  String get regTableCopied => 'Copied. Paste into Excel or Google Sheets.';

  @override
  String get regChat => 'Message on WhatsApp';

  @override
  String get regShareLink => 'Share registration link';

  @override
  String get regAllForms => 'All forms';

  @override
  String get regDemoNote =>
      'Demo mode: registrations here are lost on refresh. They still reach you on WhatsApp (and email, if set).';

  @override
  String get regSentAt => 'Registered on';

  @override
  String get updateAvailableTitle => 'New version available';

  @override
  String get updateAvailableBody =>
      'A newer version of the GeniusWay app is ready. Download it and install it to get the latest changes.';

  @override
  String get later => 'Later';

  @override
  String get downloadUpdate => 'Download update';

  @override
  String get upToDate => 'You have the latest version';
}
