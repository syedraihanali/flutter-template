import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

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

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get leaveTitle;

  /// No description provided for @leaveText.
  ///
  /// In en, this message translates to:
  /// **'Your changes will be lost.'**
  String get leaveText;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to the start page'**
  String get goHome;

  /// No description provided for @pageNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'This page does not exist'**
  String get pageNotFoundTitle;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'Please update the app'**
  String get updateTitle;

  /// No description provided for @updateText.
  ///
  /// In en, this message translates to:
  /// **'This version is too old to work with the server. The update only takes a moment.'**
  String get updateText;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @channelGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get channelGeneral;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @agoNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get agoNow;

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String agoMinutes(int count);

  /// No description provided for @agoHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String agoHours(int count);

  /// No description provided for @agoDays.
  ///
  /// In en, this message translates to:
  /// **'{count} d'**
  String agoDays(int count);

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String hours(int count);

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutes(int count);

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Everything is saved on this device.'**
  String get offlineBanner;

  /// No description provided for @offlineBannerWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You are offline. 1 change is waiting.} other{You are offline. {count} changes are waiting.}}'**
  String offlineBannerWaiting(int count);

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get offlineTitle;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'That did not work'**
  String get errorTitle;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection.'**
  String get errorNoInternet;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server takes too long to answer. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled.'**
  String get errorCancelled;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your login has expired. Please log in again.'**
  String get errorSessionExpired;

  /// No description provided for @errorUnauthorised.
  ///
  /// In en, this message translates to:
  /// **'Please check your login details.'**
  String get errorUnauthorised;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to do this.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This was not found.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'Somebody else changed this in the meantime.'**
  String get errorConflict;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check your input.'**
  String get errorValidation;

  /// No description provided for @errorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large.'**
  String get errorTooLarge;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'That was a bit too fast. Please wait a moment.'**
  String get errorTooManyRequests;

  /// No description provided for @errorMaintenance.
  ///
  /// In en, this message translates to:
  /// **'We are doing some maintenance. Please try again soon.'**
  String get errorMaintenance;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something is wrong with our server. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorBadData.
  ///
  /// In en, this message translates to:
  /// **'We received something unexpected. Please try again.'**
  String get errorBadData;

  /// No description provided for @errorOutdatedApp.
  ///
  /// In en, this message translates to:
  /// **'Please update the app.'**
  String get errorOutdatedApp;

  /// No description provided for @errorNoServer.
  ///
  /// In en, this message translates to:
  /// **'This needs a server, but this version of the app has none.'**
  String get errorNoServer;

  /// No description provided for @errorStorage.
  ///
  /// In en, this message translates to:
  /// **'The data on this device could not be read or saved.'**
  String get errorStorage;

  /// No description provided for @errorPermission.
  ///
  /// In en, this message translates to:
  /// **'The app is not allowed to use this. You can change it in the settings of your phone.'**
  String get errorPermission;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @validateRequired.
  ///
  /// In en, this message translates to:
  /// **'Please fill this in.'**
  String get validateRequired;

  /// No description provided for @validateEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get validateEmail;

  /// No description provided for @validatePhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number.'**
  String get validatePhone;

  /// No description provided for @validatePassword.
  ///
  /// In en, this message translates to:
  /// **'Use at least {count} characters.'**
  String validatePassword(int count);

  /// No description provided for @validateSame.
  ///
  /// In en, this message translates to:
  /// **'This is not the same.'**
  String get validateSame;

  /// No description provided for @validateWebAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter a full address, such as https://example.com.'**
  String get validateWebAddress;

  /// No description provided for @validateLength.
  ///
  /// In en, this message translates to:
  /// **'Please enter at least {count} characters.'**
  String validateLength(int count);

  /// No description provided for @validateNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number.'**
  String get validateNumber;

  /// No description provided for @homeTab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTab;

  /// No description provided for @homeMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeMorning;

  /// No description provided for @homeAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeAfternoon;

  /// No description provided for @homeEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeEvening;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyText.
  ///
  /// In en, this message translates to:
  /// **'The features of the app put their cards on this page.'**
  String get homeEmptyText;

  /// No description provided for @onboardingOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Works everywhere'**
  String get onboardingOfflineTitle;

  /// No description provided for @onboardingOfflineText.
  ///
  /// In en, this message translates to:
  /// **'Everything is saved on your phone first. No internet? No problem.'**
  String get onboardingOfflineText;

  /// No description provided for @onboardingRemindTitle.
  ///
  /// In en, this message translates to:
  /// **'Never forget'**
  String get onboardingRemindTitle;

  /// No description provided for @onboardingRemindText.
  ///
  /// In en, this message translates to:
  /// **'Get a reminder at the right time, also when the app is closed.'**
  String get onboardingRemindText;

  /// No description provided for @onboardingProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'See your progress'**
  String get onboardingProgressTitle;

  /// No description provided for @onboardingProgressText.
  ///
  /// In en, this message translates to:
  /// **'Collect points, keep your streak and reach the next level.'**
  String get onboardingProgressText;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authLoginTitle;

  /// No description provided for @authLoginText.
  ///
  /// In en, this message translates to:
  /// **'Log in to see your data on every device.'**
  String get authLoginText;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLogin;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterText.
  ///
  /// In en, this message translates to:
  /// **'It only takes a moment.'**
  String get authRegisterText;

  /// No description provided for @authRegister.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authRegister;

  /// No description provided for @authName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get authName;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get authForgot;

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authForgotTitle;

  /// No description provided for @authForgotText.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we send you a link.'**
  String get authForgotText;

  /// No description provided for @authSendLink.
  ///
  /// In en, this message translates to:
  /// **'Send the link'**
  String get authSendLink;

  /// No description provided for @authLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If there is an account for {email}, a link is on its way.'**
  String authLinkSent(String email);

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account yet?'**
  String get authNoAccount;

  /// No description provided for @authHasAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHasAccount;

  /// No description provided for @authExpired.
  ///
  /// In en, this message translates to:
  /// **'Your login has expired. Everything is still on this device. Log in again to continue.'**
  String get authExpired;

  /// No description provided for @authAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get authAccount;

  /// No description provided for @authLoginRow.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLoginRow;

  /// No description provided for @authLoginRowText.
  ///
  /// In en, this message translates to:
  /// **'Keep your data safe and use it on other devices.'**
  String get authLoginRowText;

  /// No description provided for @authLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get authLogout;

  /// No description provided for @authLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get authLogoutTitle;

  /// No description provided for @authLogoutText.
  ///
  /// In en, this message translates to:
  /// **'Your data is removed from this device. It stays on the server.'**
  String get authLogoutText;

  /// No description provided for @authLogoutUnsent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change is not on the server yet and will be lost.} other{{count} changes are not on the server yet and will be lost.}}'**
  String authLogoutUnsent(int count);

  /// No description provided for @authDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get authDelete;

  /// No description provided for @authDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get authDeleteTitle;

  /// No description provided for @authDeleteText.
  ///
  /// In en, this message translates to:
  /// **'Your account and all your data are deleted for good, here and on the server.'**
  String get authDeleteText;

  /// No description provided for @tasksTab.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksTab;

  /// No description provided for @tasksToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get tasksToday;

  /// No description provided for @tasksTodayDone.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due today.'**
  String get tasksTodayDone;

  /// No description provided for @tasksOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get tasksOverdue;

  /// No description provided for @tasksUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tasksUpcoming;

  /// No description provided for @tasksSomeday.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get tasksSomeday;

  /// No description provided for @tasksOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tasksOpen;

  /// No description provided for @tasksDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tasksDone;

  /// No description provided for @tasksEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get tasksEmptyTitle;

  /// No description provided for @tasksEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Write down the first thing you want to get done.'**
  String get tasksEmptyText;

  /// No description provided for @tasksEmptyDone.
  ///
  /// In en, this message translates to:
  /// **'Finished tasks appear here.'**
  String get tasksEmptyDone;

  /// No description provided for @tasksNotFound.
  ///
  /// In en, this message translates to:
  /// **'No task contains this text.'**
  String get tasksNotFound;

  /// No description provided for @tasksGone.
  ///
  /// In en, this message translates to:
  /// **'This task was deleted.'**
  String get tasksGone;

  /// No description provided for @tasksNew.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get tasksNew;

  /// No description provided for @tasksEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get tasksEdit;

  /// No description provided for @tasksTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want to do?'**
  String get tasksTitle;

  /// No description provided for @tasksNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get tasksNote;

  /// No description provided for @tasksDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get tasksDue;

  /// No description provided for @tasksNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get tasksNoDate;

  /// No description provided for @tasksRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get tasksRemind;

  /// No description provided for @tasksRemindOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are switched off for this app.'**
  String get tasksRemindOff;

  /// No description provided for @tasksOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tasksOpenSettings;

  /// No description provided for @tasksRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get tasksRepeat;

  /// No description provided for @tasksRepeatNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get tasksRepeatNever;

  /// No description provided for @tasksRepeatDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get tasksRepeatDaily;

  /// No description provided for @tasksRepeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get tasksRepeatWeekly;

  /// No description provided for @tasksRepeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get tasksRepeatMonthly;

  /// No description provided for @tasksRepeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get tasksRepeatYearly;

  /// No description provided for @tasksPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get tasksPriority;

  /// No description provided for @tasksPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get tasksPriorityLow;

  /// No description provided for @tasksPriorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get tasksPriorityNormal;

  /// No description provided for @tasksPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get tasksPriorityHigh;

  /// No description provided for @tasksDeleted.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get tasksDeleted;

  /// No description provided for @tasksNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not on the server yet'**
  String get tasksNotSent;

  /// No description provided for @tasksChannel.
  ///
  /// In en, this message translates to:
  /// **'Task reminders'**
  String get tasksChannel;

  /// No description provided for @gamificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get gamificationTitle;

  /// No description provided for @gamificationLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String gamificationLevel(int level);

  /// No description provided for @gamificationPoints.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 point} other{{points} points}}'**
  String gamificationPoints(int points);

  /// No description provided for @gamificationToNext.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 point to the next level} other{{points} points to the next level}}'**
  String gamificationToNext(int points);

  /// No description provided for @gamificationStreak.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{No streak yet} =1{1 day in a row} other{{days} days in a row}}'**
  String gamificationStreak(int days);

  /// No description provided for @gamificationBest.
  ///
  /// In en, this message translates to:
  /// **'Best: {days}'**
  String gamificationBest(int days);

  /// No description provided for @gamificationWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get gamificationWeek;

  /// No description provided for @gamificationGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get gamificationGoal;

  /// No description provided for @gamificationGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'{points} of {goal} points today'**
  String gamificationGoalProgress(int points, int goal);

  /// No description provided for @gamificationAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get gamificationAchievements;

  /// No description provided for @gamificationLevelUp.
  ///
  /// In en, this message translates to:
  /// **'You reached a new level!'**
  String get gamificationLevelUp;

  /// No description provided for @gamificationGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached!'**
  String get gamificationGoalReached;

  /// No description provided for @gamificationGoalReachedText.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow to keep your streak.'**
  String get gamificationGoalReachedText;

  /// No description provided for @gamificationNewAchievement.
  ///
  /// In en, this message translates to:
  /// **'New achievement'**
  String get gamificationNewAchievement;

  /// No description provided for @gamificationFirstTask.
  ///
  /// In en, this message translates to:
  /// **'First step'**
  String get gamificationFirstTask;

  /// No description provided for @gamificationFirstTaskText.
  ///
  /// In en, this message translates to:
  /// **'Finish your first task.'**
  String get gamificationFirstTaskText;

  /// No description provided for @gamificationTenTasks.
  ///
  /// In en, this message translates to:
  /// **'Getting things done'**
  String get gamificationTenTasks;

  /// No description provided for @gamificationTenTasksText.
  ///
  /// In en, this message translates to:
  /// **'Finish 10 tasks.'**
  String get gamificationTenTasksText;

  /// No description provided for @gamificationHundredTasks.
  ///
  /// In en, this message translates to:
  /// **'Unstoppable'**
  String get gamificationHundredTasks;

  /// No description provided for @gamificationHundredTasksText.
  ///
  /// In en, this message translates to:
  /// **'Finish 100 tasks.'**
  String get gamificationHundredTasksText;

  /// No description provided for @gamificationStreakThree.
  ///
  /// In en, this message translates to:
  /// **'Warmed up'**
  String get gamificationStreakThree;

  /// No description provided for @gamificationStreakThreeText.
  ///
  /// In en, this message translates to:
  /// **'Be active 3 days in a row.'**
  String get gamificationStreakThreeText;

  /// No description provided for @gamificationStreakWeek.
  ///
  /// In en, this message translates to:
  /// **'On fire'**
  String get gamificationStreakWeek;

  /// No description provided for @gamificationStreakWeekText.
  ///
  /// In en, this message translates to:
  /// **'Be active 7 days in a row.'**
  String get gamificationStreakWeekText;

  /// No description provided for @gamificationLevelFive.
  ///
  /// In en, this message translates to:
  /// **'High five'**
  String get gamificationLevelFive;

  /// No description provided for @gamificationLevelFiveText.
  ///
  /// In en, this message translates to:
  /// **'Reach level 5.'**
  String get gamificationLevelFiveText;

  /// No description provided for @settingsTab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTab;

  /// No description provided for @settingsLook.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get settingsLook;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get settingsColor;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsOn;

  /// No description provided for @settingsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsOff;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsSync.
  ///
  /// In en, this message translates to:
  /// **'Synchronisation'**
  String get settingsSync;

  /// No description provided for @settingsSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get settingsSyncing;

  /// No description provided for @settingsSyncDone.
  ///
  /// In en, this message translates to:
  /// **'Everything is up to date.'**
  String get settingsSyncDone;

  /// No description provided for @settingsSyncLast.
  ///
  /// In en, this message translates to:
  /// **'Last synced: {time}'**
  String settingsSyncLast(String time);

  /// No description provided for @settingsSyncWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change is waiting.} other{{count} changes are waiting.}}'**
  String settingsSyncWaiting(int count);

  /// No description provided for @settingsSyncNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet.'**
  String get settingsSyncNever;

  /// No description provided for @settingsRefused.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change was not accepted} other{{count} changes were not accepted}}'**
  String settingsRefused(int count);

  /// No description provided for @settingsRefusedText.
  ///
  /// In en, this message translates to:
  /// **'Tap to see why.'**
  String get settingsRefusedText;

  /// No description provided for @settingsRefusedDrop.
  ///
  /// In en, this message translates to:
  /// **'Give up'**
  String get settingsRefusedDrop;

  /// No description provided for @settingsDeleteData.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get settingsDeleteData;

  /// No description provided for @settingsDeleteDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data?'**
  String get settingsDeleteDataTitle;

  /// No description provided for @settingsDeleteDataText.
  ///
  /// In en, this message translates to:
  /// **'Everything you saved in this app is deleted from this device for good.'**
  String get settingsDeleteDataText;

  /// No description provided for @settingsDeleteDataDone.
  ///
  /// In en, this message translates to:
  /// **'All data was deleted.'**
  String get settingsDeleteDataDone;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get settingsHelp;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get settingsTerms;

  /// No description provided for @settingsLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get settingsLicenses;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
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
