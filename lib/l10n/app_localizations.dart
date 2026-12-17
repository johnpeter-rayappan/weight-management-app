import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ta')
  ];

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @activeMinutes.
  ///
  /// In en, this message translates to:
  /// **'Active minutes'**
  String get activeMinutes;

  /// No description provided for @activityLabel.
  ///
  /// In en, this message translates to:
  /// **'Activity (e.g. Morning walk)'**
  String get activityLabel;

  /// No description provided for @activityLevel.
  ///
  /// In en, this message translates to:
  /// **'Activity level'**
  String get activityLevel;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addActivity.
  ///
  /// In en, this message translates to:
  /// **'Add activity'**
  String get addActivity;

  /// No description provided for @addEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get addEntry;

  /// No description provided for @addGlass.
  ///
  /// In en, this message translates to:
  /// **'Add a glass'**
  String get addGlass;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get addReminder;

  /// No description provided for @aggressivePace.
  ///
  /// In en, this message translates to:
  /// **'This pace is challenging. Consider a later date.'**
  String get aggressivePace;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight Manager'**
  String get appTitle;

  /// No description provided for @athlete.
  ///
  /// In en, this message translates to:
  /// **'Athlete'**
  String get athlete;

  /// No description provided for @bmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get bmi;

  /// No description provided for @bmiHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get bmiHealthy;

  /// No description provided for @bmiObese.
  ///
  /// In en, this message translates to:
  /// **'Obese'**
  String get bmiObese;

  /// No description provided for @bmiOverweight.
  ///
  /// In en, this message translates to:
  /// **'Overweight'**
  String get bmiOverweight;

  /// No description provided for @bmiUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get bmiUnderweight;

  /// No description provided for @bmr.
  ///
  /// In en, this message translates to:
  /// **'BMR'**
  String get bmr;

  /// No description provided for @calorieTarget.
  ///
  /// In en, this message translates to:
  /// **'Calorie target for your goal pace'**
  String get calorieTarget;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @change30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get change30Days;

  /// No description provided for @change7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get change7Days;

  /// No description provided for @consistency.
  ///
  /// In en, this message translates to:
  /// **'Logging consistency (30d)'**
  String get consistency;

  /// No description provided for @currentWeight.
  ///
  /// In en, this message translates to:
  /// **'Current weight'**
  String get currentWeight;

  /// No description provided for @dataLocalNote.
  ///
  /// In en, this message translates to:
  /// **'Everything is stored only on this device. No account, no server.'**
  String get dataLocalNote;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteConfirmBody;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteConfirmTitle;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Estimates only — not medical advice. Talk to a healthcare professional for personal guidance.'**
  String get disclaimer;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get displayName;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get enableNotifications;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export data (JSON)'**
  String get exportData;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @goalAchieved.
  ///
  /// In en, this message translates to:
  /// **'Goal achieved!'**
  String get goalAchieved;

  /// No description provided for @habitGoals.
  ///
  /// In en, this message translates to:
  /// **'Habit goals'**
  String get habitGoals;

  /// No description provided for @healthyRange.
  ///
  /// In en, this message translates to:
  /// **'Healthy range for your height'**
  String get healthyRange;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get height;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @imperial.
  ///
  /// In en, this message translates to:
  /// **'Imperial (lb, ft/in)'**
  String get imperial;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import data (JSON)'**
  String get importData;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get importFailed;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data imported successfully'**
  String get importSuccess;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @invalidWeight.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid weight'**
  String get invalidWeight;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @lightlyActive.
  ///
  /// In en, this message translates to:
  /// **'Lightly active'**
  String get lightlyActive;

  /// No description provided for @logMoreForChart.
  ///
  /// In en, this message translates to:
  /// **'Log one more day to see your trend chart.'**
  String get logMoreForChart;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @maxWeight.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get maxWeight;

  /// No description provided for @metric.
  ///
  /// In en, this message translates to:
  /// **'Metric (kg, cm)'**
  String get metric;

  /// No description provided for @minWeight.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get minWeight;

  /// No description provided for @moderatelyActive.
  ///
  /// In en, this message translates to:
  /// **'Moderately active'**
  String get moderatelyActive;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navDashboard;

  /// No description provided for @navGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get navGoals;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get navInsights;

  /// No description provided for @navLog.
  ///
  /// In en, this message translates to:
  /// **'Log'**
  String get navLog;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @noDataYet.
  ///
  /// In en, this message translates to:
  /// **'No data yet — log your first weight above.'**
  String get noDataYet;

  /// No description provided for @noEntriesYet.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get noEntriesYet;

  /// No description provided for @noGoalHint.
  ///
  /// In en, this message translates to:
  /// **'Set a target weight and date, and we will track your pace.'**
  String get noGoalHint;

  /// No description provided for @noGoalYet.
  ///
  /// In en, this message translates to:
  /// **'No goal set yet'**
  String get noGoalYet;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get note;

  /// No description provided for @observedRate.
  ///
  /// In en, this message translates to:
  /// **'Current rate'**
  String get observedRate;

  /// No description provided for @ofGoal.
  ///
  /// In en, this message translates to:
  /// **'of goal'**
  String get ofGoal;

  /// No description provided for @optionalProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Optional — only used for BMI and calorie estimates. The app works fully without it.'**
  String get optionalProfileHint;

  /// No description provided for @perWeek.
  ///
  /// In en, this message translates to:
  /// **'/week'**
  String get perWeek;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile (optional)'**
  String get profile;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @projectedDate.
  ///
  /// In en, this message translates to:
  /// **'Projected finish at current pace'**
  String get projectedDate;

  /// No description provided for @quoteOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Daily motivation'**
  String get quoteOfTheDay;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Daily reminders'**
  String get reminders;

  /// No description provided for @remindersWebNote.
  ///
  /// In en, this message translates to:
  /// **'Reminders fire in the installed app. In the browser they are saved but cannot notify in the background.'**
  String get remindersWebNote;

  /// No description provided for @removeGoal.
  ///
  /// In en, this message translates to:
  /// **'Remove goal'**
  String get removeGoal;

  /// No description provided for @requiredPace.
  ///
  /// In en, this message translates to:
  /// **'Required pace'**
  String get requiredPace;

  /// No description provided for @resetConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'All weights, goals and settings on this device will be permanently deleted.'**
  String get resetConfirmBody;

  /// No description provided for @resetConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data?'**
  String get resetConfirmTitle;

  /// No description provided for @resetData.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get resetData;

  /// No description provided for @safePace.
  ///
  /// In en, this message translates to:
  /// **'This is a safe, sustainable pace.'**
  String get safePace;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get saveProfile;

  /// No description provided for @sedentary.
  ///
  /// In en, this message translates to:
  /// **'Sedentary'**
  String get sedentary;

  /// No description provided for @setGoal.
  ///
  /// In en, this message translates to:
  /// **'Set goal'**
  String get setGoal;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @sex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get sex;

  /// No description provided for @slotAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get slotAfternoon;

  /// No description provided for @slotCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get slotCustom;

  /// No description provided for @slotEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get slotEvening;

  /// No description provided for @slotMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get slotMorning;

  /// No description provided for @slotNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get slotNight;

  /// No description provided for @slowPace.
  ///
  /// In en, this message translates to:
  /// **'A gentle pace — small steps still count.'**
  String get slowPace;

  /// No description provided for @startLogging.
  ///
  /// In en, this message translates to:
  /// **'Your weigh-ins will appear here, grouped by day.'**
  String get startLogging;

  /// No description provided for @stepGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily step goal'**
  String get stepGoal;

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get steps;

  /// No description provided for @stepsToday.
  ///
  /// In en, this message translates to:
  /// **'Steps today'**
  String get stepsToday;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get streak;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @targetDate.
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get targetDate;

  /// No description provided for @targetWeight.
  ///
  /// In en, this message translates to:
  /// **'Target weight'**
  String get targetWeight;

  /// No description provided for @tdee.
  ///
  /// In en, this message translates to:
  /// **'Daily calories (TDEE)'**
  String get tdee;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get themeMode;

  /// No description provided for @themeOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get themeOcean;

  /// No description provided for @themeForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get themeForest;

  /// No description provided for @themeSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get themeSunset;

  /// No description provided for @themeMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get themeMidnight;

  /// No description provided for @themeCinema.
  ///
  /// In en, this message translates to:
  /// **'Cinema'**
  String get themeCinema;

  /// No description provided for @themeSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get themeSky;

  /// No description provided for @themeCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get themeCoral;

  /// No description provided for @themeViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get themeViolet;

  /// No description provided for @themeMono.
  ///
  /// In en, this message translates to:
  /// **'Mono'**
  String get themeMono;

  /// No description provided for @themeCitrus.
  ///
  /// In en, this message translates to:
  /// **'Citrus'**
  String get themeCitrus;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @toGo.
  ///
  /// In en, this message translates to:
  /// **'to go'**
  String get toGo;

  /// No description provided for @todaysWeight.
  ///
  /// In en, this message translates to:
  /// **'Today\'s weight'**
  String get todaysWeight;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @unsafePace.
  ///
  /// In en, this message translates to:
  /// **'This pace is faster than recommended (max 1 kg/week). Please pick a later date.'**
  String get unsafePace;

  /// No description provided for @updateGoal.
  ///
  /// In en, this message translates to:
  /// **'Update goal'**
  String get updateGoal;

  /// No description provided for @veryActive.
  ///
  /// In en, this message translates to:
  /// **'Very active'**
  String get veryActive;

  /// No description provided for @waterGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily water goal'**
  String get waterGoal;

  /// No description provided for @waterToday.
  ///
  /// In en, this message translates to:
  /// **'Water today'**
  String get waterToday;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get week;

  /// No description provided for @weeklyAverage.
  ///
  /// In en, this message translates to:
  /// **'7-day average'**
  String get weeklyAverage;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weight;

  /// No description provided for @weightSaved.
  ///
  /// In en, this message translates to:
  /// **'Weight saved. Keep it up!'**
  String get weightSaved;

  /// No description provided for @weightTrend.
  ///
  /// In en, this message translates to:
  /// **'Weight trend'**
  String get weightTrend;

  /// No description provided for @weightTrendChart.
  ///
  /// In en, this message translates to:
  /// **'Line chart of weight over time'**
  String get weightTrendChart;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best streak'**
  String get bestStreak;

  /// No description provided for @badgeLocked.
  ///
  /// In en, this message translates to:
  /// **'locked'**
  String get badgeLocked;

  /// No description provided for @animations.
  ///
  /// In en, this message translates to:
  /// **'Animations'**
  String get animations;

  /// No description provided for @animationsHint.
  ///
  /// In en, this message translates to:
  /// **'Celebrations and motion effects'**
  String get animationsHint;

  /// No description provided for @badgeUnlocked.
  ///
  /// In en, this message translates to:
  /// **'New badge unlocked'**
  String get badgeUnlocked;

  /// No description provided for @streakExtended.
  ///
  /// In en, this message translates to:
  /// **'{count}-day streak — keep it going!'**
  String streakExtended(int count);

  /// No description provided for @encourage1.
  ///
  /// In en, this message translates to:
  /// **'Great job showing up today!'**
  String get encourage1;

  /// No description provided for @encourage2.
  ///
  /// In en, this message translates to:
  /// **'Logged! Consistency is your superpower.'**
  String get encourage2;

  /// No description provided for @encourage3.
  ///
  /// In en, this message translates to:
  /// **'Another step toward your goal.'**
  String get encourage3;

  /// No description provided for @encourage4.
  ///
  /// In en, this message translates to:
  /// **'Well done — future you says thanks.'**
  String get encourage4;

  /// No description provided for @rangeWeek.
  ///
  /// In en, this message translates to:
  /// **'7d'**
  String get rangeWeek;

  /// No description provided for @rangeMonth.
  ///
  /// In en, this message translates to:
  /// **'30d'**
  String get rangeMonth;

  /// No description provided for @rangeQuarter.
  ///
  /// In en, this message translates to:
  /// **'90d'**
  String get rangeQuarter;

  /// No description provided for @rangeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get rangeAll;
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
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
