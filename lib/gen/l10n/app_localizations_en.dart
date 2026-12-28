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
}
