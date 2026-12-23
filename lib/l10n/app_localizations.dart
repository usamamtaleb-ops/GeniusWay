import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'GeniusWay'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Training & Development'**
  String get tagline;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this item? This cannot be undone.'**
  String get confirmDelete;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get register;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'A password reset link was sent to your email.'**
  String get resetSent;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New to GeniusWay? Create an account'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccount;

  /// No description provided for @iAmTrainer.
  ///
  /// In en, this message translates to:
  /// **'I want to join as a trainer'**
  String get iAmTrainer;

  /// No description provided for @specialty.
  ///
  /// In en, this message translates to:
  /// **'Specialty'**
  String get specialty;

  /// No description provided for @trainerPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Trainer accounts are reviewed by the admin before you can publish courses.'**
  String get trainerPendingNote;

  /// No description provided for @demoBanner.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: data is not saved. Try student@geniusway.app, ibrahim@geniusway.app, usama@geniusway.app or admin@geniusway.app with password 123456.'**
  String get demoBanner;

  /// No description provided for @errInvalidCredential.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get errInvalidCredential;

  /// No description provided for @errEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered.'**
  String get errEmailInUse;

  /// No description provided for @errWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get errWeakPassword;

  /// No description provided for @errInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errInvalidEmail;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection.'**
  String get errNetwork;

  /// No description provided for @errPermission.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get errPermission;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navMyLearning.
  ///
  /// In en, this message translates to:
  /// **'My learning'**
  String get navMyLearning;

  /// No description provided for @navLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get navLive;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Teach'**
  String get navDashboard;

  /// No description provided for @navAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get navAdmin;

  /// No description provided for @searchCourses.
  ///
  /// In en, this message translates to:
  /// **'Search courses'**
  String get searchCourses;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @noCourses.
  ///
  /// In en, this message translates to:
  /// **'No courses yet.'**
  String get noCourses;

  /// No description provided for @welcomeUser.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeUser(String name);

  /// No description provided for @exploreHeadline.
  ///
  /// In en, this message translates to:
  /// **'What do you want to learn today?'**
  String get exploreHeadline;

  /// No description provided for @lessonsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No lessons} =1{1 lesson} other{{count} lessons}}'**
  String lessonsCount(int count);

  /// No description provided for @studentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No students} =1{1 student} other{{count} students}}'**
  String studentsCount(int count);

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutes(int count);

  /// No description provided for @levelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelAdvanced;

  /// No description provided for @byTrainer.
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String byTrainer(String name);

  /// No description provided for @enroll.
  ///
  /// In en, this message translates to:
  /// **'Enroll for free'**
  String get enroll;

  /// No description provided for @enrolled.
  ///
  /// In en, this message translates to:
  /// **'Enrolled'**
  String get enrolled;

  /// No description provided for @enrolledSuccess.
  ///
  /// In en, this message translates to:
  /// **'You are enrolled. Enjoy learning!'**
  String get enrolledSuccess;

  /// No description provided for @aboutCourse.
  ///
  /// In en, this message translates to:
  /// **'About this course'**
  String get aboutCourse;

  /// No description provided for @lessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessons;

  /// No description provided for @quizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get quizzes;

  /// No description provided for @recorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get recorded;

  /// No description provided for @liveSession.
  ///
  /// In en, this message translates to:
  /// **'Live session'**
  String get liveSession;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String progress(int percent);

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'Join me on GeniusWay: {title}'**
  String shareText(String title);

  /// No description provided for @enrollToAccess.
  ///
  /// In en, this message translates to:
  /// **'Enroll to access lessons and quizzes.'**
  String get enrollToAccess;

  /// No description provided for @noLessons.
  ///
  /// In en, this message translates to:
  /// **'No lessons yet.'**
  String get noLessons;

  /// No description provided for @noQuizzes.
  ///
  /// In en, this message translates to:
  /// **'No quizzes yet.'**
  String get noQuizzes;

  /// No description provided for @noEnrollments.
  ///
  /// In en, this message translates to:
  /// **'Not enrolled in any course yet.'**
  String get noEnrollments;

  /// No description provided for @browseCourses.
  ///
  /// In en, this message translates to:
  /// **'Browse courses'**
  String get browseCourses;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark as complete'**
  String get markComplete;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @openVideo.
  ///
  /// In en, this message translates to:
  /// **'Open video'**
  String get openVideo;

  /// No description provided for @videoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No video link for this lesson.'**
  String get videoUnavailable;

  /// No description provided for @joinLive.
  ///
  /// In en, this message translates to:
  /// **'Join live session'**
  String get joinLive;

  /// No description provided for @addToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to Google Calendar'**
  String get addToCalendar;

  /// No description provided for @startsAt.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String startsAt(String date);

  /// No description provided for @liveNow.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get liveNow;

  /// No description provided for @liveEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get liveEnded;

  /// No description provided for @liveUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get liveUpcoming;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @poweredByJitsi.
  ///
  /// In en, this message translates to:
  /// **'Free video room powered by Jitsi Meet — works in the browser and the Jitsi app.'**
  String get poweredByJitsi;

  /// No description provided for @startQuiz.
  ///
  /// In en, this message translates to:
  /// **'Start quiz'**
  String get startQuiz;

  /// No description provided for @externalQuiz.
  ///
  /// In en, this message translates to:
  /// **'External quiz'**
  String get externalQuiz;

  /// No description provided for @openQuizLink.
  ///
  /// In en, this message translates to:
  /// **'Open quiz link'**
  String get openQuizLink;

  /// No description provided for @questionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {index} of {total}'**
  String questionOf(int index, int total);

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @yourScore.
  ///
  /// In en, this message translates to:
  /// **'Your score: {score}/{total} ({percent}%)'**
  String yourScore(int score, int total, int percent);

  /// No description provided for @passed.
  ///
  /// In en, this message translates to:
  /// **'Passed — well done!'**
  String get passed;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Not passed yet. Review the lessons and try again.'**
  String get failed;

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @answerAll.
  ///
  /// In en, this message translates to:
  /// **'Please answer every question.'**
  String get answerAll;

  /// No description provided for @questionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question} other{{count} questions}}'**
  String questionsCount(int count);

  /// No description provided for @passMarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Pass mark: {percent}%'**
  String passMarkLabel(int percent);

  /// No description provided for @upcomingLive.
  ///
  /// In en, this message translates to:
  /// **'Live sessions'**
  String get upcomingLive;

  /// No description provided for @noLiveSessions.
  ///
  /// In en, this message translates to:
  /// **'No live sessions scheduled for your courses.'**
  String get noLiveSessions;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get systemDefault;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @bio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get bio;

  /// No description provided for @roleStudent.
  ///
  /// In en, this message translates to:
  /// **'Learner'**
  String get roleStudent;

  /// No description provided for @roleTrainer.
  ///
  /// In en, this message translates to:
  /// **'Trainer'**
  String get roleTrainer;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get roleAdmin;

  /// No description provided for @pendingApproval.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get pendingApproval;

  /// No description provided for @myResults.
  ///
  /// In en, this message translates to:
  /// **'My quiz results'**
  String get myResults;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No quiz attempts yet.'**
  String get noResults;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About GeniusWay'**
  String get about;

  /// No description provided for @myCourses.
  ///
  /// In en, this message translates to:
  /// **'My courses'**
  String get myCourses;

  /// No description provided for @newCourse.
  ///
  /// In en, this message translates to:
  /// **'New course'**
  String get newCourse;

  /// No description provided for @published.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get published;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @editCourse.
  ///
  /// In en, this message translates to:
  /// **'Edit course'**
  String get editCourse;

  /// No description provided for @courseTitle.
  ///
  /// In en, this message translates to:
  /// **'Course title'**
  String get courseTitle;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @teachingLanguage.
  ///
  /// In en, this message translates to:
  /// **'Teaching language'**
  String get teachingLanguage;

  /// No description provided for @coverUrl.
  ///
  /// In en, this message translates to:
  /// **'Cover image URL (optional)'**
  String get coverUrl;

  /// No description provided for @publishCourse.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publishCourse;

  /// No description provided for @addLesson.
  ///
  /// In en, this message translates to:
  /// **'Add lesson'**
  String get addLesson;

  /// No description provided for @editLesson.
  ///
  /// In en, this message translates to:
  /// **'Edit lesson'**
  String get editLesson;

  /// No description provided for @lessonTitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson title'**
  String get lessonTitle;

  /// No description provided for @lessonType.
  ///
  /// In en, this message translates to:
  /// **'Lesson type'**
  String get lessonType;

  /// No description provided for @videoUrl.
  ///
  /// In en, this message translates to:
  /// **'Video link'**
  String get videoUrl;

  /// No description provided for @videoUrlHint.
  ///
  /// In en, this message translates to:
  /// **'YouTube, Vimeo, Google Drive or any video link'**
  String get videoUrlHint;

  /// No description provided for @durationMin.
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get durationMin;

  /// No description provided for @liveDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get liveDateTime;

  /// No description provided for @pickDateTime.
  ///
  /// In en, this message translates to:
  /// **'Pick date and time'**
  String get pickDateTime;

  /// No description provided for @meetingUrl.
  ///
  /// In en, this message translates to:
  /// **'Meeting link (optional)'**
  String get meetingUrl;

  /// No description provided for @meetingUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for a free Jitsi Meet room, or paste a Zoom / Google Meet link'**
  String get meetingUrlHint;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @addQuiz.
  ///
  /// In en, this message translates to:
  /// **'Add quiz'**
  String get addQuiz;

  /// No description provided for @editQuiz.
  ///
  /// In en, this message translates to:
  /// **'Edit quiz'**
  String get editQuiz;

  /// No description provided for @quizTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz title'**
  String get quizTitle;

  /// No description provided for @quizType.
  ///
  /// In en, this message translates to:
  /// **'Quiz type'**
  String get quizType;

  /// No description provided for @internalQuiz.
  ///
  /// In en, this message translates to:
  /// **'Built-in quiz (auto-graded)'**
  String get internalQuiz;

  /// No description provided for @externalLink.
  ///
  /// In en, this message translates to:
  /// **'External link'**
  String get externalLink;

  /// No description provided for @externalUrl.
  ///
  /// In en, this message translates to:
  /// **'Quiz link'**
  String get externalUrl;

  /// No description provided for @externalUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Google Forms, Microsoft Forms, Kahoot…'**
  String get externalUrlHint;

  /// No description provided for @passMark.
  ///
  /// In en, this message translates to:
  /// **'Pass mark (%)'**
  String get passMark;

  /// No description provided for @addQuestion.
  ///
  /// In en, this message translates to:
  /// **'Add question'**
  String get addQuestion;

  /// No description provided for @questionN.
  ///
  /// In en, this message translates to:
  /// **'Question {n}'**
  String questionN(int n);

  /// No description provided for @optionN.
  ///
  /// In en, this message translates to:
  /// **'Option {n}'**
  String optionN(int n);

  /// No description provided for @correctAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Select the correct option'**
  String get correctAnswerHint;

  /// No description provided for @addOption.
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get addOption;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @accountPending.
  ///
  /// In en, this message translates to:
  /// **'Your trainer account is awaiting admin approval. You\'ll be able to create courses once approved.'**
  String get accountPending;

  /// No description provided for @accountRejected.
  ///
  /// In en, this message translates to:
  /// **'Your trainer application was not approved. Contact the GeniusWay team for details.'**
  String get accountRejected;

  /// No description provided for @emptyTrainerCourses.
  ///
  /// In en, this message translates to:
  /// **'Create your first course to start teaching.'**
  String get emptyTrainerCourses;

  /// No description provided for @pendingTrainers.
  ///
  /// In en, this message translates to:
  /// **'Trainer applications'**
  String get pendingTrainers;

  /// No description provided for @allTrainersTitle.
  ///
  /// In en, this message translates to:
  /// **'All trainers'**
  String get allTrainersTitle;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @noPending.
  ///
  /// In en, this message translates to:
  /// **'No pending applications.'**
  String get noPending;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @saveCourseFirst.
  ///
  /// In en, this message translates to:
  /// **'Save the course details first.'**
  String get saveCourseFirst;

  /// No description provided for @catEngCad.
  ///
  /// In en, this message translates to:
  /// **'CAD & 3D modeling'**
  String get catEngCad;

  /// No description provided for @catEngBim.
  ///
  /// In en, this message translates to:
  /// **'BIM & architecture'**
  String get catEngBim;

  /// No description provided for @catEngCivil.
  ///
  /// In en, this message translates to:
  /// **'Civil & infrastructure'**
  String get catEngCivil;

  /// No description provided for @catEngRender.
  ///
  /// In en, this message translates to:
  /// **'Visualization & rendering'**
  String get catEngRender;

  /// No description provided for @catEngStructural.
  ///
  /// In en, this message translates to:
  /// **'Structural engineering'**
  String get catEngStructural;

  /// No description provided for @catManagement.
  ///
  /// In en, this message translates to:
  /// **'Management & leadership'**
  String get catManagement;

  /// No description provided for @catHumanDev.
  ///
  /// In en, this message translates to:
  /// **'Human development'**
  String get catHumanDev;

  /// No description provided for @catLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get catLanguages;

  /// No description provided for @catMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical & health'**
  String get catMedical;

  /// No description provided for @catMethodologies.
  ///
  /// In en, this message translates to:
  /// **'Methodologies & curricula'**
  String get catMethodologies;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @engineeringSoftware.
  ///
  /// In en, this message translates to:
  /// **'Engineering software'**
  String get engineeringSoftware;

  /// No description provided for @software.
  ///
  /// In en, this message translates to:
  /// **'Software (optional)'**
  String get software;

  /// No description provided for @noSoftware.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noSoftware;

  /// No description provided for @fieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Training fields'**
  String get fieldsTitle;

  /// No description provided for @catEngAi.
  ///
  /// In en, this message translates to:
  /// **'Architectural AI'**
  String get catEngAi;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @errGoogleNotReady.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in will work once the platform is connected to Firebase. For now, try the demo accounts.'**
  String get errGoogleNotReady;

  /// No description provided for @errPopupBlocked.
  ///
  /// In en, this message translates to:
  /// **'The browser blocked the Google window. Allow pop-ups for this site and try again.'**
  String get errPopupBlocked;

  /// No description provided for @errGoogleNotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in isn\'t enabled for this site yet.'**
  String get errGoogleNotEnabled;

  /// No description provided for @errAccountOtherMethod.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered with a password. Sign in with your email and password instead.'**
  String get errAccountOtherMethod;

  /// No description provided for @registerNow.
  ///
  /// In en, this message translates to:
  /// **'Register now'**
  String get registerNow;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @priceLyd.
  ///
  /// In en, this message translates to:
  /// **'{price} LYD'**
  String priceLyd(int price);

  /// No description provided for @videoLessons.
  ///
  /// In en, this message translates to:
  /// **'Video lessons'**
  String get videoLessons;

  /// No description provided for @paidCourseTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid course'**
  String get paidCourseTitle;

  /// No description provided for @paidCourseBody.
  ///
  /// In en, this message translates to:
  /// **'This course costs {price} LYD. Pay, then send an activation request and we\'ll open it for you.'**
  String paidCourseBody(int price);

  /// No description provided for @freePreview.
  ///
  /// In en, this message translates to:
  /// **'Free preview'**
  String get freePreview;

  /// No description provided for @coursePrice.
  ///
  /// In en, this message translates to:
  /// **'Course price (LYD)'**
  String get coursePrice;

  /// No description provided for @coursePriceHint.
  ///
  /// In en, this message translates to:
  /// **'0 means the course is free'**
  String get coursePriceHint;

  /// No description provided for @lessonFreePreview.
  ///
  /// In en, this message translates to:
  /// **'Free preview lesson'**
  String get lessonFreePreview;

  /// No description provided for @lessonFreePreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Visitors can watch it on the free lessons page without an account'**
  String get lessonFreePreviewHint;

  /// No description provided for @paidLocked.
  ///
  /// In en, this message translates to:
  /// **'Part of a paid course'**
  String get paidLocked;

  /// No description provided for @starterCoursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Starter courses'**
  String get starterCoursesTitle;

  /// No description provided for @starterCoursesBody.
  ///
  /// In en, this message translates to:
  /// **'Add GeniusWay\'s starter courses (AutoCAD, Civil 3D, SketchUp, Revit, ArchiCAD, 3ds Max, Lumion, V-Ray, Corona, Enscape and more) with their trainers\' names. Courses already added are skipped.'**
  String get starterCoursesBody;

  /// No description provided for @addStarterCourses.
  ///
  /// In en, this message translates to:
  /// **'Add starter courses'**
  String get addStarterCourses;

  /// No description provided for @starterCoursesAdded.
  ///
  /// In en, this message translates to:
  /// **'{count} courses added.'**
  String starterCoursesAdded(int count);

  /// No description provided for @certificate.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get certificate;

  /// No description provided for @certificateTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate of Completion'**
  String get certificateTitle;

  /// No description provided for @certifyThat.
  ///
  /// In en, this message translates to:
  /// **'GeniusWay certifies that'**
  String get certifyThat;

  /// No description provided for @completedCourse.
  ///
  /// In en, this message translates to:
  /// **'has successfully completed the training course'**
  String get completedCourse;

  /// No description provided for @trainerLabel.
  ///
  /// In en, this message translates to:
  /// **'Trainer'**
  String get trainerLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @certificateNo.
  ///
  /// In en, this message translates to:
  /// **'Certificate no.'**
  String get certificateNo;

  /// No description provided for @downloadCertificate.
  ///
  /// In en, this message translates to:
  /// **'Download certificate (PDF)'**
  String get downloadCertificate;

  /// No description provided for @viewCertificate.
  ///
  /// In en, this message translates to:
  /// **'View your certificate'**
  String get viewCertificate;

  /// No description provided for @certificateReady.
  ///
  /// In en, this message translates to:
  /// **'Congratulations! Your certificate is ready.'**
  String get certificateReady;

  /// No description provided for @certificateHint.
  ///
  /// In en, this message translates to:
  /// **'Finish all lessons and pass the course quizzes to get your completion certificate.'**
  String get certificateHint;

  /// No description provided for @payToOpen.
  ///
  /// In en, this message translates to:
  /// **'Pay to open the course'**
  String get payToOpen;

  /// No description provided for @paymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethods;

  /// No description provided for @payByTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get payByTransfer;

  /// No description provided for @payBySadad.
  ///
  /// In en, this message translates to:
  /// **'Sadad'**
  String get payBySadad;

  /// No description provided for @payByMobicash.
  ///
  /// In en, this message translates to:
  /// **'MobiCash'**
  String get payByMobicash;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @transferNotSet.
  ///
  /// In en, this message translates to:
  /// **'The GeniusWay team will add the transfer details soon. You can send your request now and we\'ll contact you.'**
  String get transferNotSet;

  /// No description provided for @payGatewayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the {name} payment page, pay, then send your request below.'**
  String payGatewayOpen(String name);

  /// No description provided for @openPaymentPage.
  ///
  /// In en, this message translates to:
  /// **'Open payment page'**
  String get openPaymentPage;

  /// No description provided for @paymentReference.
  ///
  /// In en, this message translates to:
  /// **'Transfer number or note'**
  String get paymentReference;

  /// No description provided for @paymentReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'Helps us match your payment'**
  String get paymentReferenceHint;

  /// No description provided for @sendActivationRequest.
  ///
  /// In en, this message translates to:
  /// **'Send activation request'**
  String get sendActivationRequest;

  /// No description provided for @paymentRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. The course opens once your payment is confirmed.'**
  String get paymentRequestSent;

  /// No description provided for @paymentPending.
  ///
  /// In en, this message translates to:
  /// **'Your activation request is being reviewed'**
  String get paymentPending;

  /// No description provided for @paymentRejected.
  ///
  /// In en, this message translates to:
  /// **'Your activation request wasn\'t accepted. Contact the team or send it again.'**
  String get paymentRejected;

  /// No description provided for @paymentRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Activation requests'**
  String get paymentRequestsTitle;

  /// No description provided for @noPaymentRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests waiting.'**
  String get noPaymentRequests;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @paymentActivated.
  ///
  /// In en, this message translates to:
  /// **'Activated. The trainee can open the course now.'**
  String get paymentActivated;

  /// No description provided for @paymentSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment settings'**
  String get paymentSettingsTitle;

  /// No description provided for @transferInstructionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer details shown to trainees'**
  String get transferInstructionsLabel;

  /// No description provided for @transferInstructionsHint.
  ///
  /// In en, this message translates to:
  /// **'Bank, account name, account number…'**
  String get transferInstructionsHint;

  /// No description provided for @gatewayLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'{name} payment page link (from the bank)'**
  String gatewayLinkLabel(String name);

  /// No description provided for @gatewayHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to show it as \"coming soon\". Once you paste the https payment page link from your bank and save, trainees can use it.'**
  String get gatewayHint;

  /// No description provided for @lessonsDoneOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons'**
  String lessonsDoneOf(int done, int total);

  /// No description provided for @nextLesson.
  ///
  /// In en, this message translates to:
  /// **'Next: {title}'**
  String nextLesson(String title);

  /// No description provided for @allLessonsDone.
  ///
  /// In en, this message translates to:
  /// **'All lessons done'**
  String get allLessonsDone;

  /// No description provided for @passQuizForCertificate.
  ///
  /// In en, this message translates to:
  /// **'Pass the course quiz to get your certificate.'**
  String get passQuizForCertificate;

  /// No description provided for @courseRequirements.
  ///
  /// In en, this message translates to:
  /// **'Certificate requirements'**
  String get courseRequirements;

  /// No description provided for @filterByTrainer.
  ///
  /// In en, this message translates to:
  /// **'Trainers'**
  String get filterByTrainer;

  /// No description provided for @noRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get noRatingsYet;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String reviewsCount(int count);

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get noReviews;

  /// No description provided for @rateCourse.
  ///
  /// In en, this message translates to:
  /// **'Rate this course'**
  String get rateCourse;

  /// No description provided for @editYourReview.
  ///
  /// In en, this message translates to:
  /// **'Edit your review'**
  String get editYourReview;

  /// No description provided for @yourComment.
  ///
  /// In en, this message translates to:
  /// **'Your comment (optional)'**
  String get yourComment;

  /// No description provided for @reviewSaved.
  ///
  /// In en, this message translates to:
  /// **'Thanks, your review is saved.'**
  String get reviewSaved;

  /// No description provided for @pickStars.
  ///
  /// In en, this message translates to:
  /// **'Choose 1 to 5 stars'**
  String get pickStars;

  /// No description provided for @starsOf5.
  ///
  /// In en, this message translates to:
  /// **'{stars} of 5 stars'**
  String starsOf5(int stars);

  /// No description provided for @trainerProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Trainer'**
  String get trainerProfileTitle;

  /// No description provided for @trainerCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get trainerCourses;

  /// No description provided for @trainerProfilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Trainer profiles'**
  String get trainerProfilesTitle;

  /// No description provided for @trainerProfilesHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a trainer to edit their photo and bio.'**
  String get trainerProfilesHint;

  /// No description provided for @photoUrl.
  ///
  /// In en, this message translates to:
  /// **'Photo link'**
  String get photoUrl;

  /// No description provided for @photoUrlHint.
  ///
  /// In en, this message translates to:
  /// **'A direct link to a picture (https://…)'**
  String get photoUrlHint;

  /// No description provided for @scanToVerify.
  ///
  /// In en, this message translates to:
  /// **'Scan to verify'**
  String get scanToVerify;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate check'**
  String get verifyTitle;

  /// No description provided for @verifyValid.
  ///
  /// In en, this message translates to:
  /// **'This certificate is valid'**
  String get verifyValid;

  /// No description provided for @verifyNotFound.
  ///
  /// In en, this message translates to:
  /// **'No certificate with this number'**
  String get verifyNotFound;

  /// No description provided for @verifyNotFoundHint.
  ///
  /// In en, this message translates to:
  /// **'Check the number printed under the QR code, or ask the trainee for a new copy.'**
  String get verifyNotFoundHint;

  /// No description provided for @traineeLabel.
  ///
  /// In en, this message translates to:
  /// **'Trainee'**
  String get traineeLabel;

  /// No description provided for @courseLabel.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get courseLabel;

  /// No description provided for @openGeniusWay.
  ///
  /// In en, this message translates to:
  /// **'Open GeniusWay'**
  String get openGeniusWay;

  /// No description provided for @certificateNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'The QR check could not be recorded yet. It will work once you open the certificate again.'**
  String get certificateNotRecorded;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'Nothing new for now'**
  String get noNotifications;

  /// No description provided for @courseActivatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your course is active'**
  String get courseActivatedTitle;

  /// No description provided for @courseActivatedBody.
  ///
  /// In en, this message translates to:
  /// **'{course} is open now. You can start the lessons.'**
  String courseActivatedBody(String course);

  /// No description provided for @liveReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Live lesson soon'**
  String get liveReminderTitle;

  /// No description provided for @liveNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Live lesson on now'**
  String get liveNowTitle;

  /// No description provided for @liveReminderBody.
  ///
  /// In en, this message translates to:
  /// **'{lesson} · {time}'**
  String liveReminderBody(String lesson, String time);

  /// No description provided for @upcomingLiveSection.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get upcomingLiveSection;

  /// No description provided for @earlierSection.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get earlierSection;

  /// No description provided for @browseFreeLessons.
  ///
  /// In en, this message translates to:
  /// **'Browse free lessons'**
  String get browseFreeLessons;

  /// No description provided for @noFreeLessons.
  ///
  /// In en, this message translates to:
  /// **'No free lessons yet'**
  String get noFreeLessons;

  /// No description provided for @freeLessonsHint.
  ///
  /// In en, this message translates to:
  /// **'Watch sample lessons from our courses, no account needed.'**
  String get freeLessonsHint;

  /// No description provided for @signUpToContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign up to continue'**
  String get signUpToContinue;

  /// No description provided for @subscribeAll.
  ///
  /// In en, this message translates to:
  /// **'All-access subscription'**
  String get subscribeAll;

  /// No description provided for @subscribeAllHint.
  ///
  /// In en, this message translates to:
  /// **'Opens every paid course for the length of your plan.'**
  String get subscribeAllHint;

  /// No description provided for @noPlansYet.
  ///
  /// In en, this message translates to:
  /// **'Subscription plans aren\'t available yet.'**
  String get noPlansYet;

  /// No description provided for @planMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String planMonths(int count);

  /// No description provided for @orSubscribeAll.
  ///
  /// In en, this message translates to:
  /// **'Or subscribe to all courses'**
  String get orSubscribeAll;

  /// No description provided for @startWithSubscription.
  ///
  /// In en, this message translates to:
  /// **'Start with your subscription'**
  String get startWithSubscription;

  /// No description provided for @subscriptionEnded.
  ///
  /// In en, this message translates to:
  /// **'Your subscription ended on {date}'**
  String subscriptionEnded(String date);

  /// No description provided for @subscriptionUntil.
  ///
  /// In en, this message translates to:
  /// **'Active until {date}'**
  String subscriptionUntil(String date);

  /// No description provided for @subscriptionActive.
  ///
  /// In en, this message translates to:
  /// **'Subscription: {plan}'**
  String subscriptionActive(String plan);

  /// No description provided for @allAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'All-access subscription'**
  String get allAccessTitle;

  /// No description provided for @noSubscription.
  ///
  /// In en, this message translates to:
  /// **'No subscription'**
  String get noSubscription;

  /// No description provided for @subscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// No description provided for @renewSubscription.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get renewSubscription;

  /// No description provided for @subscriptionActivatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is active'**
  String get subscriptionActivatedTitle;

  /// No description provided for @subscriptionActivatedBody.
  ///
  /// In en, this message translates to:
  /// **'{plan} is on. Every paid course is open to you now.'**
  String subscriptionActivatedBody(String plan);

  /// No description provided for @plansTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription plans'**
  String get plansTitle;

  /// No description provided for @plansHint.
  ///
  /// In en, this message translates to:
  /// **'Each plan opens all paid courses for its months. Trainees pay the same way as for a course, and you activate the request.'**
  String get plansHint;

  /// No description provided for @addPlan.
  ///
  /// In en, this message translates to:
  /// **'Add a plan'**
  String get addPlan;

  /// No description provided for @planName.
  ///
  /// In en, this message translates to:
  /// **'Plan name'**
  String get planName;

  /// No description provided for @planDurationMonths.
  ///
  /// In en, this message translates to:
  /// **'Length (months)'**
  String get planDurationMonths;

  /// No description provided for @planPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (LYD)'**
  String get planPrice;

  /// No description provided for @planInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a name, months and a price above 0.'**
  String get planInvalid;

  /// No description provided for @siteContentTitle.
  ///
  /// In en, this message translates to:
  /// **'Site pages and links'**
  String get siteContentTitle;

  /// No description provided for @siteContentHint.
  ///
  /// In en, this message translates to:
  /// **'Pages with text show as links at the bottom of the site. Empty ones stay hidden.'**
  String get siteContentHint;

  /// No description provided for @pageAbout.
  ///
  /// In en, this message translates to:
  /// **'About us'**
  String get pageAbout;

  /// No description provided for @pageHelp.
  ///
  /// In en, this message translates to:
  /// **'Help and FAQ'**
  String get pageHelp;

  /// No description provided for @pageContact.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get pageContact;

  /// No description provided for @pagePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get pagePrivacy;

  /// No description provided for @pageTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get pageTerms;

  /// No description provided for @pageTextHint.
  ///
  /// In en, this message translates to:
  /// **'Plain text. Leave a blank line between paragraphs.'**
  String get pageTextHint;

  /// No description provided for @notWrittenYet.
  ///
  /// In en, this message translates to:
  /// **'Not written yet'**
  String get notWrittenYet;

  /// No description provided for @socialLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Social links'**
  String get socialLinksTitle;

  /// No description provided for @socialLinksCount.
  ///
  /// In en, this message translates to:
  /// **'{count} filled in'**
  String socialLinksCount(int count);

  /// No description provided for @whatsappHint.
  ///
  /// In en, this message translates to:
  /// **'A number with country code, e.g. 2189…'**
  String get whatsappHint;

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements and recognition'**
  String get achievementsTitle;

  /// No description provided for @addAchievement.
  ///
  /// In en, this message translates to:
  /// **'Add an achievement'**
  String get addAchievement;

  /// No description provided for @achievementTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get achievementTitle;

  /// No description provided for @achievementYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get achievementYear;

  /// No description provided for @downloadForOffline.
  ///
  /// In en, this message translates to:
  /// **'Save to watch offline'**
  String get downloadForOffline;

  /// No description provided for @removeDownload.
  ///
  /// In en, this message translates to:
  /// **'Remove saved copy'**
  String get removeDownload;

  /// No description provided for @savedForOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved. You can watch it without internet.'**
  String get savedForOffline;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Saving… {percent}%'**
  String downloading(int percent);

  /// No description provided for @downloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved lessons'**
  String get downloadsTitle;

  /// No description provided for @noDownloads.
  ///
  /// In en, this message translates to:
  /// **'No saved lessons. Open a lesson and tap \"Save to watch offline\".'**
  String get noDownloads;

  /// No description provided for @getTheApp.
  ///
  /// In en, this message translates to:
  /// **'Get the GeniusWay app'**
  String get getTheApp;

  /// No description provided for @appAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get appAndroid;

  /// No description provided for @appIos.
  ///
  /// In en, this message translates to:
  /// **'iPhone (iOS)'**
  String get appIos;

  /// No description provided for @appLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'App download links'**
  String get appLinksTitle;

  /// No description provided for @appLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to show the button as \"coming soon\".'**
  String get appLinkHint;

  /// No description provided for @downloadApp.
  ///
  /// In en, this message translates to:
  /// **'Download the app'**
  String get downloadApp;

  /// No description provided for @coursesAndLessons.
  ///
  /// In en, this message translates to:
  /// **'Courses & lessons'**
  String get coursesAndLessons;

  /// No description provided for @coursesAndLessonsHint.
  ///
  /// In en, this message translates to:
  /// **'Add a lesson with “Add lesson”. “Lessons & quizzes” lets you edit or delete lessons and edit the course. “Hide” takes a course off the site without deleting it.'**
  String get coursesAndLessonsHint;

  /// No description provided for @allCoursesTitle.
  ///
  /// In en, this message translates to:
  /// **'All courses'**
  String get allCoursesTitle;

  /// No description provided for @siteVideosTitle.
  ///
  /// In en, this message translates to:
  /// **'Platform videos'**
  String get siteVideosTitle;

  /// No description provided for @introVideoLabel.
  ///
  /// In en, this message translates to:
  /// **'Welcome video (home page)'**
  String get introVideoLabel;

  /// No description provided for @freeVideoLabel.
  ///
  /// In en, this message translates to:
  /// **'Free lessons video'**
  String get freeVideoLabel;

  /// No description provided for @videoLinkHint.
  ///
  /// In en, this message translates to:
  /// **'YouTube link, direct .mp4 link, or empty to hide'**
  String get videoLinkHint;

  /// No description provided for @welcomeVideo.
  ///
  /// In en, this message translates to:
  /// **'Meet GeniusWay'**
  String get welcomeVideo;

  /// No description provided for @playVideo.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playVideo;

  /// No description provided for @pauseVideo.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseVideo;

  /// No description provided for @adminTabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminTabOverview;

  /// No description provided for @adminTabCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses & lessons'**
  String get adminTabCourses;

  /// No description provided for @adminTabUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminTabUsers;

  /// No description provided for @adminTabCertificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get adminTabCertificates;

  /// No description provided for @adminTabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get adminTabSettings;

  /// No description provided for @statCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get statCourses;

  /// No description provided for @statPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get statPublished;

  /// No description provided for @statTrainees.
  ///
  /// In en, this message translates to:
  /// **'Trainees'**
  String get statTrainees;

  /// No description provided for @statTrainers.
  ///
  /// In en, this message translates to:
  /// **'Trainers'**
  String get statTrainers;

  /// No description provided for @statAdmins.
  ///
  /// In en, this message translates to:
  /// **'Admins'**
  String get statAdmins;

  /// No description provided for @statCertificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get statCertificates;

  /// No description provided for @statPendingPayments.
  ///
  /// In en, this message translates to:
  /// **'Activation requests'**
  String get statPendingPayments;

  /// No description provided for @adminsTitle.
  ///
  /// In en, this message translates to:
  /// **'Platform admins'**
  String get adminsTitle;

  /// No description provided for @adminsHint.
  ///
  /// In en, this message translates to:
  /// **'Add an admin by the Google email they use. They must have signed in to GeniusWay once.'**
  String get adminsHint;

  /// No description provided for @addAdmin.
  ///
  /// In en, this message translates to:
  /// **'Add admin'**
  String get addAdmin;

  /// No description provided for @adminEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Google email'**
  String get adminEmailLabel;

  /// No description provided for @adminNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account uses this email yet. Ask them to sign in to GeniusWay once, then add them.'**
  String get adminNotFound;

  /// No description provided for @adminAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} is now an admin'**
  String adminAdded(String name);

  /// No description provided for @removeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Remove admin'**
  String get removeAdmin;

  /// No description provided for @confirmRemoveAdmin.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the admins? They become a learner.'**
  String confirmRemoveAdmin(String name);

  /// No description provided for @ownerBadge.
  ///
  /// In en, this message translates to:
  /// **'Site owner'**
  String get ownerBadge;

  /// No description provided for @youBadge.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get youBadge;

  /// No description provided for @usersTitle.
  ///
  /// In en, this message translates to:
  /// **'All users'**
  String get usersTitle;

  /// No description provided for @searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email'**
  String get searchUsers;

  /// No description provided for @changeRole.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get changeRole;

  /// No description provided for @roleChanged.
  ///
  /// In en, this message translates to:
  /// **'Role updated'**
  String get roleChanged;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No matching users.'**
  String get noUsersFound;

  /// No description provided for @certificatesAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Issued certificates'**
  String get certificatesAdminTitle;

  /// No description provided for @certificatesAdminEmpty.
  ///
  /// In en, this message translates to:
  /// **'No certificates yet. A trainee gets one on finishing a course.'**
  String get certificatesAdminEmpty;

  /// No description provided for @verifyCertificate.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyCertificate;

  /// No description provided for @manageLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons & quizzes'**
  String get manageLessons;

  /// No description provided for @unpublishCourse.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get unpublishCourse;

  /// No description provided for @courseHidden.
  ///
  /// In en, this message translates to:
  /// **'Course hidden from visitors'**
  String get courseHidden;

  /// No description provided for @coursePublished.
  ///
  /// In en, this message translates to:
  /// **'Course published'**
  String get coursePublished;

  /// No description provided for @demoTraineeTitle.
  ///
  /// In en, this message translates to:
  /// **'Sample trainee'**
  String get demoTraineeTitle;

  /// No description provided for @demoTraineeHint.
  ///
  /// In en, this message translates to:
  /// **'Adds a fictional trainee, marked “Sample”, who is halfway through the Civil 3D course and holds a sample certificate, so you can see how progress and certificates look. Remove it any time.'**
  String get demoTraineeHint;

  /// No description provided for @addDemoTrainee.
  ///
  /// In en, this message translates to:
  /// **'Add sample trainee'**
  String get addDemoTrainee;

  /// No description provided for @removeDemoTrainee.
  ///
  /// In en, this message translates to:
  /// **'Remove sample trainee'**
  String get removeDemoTrainee;

  /// No description provided for @demoBadge.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get demoBadge;

  /// No description provided for @demoAdded.
  ///
  /// In en, this message translates to:
  /// **'Sample trainee added'**
  String get demoAdded;

  /// No description provided for @demoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Sample trainee removed'**
  String get demoRemoved;

  /// No description provided for @traineeCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses and progress'**
  String get traineeCourses;

  /// No description provided for @traineeCertificates.
  ///
  /// In en, this message translates to:
  /// **'Certificates'**
  String get traineeCertificates;

  /// No description provided for @lessonsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons'**
  String lessonsProgress(int done, int total);

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @refreshed.
  ///
  /// In en, this message translates to:
  /// **'Everything is up to date'**
  String get refreshed;

  /// No description provided for @regFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get regFormTitle;

  /// No description provided for @regOpenForm.
  ///
  /// In en, this message translates to:
  /// **'Register for a course or lecture'**
  String get regOpenForm;

  /// No description provided for @regChoose.
  ///
  /// In en, this message translates to:
  /// **'What are you registering for?'**
  String get regChoose;

  /// No description provided for @regOtherCourse.
  ///
  /// In en, this message translates to:
  /// **'Another course / not decided yet'**
  String get regOtherCourse;

  /// No description provided for @regTrainer.
  ///
  /// In en, this message translates to:
  /// **'Trainer'**
  String get regTrainer;

  /// No description provided for @regWhen.
  ///
  /// In en, this message translates to:
  /// **'Date & time'**
  String get regWhen;

  /// No description provided for @regPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get regPlace;

  /// No description provided for @regFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get regFullName;

  /// No description provided for @regPhone.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp / phone number'**
  String get regPhone;

  /// No description provided for @regPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 0912345678 or +218 91…'**
  String get regPhoneHint;

  /// No description provided for @regEmail.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get regEmail;

  /// No description provided for @regCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get regCity;

  /// No description provided for @regSpecialty.
  ///
  /// In en, this message translates to:
  /// **'Field of study / work (optional)'**
  String get regSpecialty;

  /// No description provided for @regSpecialtyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. architect, civil engineering student'**
  String get regSpecialtyHint;

  /// No description provided for @regNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get regNotes;

  /// No description provided for @regSubmit.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get regSubmit;

  /// No description provided for @regRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get regRequired;

  /// No description provided for @regInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get regInvalidPhone;

  /// No description provided for @regInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get regInvalidEmail;

  /// No description provided for @regClosed.
  ///
  /// In en, this message translates to:
  /// **'Registration for this form is closed.'**
  String get regClosed;

  /// No description provided for @regNotFound.
  ///
  /// In en, this message translates to:
  /// **'This registration form was not found.'**
  String get regNotFound;

  /// No description provided for @regDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration received'**
  String get regDoneTitle;

  /// No description provided for @regDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Thank you {name}. Your registration is saved; please confirm it on WhatsApp so we can reach you.'**
  String regDoneBody(String name);

  /// No description provided for @regConfirmWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Confirm on WhatsApp'**
  String get regConfirmWhatsapp;

  /// No description provided for @regAnother.
  ///
  /// In en, this message translates to:
  /// **'Register another person'**
  String get regAnother;

  /// No description provided for @regMessageHeader.
  ///
  /// In en, this message translates to:
  /// **'New registration — GeniusWay'**
  String get regMessageHeader;

  /// No description provided for @regLabelForm.
  ///
  /// In en, this message translates to:
  /// **'Registering for'**
  String get regLabelForm;

  /// No description provided for @adminTabRegistrations.
  ///
  /// In en, this message translates to:
  /// **'Registrations'**
  String get adminTabRegistrations;

  /// No description provided for @regFormsTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration forms'**
  String get regFormsTitle;

  /// No description provided for @regFormsHint.
  ///
  /// In en, this message translates to:
  /// **'Share a form\'s link in posts and groups (in place of Google Forms). People register without an account.'**
  String get regFormsHint;

  /// No description provided for @regGeneralForm.
  ///
  /// In en, this message translates to:
  /// **'General form (all courses)'**
  String get regGeneralForm;

  /// No description provided for @regAddForm.
  ///
  /// In en, this message translates to:
  /// **'Add a form'**
  String get regAddForm;

  /// No description provided for @regEditForm.
  ///
  /// In en, this message translates to:
  /// **'Edit form'**
  String get regEditForm;

  /// No description provided for @regFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get regFieldTitle;

  /// No description provided for @regFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get regFieldDescription;

  /// No description provided for @regFieldWhen.
  ///
  /// In en, this message translates to:
  /// **'Date & time (as written)'**
  String get regFieldWhen;

  /// No description provided for @regFieldPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get regFieldPlace;

  /// No description provided for @regFieldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price (e.g. free, 150 LYD)'**
  String get regFieldPrice;

  /// No description provided for @regFieldImage.
  ///
  /// In en, this message translates to:
  /// **'Poster image link (optional)'**
  String get regFieldImage;

  /// No description provided for @regFormOpen.
  ///
  /// In en, this message translates to:
  /// **'Open for registration'**
  String get regFormOpen;

  /// No description provided for @regNotifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Where registrations are sent'**
  String get regNotifyTitle;

  /// No description provided for @regNotifyWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number'**
  String get regNotifyWhatsapp;

  /// No description provided for @regNotifyEmail.
  ///
  /// In en, this message translates to:
  /// **'Email (sent automatically)'**
  String get regNotifyEmail;

  /// No description provided for @regNotifyEmailHint.
  ///
  /// In en, this message translates to:
  /// **'The first registration asks you by email to confirm this address once.'**
  String get regNotifyEmailHint;

  /// No description provided for @regListTitle.
  ///
  /// In en, this message translates to:
  /// **'Registrations received'**
  String get regListTitle;

  /// No description provided for @regNone.
  ///
  /// In en, this message translates to:
  /// **'No registrations yet.'**
  String get regNone;

  /// No description provided for @regCount.
  ///
  /// In en, this message translates to:
  /// **'{count} registrations'**
  String regCount(int count);

  /// No description provided for @regCopyAll.
  ///
  /// In en, this message translates to:
  /// **'Copy as table'**
  String get regCopyAll;

  /// No description provided for @regTableCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste into Excel or Google Sheets.'**
  String get regTableCopied;

  /// No description provided for @regChat.
  ///
  /// In en, this message translates to:
  /// **'Message on WhatsApp'**
  String get regChat;

  /// No description provided for @regShareLink.
  ///
  /// In en, this message translates to:
  /// **'Share registration link'**
  String get regShareLink;

  /// No description provided for @regAllForms.
  ///
  /// In en, this message translates to:
  /// **'All forms'**
  String get regAllForms;

  /// No description provided for @regDemoNote.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: registrations here are lost on refresh. They still reach you on WhatsApp (and email, if set).'**
  String get regDemoNote;

  /// No description provided for @regSentAt.
  ///
  /// In en, this message translates to:
  /// **'Registered on'**
  String get regSentAt;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'New version available'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'A newer version of the GeniusWay app is ready. Download it and install it to get the latest changes.'**
  String get updateAvailableBody;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @downloadUpdate.
  ///
  /// In en, this message translates to:
  /// **'Download update'**
  String get downloadUpdate;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'You have the latest version'**
  String get upToDate;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
