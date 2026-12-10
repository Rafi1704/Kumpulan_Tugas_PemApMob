// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Student Savings Goal';

  @override
  String get start => 'Start Saving';

  @override
  String get deposits => 'Deposits';

  @override
  String get addDeposit => 'Add Deposit';

  @override
  String get summary => 'Summary';

  @override
  String get detail => 'Deposit Details';

  @override
  String get delete => 'Delete';

  @override
  String get totalSavings => 'Total Savings';

  @override
  String get goalTitle => 'Goal Title';

  @override
  String get depositAmount => 'Deposit Amount';

  @override
  String get remainingTarget => 'Remaining Target';

  @override
  String get location => 'Location';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get enterGoalTitle => 'Enter goal title';

  @override
  String get amountError => 'Enter a whole amount greater than 0';

  @override
  String get getLocation => 'Get Location';

  @override
  String get campusLocation => 'Campus fallback location';

  @override
  String get deviceLocation => 'Device location';

  @override
  String get simulation => 'Sample data';

  @override
  String get noLocation => 'Coordinates unavailable';

  @override
  String get save => 'Save Deposit';

  @override
  String get saved => 'Deposit saved';

  @override
  String get deleted => 'Deposit deleted';

  @override
  String get loadError =>
      'Could not load deposits. Check your connection and retry.';

  @override
  String get saveError => 'Could not save the deposit. Try again.';

  @override
  String get deleteError => 'Could not delete the deposit. Try again.';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get deletePrompt => 'Delete this deposit?';

  @override
  String get empty => 'No deposits yet';

  @override
  String get target => 'Savings Target';

  @override
  String get profile => 'Student Profile';

  @override
  String get language => 'Language';

  @override
  String get progress => 'Goal Progress';

  @override
  String get settings => 'Settings';

  @override
  String get locationRequired => 'Get your location before saving';
}
