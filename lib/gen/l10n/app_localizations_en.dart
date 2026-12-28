// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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
  String get done => 'Done';

  @override
  String get add => 'Add';

  @override
  String get clear => 'Clear';

  @override
  String get share => 'Share';

  @override
  String get undo => 'Undo';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get search => 'Search';

  @override
  String get seeAll => 'See all';

  @override
  String get tryAgain => 'Try again';

  @override
  String get more => 'More';

  @override
  String get less => 'Less';

  @override
  String get stay => 'Stay';

  @override
  String get leave => 'Leave';

  @override
  String get leaveTitle => 'Leave without saving?';

  @override
  String get leaveText => 'Your changes will be lost.';

  @override
  String get goHome => 'Go to the start page';

  @override
  String get pageNotFoundTitle => 'This page does not exist';

  @override
  String get update => 'Update';

  @override
  String get updateTitle => 'Please update the app';

  @override
  String get updateText =>
      'This version is too old to work with the server. The update only takes a moment.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get code => 'Code';

  @override
  String get channelGeneral => 'General';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get agoNow => 'now';

  @override
  String agoMinutes(int count) {
    return '$count min';
  }

  @override
  String agoHours(int count) {
    return '$count h';
  }

  @override
  String agoDays(int count) {
    return '$count d';
  }

  @override
  String hours(int count) {
    return '$count h';
  }

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String get offlineBanner =>
      'You are offline. Everything is saved on this device.';

  @override
  String offlineBannerWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You are offline. $count changes are waiting.',
      one: 'You are offline. 1 change is waiting.',
    );
    return '$_temp0';
  }

  @override
  String get offlineTitle => 'No connection';

  @override
  String get errorTitle => 'That did not work';

  @override
  String get errorNoInternet => 'Please check your internet connection.';

  @override
  String get errorTimeout =>
      'The server takes too long to answer. Please try again.';

  @override
  String get errorCancelled => 'Cancelled.';

  @override
  String get errorSessionExpired =>
      'Your login has expired. Please log in again.';

  @override
  String get errorUnauthorised => 'Please check your login details.';

  @override
  String get errorForbidden => 'You are not allowed to do this.';

  @override
  String get errorNotFound => 'This was not found.';

  @override
  String get errorConflict => 'Somebody else changed this in the meantime.';

  @override
  String get errorValidation => 'Please check your input.';

  @override
  String get errorTooLarge => 'This file is too large.';

  @override
  String get errorTooManyRequests =>
      'That was a bit too fast. Please wait a moment.';

  @override
  String get errorMaintenance =>
      'We are doing some maintenance. Please try again soon.';

  @override
  String get errorServer =>
      'Something is wrong with our server. Please try again later.';

  @override
  String get errorBadData =>
      'We received something unexpected. Please try again.';

  @override
  String get errorOutdatedApp => 'Please update the app.';

  @override
  String get errorNoServer =>
      'This needs a server, but this version of the app has none.';

  @override
  String get errorStorage =>
      'The data on this device could not be read or saved.';

  @override
  String get errorPermission =>
      'The app is not allowed to use this. You can change it in the settings of your phone.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get validateRequired => 'Please fill this in.';

  @override
  String get validateEmail => 'Please enter a valid email address.';

  @override
  String get validatePhone => 'Please enter a valid phone number.';

  @override
  String validatePassword(int count) {
    return 'Use at least $count characters.';
  }

  @override
  String get validateSame => 'This is not the same.';

  @override
  String get validateWebAddress =>
      'Please enter a full address, such as https://example.com.';

  @override
  String validateLength(int count) {
    return 'Please enter at least $count characters.';
  }

  @override
  String get validateNumber => 'Please enter a valid number.';

  @override
  String get homeTab => 'Home';

  @override
  String get homeMorning => 'Good morning';

  @override
  String get homeAfternoon => 'Good afternoon';

  @override
  String get homeEvening => 'Good evening';

  @override
  String get homeEmptyTitle => 'Nothing here yet';

  @override
  String get homeEmptyText =>
      'The features of the app put their cards on this page.';

  @override
  String get onboardingOfflineTitle => 'Works everywhere';

  @override
  String get onboardingOfflineText =>
      'Everything is saved on your phone first. No internet? No problem.';

  @override
  String get onboardingRemindTitle => 'Never forget';

  @override
  String get onboardingRemindText =>
      'Get a reminder at the right time, also when the app is closed.';

  @override
  String get onboardingProgressTitle => 'See your progress';

  @override
  String get onboardingProgressText =>
      'Collect points, keep your streak and reach the next level.';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get authLoginTitle => 'Welcome back';

  @override
  String get authLoginText => 'Log in to see your data on every device.';

  @override
  String get authLogin => 'Log in';

  @override
  String get authRegisterTitle => 'Create your account';

  @override
  String get authRegisterText => 'It only takes a moment.';

  @override
  String get authRegister => 'Sign up';

  @override
  String get authName => 'Name';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authForgot => 'Forgot your password?';

  @override
  String get authForgotTitle => 'New password';

  @override
  String get authForgotText =>
      'Enter your email address and we send you a link.';

  @override
  String get authSendLink => 'Send the link';

  @override
  String authLinkSent(String email) {
    return 'If there is an account for $email, a link is on its way.';
  }

  @override
  String get authNoAccount => 'No account yet?';

  @override
  String get authHasAccount => 'Already have an account?';

  @override
  String get authExpired =>
      'Your login has expired. Everything is still on this device. Log in again to continue.';

  @override
  String get authAccount => 'Account';

  @override
  String get authLoginRow => 'Log in';

  @override
  String get authLoginRowText =>
      'Keep your data safe and use it on other devices.';

  @override
  String get authLogout => 'Log out';

  @override
  String get authLogoutTitle => 'Log out?';

  @override
  String get authLogoutText =>
      'Your data is removed from this device. It stays on the server.';

  @override
  String authLogoutUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes are not on the server yet and will be lost.',
      one: '1 change is not on the server yet and will be lost.',
    );
    return '$_temp0';
  }

  @override
  String get authDelete => 'Delete account';

  @override
  String get authDeleteTitle => 'Delete your account?';

  @override
  String get authDeleteText =>
      'Your account and all your data are deleted for good, here and on the server.';

  @override
  String get tasksTab => 'Tasks';

  @override
  String get tasksToday => 'Due today';

  @override
  String get tasksTodayDone => 'Nothing is due today.';

  @override
  String get tasksOverdue => 'Overdue';

  @override
  String get tasksUpcoming => 'Upcoming';

  @override
  String get tasksSomeday => 'No date';

  @override
  String get tasksOpen => 'Open';

  @override
  String get tasksDone => 'Done';

  @override
  String get tasksEmptyTitle => 'No tasks yet';

  @override
  String get tasksEmptyText =>
      'Write down the first thing you want to get done.';

  @override
  String get tasksEmptyDone => 'Finished tasks appear here.';

  @override
  String get tasksNotFound => 'No task contains this text.';

  @override
  String get tasksGone => 'This task was deleted.';

  @override
  String get tasksNew => 'New task';

  @override
  String get tasksEdit => 'Edit task';

  @override
  String get tasksTitle => 'What do you want to do?';

  @override
  String get tasksNote => 'Note';

  @override
  String get tasksDue => 'Due';

  @override
  String get tasksNoDate => 'No date';

  @override
  String get tasksRemind => 'Remind me';

  @override
  String get tasksRemindOff => 'Notifications are switched off for this app.';

  @override
  String get tasksOpenSettings => 'Settings';

  @override
  String get tasksRepeat => 'Repeat';

  @override
  String get tasksRepeatNever => 'Never';

  @override
  String get tasksRepeatDaily => 'Every day';

  @override
  String get tasksRepeatWeekly => 'Every week';

  @override
  String get tasksRepeatMonthly => 'Every month';

  @override
  String get tasksRepeatYearly => 'Every year';

  @override
  String get tasksPriority => 'Priority';

  @override
  String get tasksPriorityLow => 'Low';

  @override
  String get tasksPriorityNormal => 'Normal';

  @override
  String get tasksPriorityHigh => 'High';

  @override
  String get tasksDeleted => 'Task deleted';

  @override
  String get tasksNotSent => 'Not on the server yet';

  @override
  String get tasksChannel => 'Task reminders';

  @override
  String get gamificationTitle => 'Your progress';

  @override
  String gamificationLevel(int level) {
    return 'Level $level';
  }

  @override
  String gamificationPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String gamificationToNext(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points to the next level',
      one: '1 point to the next level',
    );
    return '$_temp0';
  }

  @override
  String gamificationStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days in a row',
      one: '1 day in a row',
      zero: 'No streak yet',
    );
    return '$_temp0';
  }

  @override
  String gamificationBest(int days) {
    return 'Best: $days';
  }

  @override
  String get gamificationWeek => 'This week';

  @override
  String get gamificationGoal => 'Daily goal';

  @override
  String gamificationGoalProgress(int points, int goal) {
    return '$points of $goal points today';
  }

  @override
  String get gamificationAchievements => 'Achievements';

  @override
  String get gamificationLevelUp => 'You reached a new level!';

  @override
  String get gamificationGoalReached => 'Daily goal reached!';

  @override
  String get gamificationGoalReachedText =>
      'Come back tomorrow to keep your streak.';

  @override
  String get gamificationNewAchievement => 'New achievement';

  @override
  String get gamificationFirstTask => 'First step';

  @override
  String get gamificationFirstTaskText => 'Finish your first task.';

  @override
  String get gamificationTenTasks => 'Getting things done';

  @override
  String get gamificationTenTasksText => 'Finish 10 tasks.';

  @override
  String get gamificationHundredTasks => 'Unstoppable';

  @override
  String get gamificationHundredTasksText => 'Finish 100 tasks.';

  @override
  String get gamificationStreakThree => 'Warmed up';

  @override
  String get gamificationStreakThreeText => 'Be active 3 days in a row.';

  @override
  String get gamificationStreakWeek => 'On fire';

  @override
  String get gamificationStreakWeekText => 'Be active 7 days in a row.';

  @override
  String get gamificationLevelFive => 'High five';

  @override
  String get gamificationLevelFiveText => 'Reach level 5.';

  @override
  String get settingsTab => 'Settings';

  @override
  String get settingsLook => 'Look';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get settingsThemeSystem => 'Same as the phone';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsColor => 'Color';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Same as the phone';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsOn => 'On';

  @override
  String get settingsOff => 'Off';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsSync => 'Synchronisation';

  @override
  String get settingsSyncing => 'Syncing…';

  @override
  String get settingsSyncDone => 'Everything is up to date.';

  @override
  String settingsSyncLast(String time) {
    return 'Last synced: $time';
  }

  @override
  String settingsSyncWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes are waiting.',
      one: '1 change is waiting.',
    );
    return '$_temp0';
  }

  @override
  String get settingsSyncNever => 'Not synced yet.';

  @override
  String settingsRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes were not accepted',
      one: '1 change was not accepted',
    );
    return '$_temp0';
  }

  @override
  String get settingsRefusedText => 'Tap to see why.';

  @override
  String get settingsRefusedDrop => 'Give up';

  @override
  String get settingsDeleteData => 'Delete all data';

  @override
  String get settingsDeleteDataTitle => 'Delete all data?';

  @override
  String get settingsDeleteDataText =>
      'Everything you saved in this app is deleted from this device for good.';

  @override
  String get settingsDeleteDataDone => 'All data was deleted.';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsHelp => 'Get help';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get settingsTerms => 'Terms of use';

  @override
  String get settingsLicenses => 'Open-source licenses';

  @override
  String get settingsVersion => 'Version';
}
