import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ar'),
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @app_name.
  ///
  /// In en, this message translates to:
  /// **'Noor Al-Bayan'**
  String get app_name;

  /// No description provided for @pray_times.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get pray_times;

  /// No description provided for @fajer.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajer;

  /// No description provided for @duhur.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get duhur;

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @magrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get magrib;

  /// No description provided for @esha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get esha;

  /// No description provided for @main_categories.
  ///
  /// In en, this message translates to:
  /// **'Main Sections'**
  String get main_categories;

  /// No description provided for @quran_kareem.
  ///
  /// In en, this message translates to:
  /// **'Holy Quran'**
  String get quran_kareem;

  /// No description provided for @tafseer.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get tafseer;

  /// No description provided for @sunah.
  ///
  /// In en, this message translates to:
  /// **'Sunnah'**
  String get sunah;

  /// No description provided for @qebla_direction.
  ///
  /// In en, this message translates to:
  /// **'Qibla Direction'**
  String get qebla_direction;

  /// No description provided for @adkar_adia.
  ///
  /// In en, this message translates to:
  /// **'Adhkar & Supplications'**
  String get adkar_adia;

  /// No description provided for @quran_reciters.
  ///
  /// In en, this message translates to:
  /// **'Reciters'**
  String get quran_reciters;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @updates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updates;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @reader_mishary_alafasy.
  ///
  /// In en, this message translates to:
  /// **'Mishary Alafasy'**
  String get reader_mishary_alafasy;

  /// No description provided for @reader_abdul_basit.
  ///
  /// In en, this message translates to:
  /// **'Abdul Basit Abdul Samad'**
  String get reader_abdul_basit;

  /// No description provided for @reader_mahmoud_alhusary.
  ///
  /// In en, this message translates to:
  /// **'Mahmoud Al-Husary'**
  String get reader_mahmoud_alhusary;

  /// No description provided for @reader_mustafa_ismail.
  ///
  /// In en, this message translates to:
  /// **'Mustafa Ismail'**
  String get reader_mustafa_ismail;

  /// No description provided for @reader_yasser_aldosari.
  ///
  /// In en, this message translates to:
  /// **'Yasser Al-Dosari'**
  String get reader_yasser_aldosari;

  /// No description provided for @reader_alsudais.
  ///
  /// In en, this message translates to:
  /// **'Abdul Rahman Al-Sudais'**
  String get reader_alsudais;

  /// No description provided for @reader_minshawi.
  ///
  /// In en, this message translates to:
  /// **'Mohamed Siddiq Al-Minshawi'**
  String get reader_minshawi;

  /// No description provided for @accoutn_settings.
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get accoutn_settings;

  /// No description provided for @app_settings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get app_settings;

  /// No description provided for @personal_information.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personal_information;

  /// No description provided for @payment_information.
  ///
  /// In en, this message translates to:
  /// **'Payment Information'**
  String get payment_information;

  /// No description provided for @faviort.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get faviort;

  /// No description provided for @notifcations.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifcations;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @dark_mode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get dark_mode;

  /// No description provided for @font_size.
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get font_size;

  /// No description provided for @app_language.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get app_language;

  /// No description provided for @brandBlue.
  ///
  /// In en, this message translates to:
  /// **'Elegant'**
  String get brandBlue;

  /// No description provided for @blueWhale.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get blueWhale;

  /// No description provided for @sakura.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get sakura;

  /// No description provided for @money.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get money;

  /// No description provided for @gold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get gold;

  /// No description provided for @vesuviusBurn.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get vesuviusBurn;

  /// No description provided for @barossa.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get barossa;

  /// No description provided for @shark.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get shark;

  /// No description provided for @controll_panel.
  ///
  /// In en, this message translates to:
  /// **'Control Panel'**
  String get controll_panel;

  /// No description provided for @last_reading.
  ///
  /// In en, this message translates to:
  /// **'Last Reading Position'**
  String get last_reading;

  /// No description provided for @search_in_quran.
  ///
  /// In en, this message translates to:
  /// **'Search in Quran'**
  String get search_in_quran;

  /// No description provided for @share_app.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get share_app;

  /// No description provided for @current_surah.
  ///
  /// In en, this message translates to:
  /// **'Current Surah'**
  String get current_surah;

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

  /// No description provided for @page_number.
  ///
  /// In en, this message translates to:
  /// **'Page Number'**
  String get page_number;

  /// No description provided for @select_surah.
  ///
  /// In en, this message translates to:
  /// **'Select Surah'**
  String get select_surah;

  /// No description provided for @search_placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search in the Holy Quran verses...'**
  String get search_placeholder;

  /// No description provided for @start_searching.
  ///
  /// In en, this message translates to:
  /// **'Start typing to search for verses'**
  String get start_searching;

  /// No description provided for @story.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get story;

  /// No description provided for @faviorte.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get faviorte;

  /// No description provided for @books.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get books;

  /// No description provided for @saved_bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Saved Bookmarks'**
  String get saved_bookmarks;

  /// No description provided for @save_reading_place.
  ///
  /// In en, this message translates to:
  /// **'Save reading position'**
  String get save_reading_place;

  /// No description provided for @mark_removed.
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get mark_removed;

  /// No description provided for @mark_added.
  ///
  /// In en, this message translates to:
  /// **'Bookmark added'**
  String get mark_added;

  /// No description provided for @more_options.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get more_options;

  /// No description provided for @go_back.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get go_back;

  /// No description provided for @app_information.
  ///
  /// In en, this message translates to:
  /// **'App Information'**
  String get app_information;

  /// No description provided for @privacy_policy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacy_policy;

  /// No description provided for @terms_of_use.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get terms_of_use;

  /// No description provided for @app_certificates.
  ///
  /// In en, this message translates to:
  /// **'App Certificates'**
  String get app_certificates;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @last_reading_surah.
  ///
  /// In en, this message translates to:
  /// **'Last Reading'**
  String get last_reading_surah;

  /// No description provided for @today_duaa.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Supplication'**
  String get today_duaa;

  /// No description provided for @show_all.
  ///
  /// In en, this message translates to:
  /// **'Show All'**
  String get show_all;

  /// No description provided for @sunah_hadeth.
  ///
  /// In en, this message translates to:
  /// **'Hadith and Sunnah'**
  String get sunah_hadeth;

  /// No description provided for @sahih_bukhari.
  ///
  /// In en, this message translates to:
  /// **'Sahih al-Bukhari'**
  String get sahih_bukhari;

  /// No description provided for @sahih_muslim.
  ///
  /// In en, this message translates to:
  /// **'Sahih Muslim'**
  String get sahih_muslim;

  /// No description provided for @sunan_abi_dawud.
  ///
  /// In en, this message translates to:
  /// **'Sunan Abi Dawud'**
  String get sunan_abi_dawud;

  /// No description provided for @sunan_at_tirmidhi.
  ///
  /// In en, this message translates to:
  /// **'Sunan at-Tirmidhi'**
  String get sunan_at_tirmidhi;

  /// No description provided for @sunan_an_nasai.
  ///
  /// In en, this message translates to:
  /// **'Sunan an-Nasa\'i'**
  String get sunan_an_nasai;

  /// No description provided for @sunan_ibn_majah.
  ///
  /// In en, this message translates to:
  /// **'Sunan Ibn Majah'**
  String get sunan_ibn_majah;

  /// No description provided for @time_format.
  ///
  /// In en, this message translates to:
  /// **'Time Format'**
  String get time_format;

  /// No description provided for @active_24_format.
  ///
  /// In en, this message translates to:
  /// **'24-hour format'**
  String get active_24_format;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @updateApp.
  ///
  /// In en, this message translates to:
  /// **'Update app'**
  String get updateApp;

  /// No description provided for @openGooglePlay.
  ///
  /// In en, this message translates to:
  /// **'Open Google Play'**
  String get openGooglePlay;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'The in-app update could not be started. Try again or open the store.'**
  String get updateFailed;

  /// No description provided for @storeOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The app page could not be opened in Google Play.'**
  String get storeOpenFailed;

  /// No description provided for @ramadanToday.
  ///
  /// In en, this message translates to:
  /// **'Ramadan today'**
  String get ramadanToday;

  /// No description provided for @ramadanPlan.
  ///
  /// In en, this message translates to:
  /// **'Quran reading plan'**
  String get ramadanPlan;

  /// No description provided for @ramadanContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get ramadanContinue;

  /// No description provided for @ramadanEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening remembrance'**
  String get ramadanEvening;

  /// No description provided for @ramadanMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib • Iftar'**
  String get ramadanMaghrib;

  /// No description provided for @ramadanFajr.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow’s Fajr'**
  String get ramadanFajr;

  /// No description provided for @ramadanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Times unavailable. Check your city and prayer settings.'**
  String get ramadanUnavailable;

  /// No description provided for @ramadanDisabled.
  ///
  /// In en, this message translates to:
  /// **'Seasonal features are disabled'**
  String get ramadanDisabled;

  /// No description provided for @ramadanStart.
  ///
  /// In en, this message translates to:
  /// **'Starting page (1–604)'**
  String get ramadanStart;

  /// No description provided for @ramadanDuration.
  ///
  /// In en, this message translates to:
  /// **'Days (1–366)'**
  String get ramadanDuration;

  /// No description provided for @ramadanSave.
  ///
  /// In en, this message translates to:
  /// **'Save plan'**
  String get ramadanSave;

  /// No description provided for @ramadanRecord.
  ///
  /// In en, this message translates to:
  /// **'Record reading through page'**
  String get ramadanRecord;

  /// No description provided for @ramadanRebalance.
  ///
  /// In en, this message translates to:
  /// **'Redistribute remaining pages from today'**
  String get ramadanRebalance;

  /// No description provided for @ramadanDone.
  ///
  /// In en, this message translates to:
  /// **'Reading complete'**
  String get ramadanDone;

  /// No description provided for @ramadanInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check values and try again'**
  String get ramadanInvalid;

  /// No description provided for @ramadanReminders.
  ///
  /// In en, this message translates to:
  /// **'Ramadan reminders'**
  String get ramadanReminders;

  /// No description provided for @ramadanSuhoor.
  ///
  /// In en, this message translates to:
  /// **'Suhoor reminder'**
  String get ramadanSuhoor;

  /// No description provided for @ramadanLead.
  ///
  /// In en, this message translates to:
  /// **'Minutes before Fajr'**
  String get ramadanLead;

  /// No description provided for @ramadanReadingReminder.
  ///
  /// In en, this message translates to:
  /// **'Quran reading reminder'**
  String get ramadanReadingReminder;

  /// No description provided for @ramadanLastTen.
  ///
  /// In en, this message translates to:
  /// **'The last ten nights'**
  String get ramadanLastTen;

  /// No description provided for @ramadanTimetable.
  ///
  /// In en, this message translates to:
  /// **'Ramadan timetable'**
  String get ramadanTimetable;

  /// No description provided for @ramadanDates.
  ///
  /// In en, this message translates to:
  /// **'Local dates; Ramadan’s start varies by country and is not confirmed by the app.'**
  String get ramadanDates;

  /// No description provided for @ramadanFajrLabel.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get ramadanFajrLabel;

  /// No description provided for @ramadanMaghribLabel.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get ramadanMaghribLabel;

  /// No description provided for @ramadanSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get ramadanSource;

  /// No description provided for @ramadanContentNote.
  ///
  /// In en, this message translates to:
  /// **'Arabic texts from the app’s sources; verified translations are unavailable.'**
  String get ramadanContentNote;

  /// No description provided for @ramadanPortion.
  ///
  /// In en, this message translates to:
  /// **'Today: pages {start}–{end}'**
  String ramadanPortion(int start, int end);

  /// No description provided for @ramadanDayDone.
  ///
  /// In en, this message translates to:
  /// **'Today’s reading completed'**
  String get ramadanDayDone;

  /// No description provided for @ramadanPages.
  ///
  /// In en, this message translates to:
  /// **'Pages {start}–{end}'**
  String ramadanPages(int start, int end);

  /// No description provided for @ramadanExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore Ramadan'**
  String get ramadanExplore;

  /// No description provided for @ramadanHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get ramadanHours;

  /// No description provided for @ramadanMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get ramadanMinutes;

  /// No description provided for @ramadanSeconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get ramadanSeconds;

  /// No description provided for @ramadanPlanHint.
  ///
  /// In en, this message translates to:
  /// **'A little reading, every day'**
  String get ramadanPlanHint;

  /// No description provided for @ramadanRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'Suhoor and Quran, at your own time'**
  String get ramadanRemindersHint;

  /// No description provided for @ramadanTimetableHint.
  ///
  /// In en, this message translates to:
  /// **'Fajr and Maghrib in your city'**
  String get ramadanTimetableHint;

  /// No description provided for @ramadanLastTenHint.
  ///
  /// In en, this message translates to:
  /// **'Prayer, remembrance and Laylat al-Qadr'**
  String get ramadanLastTenHint;

  /// No description provided for @ramadanPlanIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a starting page and duration. We’ll divide the remaining pages for you.'**
  String get ramadanPlanIntro;

  /// No description provided for @ramadanNewPlan.
  ///
  /// In en, this message translates to:
  /// **'Start your plan'**
  String get ramadanNewPlan;

  /// No description provided for @ramadanPlanSettings.
  ///
  /// In en, this message translates to:
  /// **'Adjust plan'**
  String get ramadanPlanSettings;

  /// No description provided for @ramadanSchedule.
  ///
  /// In en, this message translates to:
  /// **'Reading schedule'**
  String get ramadanSchedule;

  /// No description provided for @ramadanScheduleHint.
  ///
  /// In en, this message translates to:
  /// **'See your upcoming reading'**
  String get ramadanScheduleHint;

  /// No description provided for @ramadanMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark today as read'**
  String get ramadanMarkDone;

  /// No description provided for @ramadanOtherPages.
  ///
  /// In en, this message translates to:
  /// **'Record other pages'**
  String get ramadanOtherPages;

  /// No description provided for @ramadanProgressSaved.
  ///
  /// In en, this message translates to:
  /// **'Progress saved'**
  String get ramadanProgressSaved;

  /// No description provided for @ramadanTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get ramadanTodayLabel;

  /// No description provided for @ramadanReadingPosition.
  ///
  /// In en, this message translates to:
  /// **'Reading position'**
  String get ramadanReadingPosition;

  /// No description provided for @ramadanSaveProgress.
  ///
  /// In en, this message translates to:
  /// **'Save progress'**
  String get ramadanSaveProgress;

  /// No description provided for @ramadanReminderHint.
  ///
  /// In en, this message translates to:
  /// **'Each reminder is independent of your prayer notifications.'**
  String get ramadanReminderHint;

  /// No description provided for @ramadanPickTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get ramadanPickTime;

  /// No description provided for @ramadanUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get ramadanUndo;

  /// No description provided for @homeBrand.
  ///
  /// In en, this message translates to:
  /// **'Zad Al-Muslim'**
  String get homeBrand;

  /// No description provided for @homeCompanion.
  ///
  /// In en, this message translates to:
  /// **'A moment for your faith, every day'**
  String get homeCompanion;

  /// No description provided for @homeServices.
  ///
  /// In en, this message translates to:
  /// **'Your daily essentials'**
  String get homeServices;

  /// No description provided for @homeServicesHint.
  ///
  /// In en, this message translates to:
  /// **'Make time for what matters'**
  String get homeServicesHint;

  /// No description provided for @homeAudio.
  ///
  /// In en, this message translates to:
  /// **'Quran audio'**
  String get homeAudio;

  /// No description provided for @homeAudioHint.
  ///
  /// In en, this message translates to:
  /// **'Listen and download'**
  String get homeAudioHint;

  /// No description provided for @homeAdkarHint.
  ///
  /// In en, this message translates to:
  /// **'Remembrance and reflection'**
  String get homeAdkarHint;

  /// No description provided for @homeQiblaHint.
  ///
  /// In en, this message translates to:
  /// **'Find your prayer direction'**
  String get homeQiblaHint;

  /// No description provided for @homeSunnahHint.
  ///
  /// In en, this message translates to:
  /// **'Guidance from the Prophet ﷺ'**
  String get homeSunnahHint;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeAbout.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get homeAbout;

  /// No description provided for @homeAboutBody.
  ///
  /// In en, this message translates to:
  /// **'Your daily companion for Quran, remembrance and prayer times, thoughtfully made to support your worship.'**
  String get homeAboutBody;

  /// No description provided for @homeShare.
  ///
  /// In en, this message translates to:
  /// **'Share the app'**
  String get homeShare;

  /// No description provided for @homeClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get homeClose;

  /// No description provided for @homeHijri.
  ///
  /// In en, this message translates to:
  /// **'Hijri date'**
  String get homeHijri;

  /// No description provided for @homeGregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian date'**
  String get homeGregorian;

  /// No description provided for @homeNextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get homeNextPrayer;

  /// No description provided for @homeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Until the call to prayer'**
  String get homeRemaining;

  /// No description provided for @homePrayerSoon.
  ///
  /// In en, this message translates to:
  /// **'Prayer time is near'**
  String get homePrayerSoon;

  /// No description provided for @homeAllPrayers.
  ///
  /// In en, this message translates to:
  /// **'All prayer times'**
  String get homeAllPrayers;

  /// No description provided for @homePrayerLoading.
  ///
  /// In en, this message translates to:
  /// **'Calculating prayer times'**
  String get homePrayerLoading;

  /// No description provided for @homePrayerLocation.
  ///
  /// In en, this message translates to:
  /// **'Set your location to see prayer times'**
  String get homePrayerLocation;

  /// No description provided for @homePrayerError.
  ///
  /// In en, this message translates to:
  /// **'Could not load prayer times'**
  String get homePrayerError;

  /// No description provided for @homeStartReading.
  ///
  /// In en, this message translates to:
  /// **'Start reading'**
  String get homeStartReading;

  /// No description provided for @homeContinueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get homeContinueReading;

  /// No description provided for @homeReadingHint.
  ///
  /// In en, this message translates to:
  /// **'A few verses, a moment of peace'**
  String get homeReadingHint;

  /// No description provided for @homeReadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Reading progress'**
  String get homeReadingProgress;

  /// No description provided for @homePage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get homePage;

  /// No description provided for @homeVerse.
  ///
  /// In en, this message translates to:
  /// **'Verse'**
  String get homeVerse;

  /// No description provided for @homeDailyDua.
  ///
  /// In en, this message translates to:
  /// **'Today’s supplication'**
  String get homeDailyDua;

  /// No description provided for @homeDailyDuaHint.
  ///
  /// In en, this message translates to:
  /// **'A supplication for each day'**
  String get homeDailyDuaHint;

  /// No description provided for @homeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// No description provided for @homeShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get homeShowLess;

  /// No description provided for @homeShowDua.
  ///
  /// In en, this message translates to:
  /// **'Read full supplication'**
  String get homeShowDua;

  /// No description provided for @homeCopyDua.
  ///
  /// In en, this message translates to:
  /// **'Copy supplication'**
  String get homeCopyDua;

  /// No description provided for @homeShareDua.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get homeShareDua;

  /// No description provided for @homeCopied.
  ///
  /// In en, this message translates to:
  /// **'Supplication copied'**
  String get homeCopied;

  /// No description provided for @homeDuaError.
  ///
  /// In en, this message translates to:
  /// **'Could not load today’s supplication'**
  String get homeDuaError;

  /// No description provided for @homeRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get homeRetry;

  /// No description provided for @homeAdkarShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Remembrance throughout your day'**
  String get homeAdkarShortcuts;

  /// No description provided for @homeAdkarShortcutsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a remembrance to begin'**
  String get homeAdkarShortcutsHint;

  /// No description provided for @homeMorningEvening.
  ///
  /// In en, this message translates to:
  /// **'Morning & evening'**
  String get homeMorningEvening;

  /// No description provided for @homeSleep.
  ///
  /// In en, this message translates to:
  /// **'Before sleep'**
  String get homeSleep;

  /// No description provided for @homeAfterPrayer.
  ///
  /// In en, this message translates to:
  /// **'After prayer'**
  String get homeAfterPrayer;

  /// No description provided for @homeWake.
  ///
  /// In en, this message translates to:
  /// **'Waking up'**
  String get homeWake;

  /// No description provided for @homeSadness.
  ///
  /// In en, this message translates to:
  /// **'Worry & sadness'**
  String get homeSadness;

  /// No description provided for @homeForgiveness.
  ///
  /// In en, this message translates to:
  /// **'Forgiveness'**
  String get homeForgiveness;

  /// No description provided for @homeRecommended.
  ///
  /// In en, this message translates to:
  /// **'For this moment'**
  String get homeRecommended;

  /// No description provided for @homeAdkarError.
  ///
  /// In en, this message translates to:
  /// **'Could not load remembrance'**
  String get homeAdkarError;

  /// No description provided for @homePagesRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} pages remaining'**
  String homePagesRemaining(int count);

  /// No description provided for @prayerSchedule.
  ///
  /// In en, this message translates to:
  /// **'Prayer schedule'**
  String get prayerSchedule;

  /// No description provided for @prayerOtherDay.
  ///
  /// In en, this message translates to:
  /// **'Selected day’s schedule'**
  String get prayerOtherDay;

  /// No description provided for @prayerTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get prayerTomorrow;

  /// No description provided for @prayerPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get prayerPrevious;

  /// No description provided for @prayerNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get prayerNextDay;

  /// No description provided for @prayerSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get prayerSelectDate;

  /// No description provided for @prayerLocation.
  ///
  /// In en, this message translates to:
  /// **'Calculation location'**
  String get prayerLocation;

  /// No description provided for @prayerUpdateLocation.
  ///
  /// In en, this message translates to:
  /// **'Update location'**
  String get prayerUpdateLocation;

  /// No description provided for @prayerManualLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose a city'**
  String get prayerManualLocation;

  /// No description provided for @prayerSettings.
  ///
  /// In en, this message translates to:
  /// **'Calculation, Asr & adhan'**
  String get prayerSettings;

  /// No description provided for @prayerAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust minutes'**
  String get prayerAdjust;

  /// No description provided for @prayerAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'The adjustment is added to the calculated time and also applies to notifications.'**
  String get prayerAdjustHint;

  /// No description provided for @prayerReset.
  ///
  /// In en, this message translates to:
  /// **'Reset adjustments'**
  String get prayerReset;

  /// No description provided for @prayerResetHint.
  ///
  /// In en, this message translates to:
  /// **'Restore calculated times without adjustments?'**
  String get prayerResetHint;

  /// No description provided for @prayerSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get prayerSave;

  /// No description provided for @prayerCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get prayerCancel;

  /// No description provided for @prayerPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get prayerPassed;

  /// No description provided for @prayerUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get prayerUpcoming;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerSunriseHint.
  ///
  /// In en, this message translates to:
  /// **'Sunrise time'**
  String get prayerSunriseHint;

  /// No description provided for @prayerNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'Notifications on'**
  String get prayerNotificationsOn;

  /// No description provided for @prayerNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications off'**
  String get prayerNotificationsOff;

  /// No description provided for @prayerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No prayer times available for this day'**
  String get prayerUnavailable;

  /// No description provided for @prayerTomorrowUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Next prayer times are not available yet. Update your location to load them.'**
  String get prayerTomorrowUnavailable;

  /// No description provided for @prayerLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Set your location or choose a city. Saved times are shown when available.'**
  String get prayerLocationHint;

  /// No description provided for @prayerLocationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your location was deleted. Saved times may use a previous location. Update it now?'**
  String get prayerLocationDeleted;

  /// No description provided for @prayerLocationLoading.
  ///
  /// In en, this message translates to:
  /// **'Updating location and prayer times'**
  String get prayerLocationLoading;

  /// No description provided for @prayerLocationError.
  ///
  /// In en, this message translates to:
  /// **'Could not update location. Choose a city or try again.'**
  String get prayerLocationError;

  /// No description provided for @prayerSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the adjustment. Try again.'**
  String get prayerSaveError;

  /// No description provided for @prayerInterval.
  ///
  /// In en, this message translates to:
  /// **'Time between prayers'**
  String get prayerInterval;

  /// No description provided for @prayerDeviceSettings.
  ///
  /// In en, this message translates to:
  /// **'Permission settings'**
  String get prayerDeviceSettings;

  /// No description provided for @prayerGpsSettings.
  ///
  /// In en, this message translates to:
  /// **'Location settings'**
  String get prayerGpsSettings;

  /// No description provided for @prayerLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is unavailable. Allow it in settings or choose a city.'**
  String get prayerLocationDenied;

  /// No description provided for @prayerGpsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are off. Enable them or choose a city.'**
  String get prayerGpsDisabled;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsOverview.
  ///
  /// In en, this message translates to:
  /// **'Reminders for your day'**
  String get notificationsOverview;

  /// No description provided for @notificationsEnabledTypes.
  ///
  /// In en, this message translates to:
  /// **'Reminder types enabled in settings'**
  String get notificationsEnabledTypes;

  /// No description provided for @notificationsPending.
  ///
  /// In en, this message translates to:
  /// **'Requests scheduled with the system'**
  String get notificationsPending;

  /// No description provided for @notificationsPermission.
  ///
  /// In en, this message translates to:
  /// **'System permission'**
  String get notificationsPermission;

  /// No description provided for @notificationsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get notificationsAllowed;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get notificationsBlocked;

  /// No description provided for @notificationsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get notificationsUnknown;

  /// No description provided for @notificationsPermissionHint.
  ///
  /// In en, this message translates to:
  /// **'Your preferences are saved, but the system is blocking notifications. Allow them to receive reminders.'**
  String get notificationsPermissionHint;

  /// No description provided for @notificationsExactHint.
  ///
  /// In en, this message translates to:
  /// **'Prayer and daily reminder scheduling requires exact alarm access on Android.'**
  String get notificationsExactHint;

  /// No description provided for @notificationsGrant.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get notificationsGrant;

  /// No description provided for @notificationsExact.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms'**
  String get notificationsExact;

  /// No description provided for @notificationsSystemSettings.
  ///
  /// In en, this message translates to:
  /// **'System settings'**
  String get notificationsSystemSettings;

  /// No description provided for @notificationsPreferencesHint.
  ///
  /// In en, this message translates to:
  /// **'Prayer, remembrance and Quran switches are independent. Delivery also depends on system permissions.'**
  String get notificationsPreferencesHint;

  /// No description provided for @notificationsPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer & adhan'**
  String get notificationsPrayer;

  /// No description provided for @notificationsPrayerMaster.
  ///
  /// In en, this message translates to:
  /// **'Prayer notifications'**
  String get notificationsPrayerMaster;

  /// No description provided for @notificationsPrayerHint.
  ///
  /// In en, this message translates to:
  /// **'Master switch for the six prayer-time alerts'**
  String get notificationsPrayerHint;

  /// No description provided for @notificationsDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily reminders'**
  String get notificationsDaily;

  /// No description provided for @notificationsMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning remembrance'**
  String get notificationsMorning;

  /// No description provided for @notificationsEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening remembrance'**
  String get notificationsEvening;

  /// No description provided for @notificationsQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran reading'**
  String get notificationsQuran;

  /// No description provided for @notificationsEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get notificationsEveryDay;

  /// No description provided for @notificationsAtFajr.
  ///
  /// In en, this message translates to:
  /// **'Automatically at Fajr'**
  String get notificationsAtFajr;

  /// No description provided for @notificationsAtMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Automatically at Maghrib'**
  String get notificationsAtMaghrib;

  /// No description provided for @notificationsAfterFajr.
  ///
  /// In en, this message translates to:
  /// **'Automatically 30 minutes after Fajr'**
  String get notificationsAfterFajr;

  /// No description provided for @notificationsTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get notificationsTime;

  /// No description provided for @notificationsAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Use automatic time'**
  String get notificationsAutomatic;

  /// No description provided for @notificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get notificationsOff;

  /// No description provided for @notificationsOn.
  ///
  /// In en, this message translates to:
  /// **'Enabled in settings'**
  String get notificationsOn;

  /// No description provided for @notificationsPrayerOffHint.
  ///
  /// In en, this message translates to:
  /// **'Enable prayer notifications to control individual alerts'**
  String get notificationsPrayerOffHint;

  /// No description provided for @notificationsSounds.
  ///
  /// In en, this message translates to:
  /// **'Prayer audio'**
  String get notificationsSounds;

  /// No description provided for @notificationsSoundChannels.
  ///
  /// In en, this message translates to:
  /// **'Notification sounds'**
  String get notificationsSoundChannels;

  /// No description provided for @notificationsSoundsHint.
  ///
  /// In en, this message translates to:
  /// **'Manage sounds per type in Android settings'**
  String get notificationsSoundsHint;

  /// No description provided for @notificationsAdhan.
  ///
  /// In en, this message translates to:
  /// **'Adhan audio'**
  String get notificationsAdhan;

  /// No description provided for @notificationsTone.
  ///
  /// In en, this message translates to:
  /// **'Notification tone'**
  String get notificationsTone;

  /// No description provided for @notificationsVibrate.
  ///
  /// In en, this message translates to:
  /// **'Silent vibration'**
  String get notificationsVibrate;

  /// No description provided for @notificationsAudioMode.
  ///
  /// In en, this message translates to:
  /// **'Alert mode'**
  String get notificationsAudioMode;

  /// No description provided for @notificationsReciter.
  ///
  /// In en, this message translates to:
  /// **'Muezzin'**
  String get notificationsReciter;

  /// No description provided for @notificationsCustomize.
  ///
  /// In en, this message translates to:
  /// **'Customize prayers'**
  String get notificationsCustomize;

  /// No description provided for @notificationsSeasonal.
  ///
  /// In en, this message translates to:
  /// **'Ramadan reminders'**
  String get notificationsSeasonal;

  /// No description provided for @notificationsSeasonalHint.
  ///
  /// In en, this message translates to:
  /// **'Independent reminders available when Ramadan features are enabled'**
  String get notificationsSeasonalHint;

  /// No description provided for @notificationsHistory.
  ///
  /// In en, this message translates to:
  /// **'Reminder history'**
  String get notificationsHistory;

  /// No description provided for @notificationsHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'App record of past reminder times and updates; it does not confirm system delivery.'**
  String get notificationsHistoryHint;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reminders in your history'**
  String get notificationsEmpty;

  /// No description provided for @notificationsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete from history'**
  String get notificationsDelete;

  /// No description provided for @notificationsReadAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsReadAll;

  /// No description provided for @notificationsError.
  ///
  /// In en, this message translates to:
  /// **'Could not finish the change. Check permissions and retry; preferences may have been saved.'**
  String get notificationsError;

  /// No description provided for @notificationsRetry.
  ///
  /// In en, this message translates to:
  /// **'Sync schedules again'**
  String get notificationsRetry;

  /// No description provided for @notificationsRefreshing.
  ///
  /// In en, this message translates to:
  /// **'Saving changes'**
  String get notificationsRefreshing;

  /// No description provided for @notificationsSynced.
  ///
  /// In en, this message translates to:
  /// **'Schedules updated'**
  String get notificationsSynced;

  /// No description provided for @settingsPersonalization.
  ///
  /// In en, this message translates to:
  /// **'Personalization'**
  String get settingsPersonalization;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsLight;

  /// No description provided for @settingsDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsDark;

  /// No description provided for @settingsArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get settingsArabic;

  /// No description provided for @settingsEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsEnglish;

  /// No description provided for @settingsGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get settingsGerman;

  /// No description provided for @settingsAdkarFont.
  ///
  /// In en, this message translates to:
  /// **'Remembrance text size'**
  String get settingsAdkarFont;

  /// No description provided for @settingsFontHint.
  ///
  /// In en, this message translates to:
  /// **'Preview the text used on remembrance pages'**
  String get settingsFontHint;

  /// No description provided for @settingsFontPreview.
  ///
  /// In en, this message translates to:
  /// **'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'**
  String get settingsFontPreview;

  /// No description provided for @settingsPrayerLocation.
  ///
  /// In en, this message translates to:
  /// **'Prayer & location'**
  String get settingsPrayerLocation;

  /// No description provided for @settingsCalculation.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get settingsCalculation;

  /// No description provided for @settingsMadhab.
  ///
  /// In en, this message translates to:
  /// **'Asr calculation'**
  String get settingsMadhab;

  /// No description provided for @settingsStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (Shafi, Maliki, Hanbali)'**
  String get settingsStandard;

  /// No description provided for @settingsHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get settingsHanafi;

  /// No description provided for @settings24Hour.
  ///
  /// In en, this message translates to:
  /// **'24-hour time'**
  String get settings24Hour;

  /// No description provided for @settingsLocation.
  ///
  /// In en, this message translates to:
  /// **'Update location'**
  String get settingsLocation;

  /// No description provided for @settingsLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Location used for prayer times and Qibla'**
  String get settingsLocationHint;

  /// No description provided for @settingsUpdateLocationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your location will be used for prayer times and Qibla and saved locally as described in the privacy policy. Continue?'**
  String get settingsUpdateLocationConfirm;

  /// No description provided for @settingsLocationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Location and prayer times updated'**
  String get settingsLocationUpdated;

  /// No description provided for @settingsDeleteLocation.
  ///
  /// In en, this message translates to:
  /// **'Delete location data'**
  String get settingsDeleteLocation;

  /// No description provided for @settingsDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'You will need to set your location again for prayer times and Qibla'**
  String get settingsDeleteHint;

  /// No description provided for @settingsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete your saved location data? Prayer times and Qibla may be inaccurate until you set your location again.'**
  String get settingsDeleteConfirm;

  /// No description provided for @settingsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Location data deleted'**
  String get settingsDeleted;

  /// No description provided for @settingsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get settingsDelete;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data & preferences'**
  String get settingsData;

  /// No description provided for @settingsReset.
  ///
  /// In en, this message translates to:
  /// **'Restore defaults'**
  String get settingsReset;

  /// No description provided for @settingsResetHint.
  ///
  /// In en, this message translates to:
  /// **'Remembrance, prayer and related notification preferences'**
  String get settingsResetHint;

  /// No description provided for @settingsResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remembrance text size, prayer calculation, time display and related reminder settings will return to their defaults. Continue?'**
  String get settingsResetConfirm;

  /// No description provided for @settingsResetDone.
  ///
  /// In en, this message translates to:
  /// **'Default preferences restored'**
  String get settingsResetDone;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support & sharing'**
  String get settingsSupport;

  /// No description provided for @settingsRate.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get settingsRate;

  /// No description provided for @settingsRateHint.
  ///
  /// In en, this message translates to:
  /// **'Share your feedback on the app store'**
  String get settingsRateHint;

  /// No description provided for @settingsShare.
  ///
  /// In en, this message translates to:
  /// **'Share the app'**
  String get settingsShare;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsAboutHint.
  ///
  /// In en, this message translates to:
  /// **'Version, privacy, terms and licenses'**
  String get settingsAboutHint;

  /// No description provided for @settingsNotificationHint.
  ///
  /// In en, this message translates to:
  /// **'Prayer, remembrance, Quran and available reminders'**
  String get settingsNotificationHint;

  /// No description provided for @settingsQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran preferences'**
  String get settingsQuran;

  /// No description provided for @settingsQuranHint.
  ///
  /// In en, this message translates to:
  /// **'Reading, display and audio'**
  String get settingsQuranHint;

  /// No description provided for @settingsError.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the action. Try again.'**
  String get settingsError;

  /// No description provided for @settingsLinkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store link is not available for this platform yet.'**
  String get settingsLinkUnavailable;

  /// No description provided for @settingsAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic by location'**
  String get settingsAutomatic;

  /// No description provided for @settingsMethodMwl.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get settingsMethodMwl;

  /// No description provided for @settingsMethodUmm.
  ///
  /// In en, this message translates to:
  /// **'Umm Al-Qura, Makkah'**
  String get settingsMethodUmm;

  /// No description provided for @settingsMethodEgypt.
  ///
  /// In en, this message translates to:
  /// **'Egyptian General Authority of Survey'**
  String get settingsMethodEgypt;

  /// No description provided for @settingsMethodKarachi.
  ///
  /// In en, this message translates to:
  /// **'University of Islamic Sciences, Karachi'**
  String get settingsMethodKarachi;

  /// No description provided for @settingsMethodTurkey.
  ///
  /// In en, this message translates to:
  /// **'Diyanet, Turkey'**
  String get settingsMethodTurkey;

  /// No description provided for @settingsMethodDubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai Islamic Affairs'**
  String get settingsMethodDubai;

  /// No description provided for @settingsMethodMoon.
  ///
  /// In en, this message translates to:
  /// **'Moonsighting Committee'**
  String get settingsMethodMoon;

  /// No description provided for @settingsMethodIsna.
  ///
  /// In en, this message translates to:
  /// **'Islamic Society of North America (ISNA)'**
  String get settingsMethodIsna;

  /// No description provided for @settingsMethodKuwait.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get settingsMethodKuwait;

  /// No description provided for @settingsMethodQatar.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get settingsMethodQatar;

  /// No description provided for @settingsMethodSingapore.
  ///
  /// In en, this message translates to:
  /// **'Singapore'**
  String get settingsMethodSingapore;

  /// No description provided for @settingsMethodTehran.
  ///
  /// In en, this message translates to:
  /// **'Institute of Geophysics, Tehran'**
  String get settingsMethodTehran;

  /// No description provided for @settingsLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get settingsLicenses;

  /// No description provided for @settingsNoLicenses.
  ///
  /// In en, this message translates to:
  /// **'No licenses available'**
  String get settingsNoLicenses;

  /// No description provided for @settingsVersionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Version unavailable'**
  String get settingsVersionUnavailable;

  /// No description provided for @settingsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get settingsRetry;

  /// No description provided for @settingsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get settingsDone;

  /// No description provided for @imageCreditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Image credits'**
  String get imageCreditsTitle;

  /// No description provided for @imageCreditsDescription.
  ///
  /// In en, this message translates to:
  /// **'With thanks to Mohamed Hassan, the artist behind the illustrations used in this app. Visit his website and explore the original source of each image below.'**
  String get imageCreditsDescription;

  /// No description provided for @imageCreditsArtist.
  ///
  /// In en, this message translates to:
  /// **'Artist'**
  String get imageCreditsArtist;

  /// No description provided for @imageCreditsWebsite.
  ///
  /// In en, this message translates to:
  /// **'Visit artist website'**
  String get imageCreditsWebsite;

  /// No description provided for @imageCreditsMosque.
  ///
  /// In en, this message translates to:
  /// **'Mosque and Ramadan moon'**
  String get imageCreditsMosque;

  /// No description provided for @imageCreditsQuran.
  ///
  /// In en, this message translates to:
  /// **'The Holy Quran'**
  String get imageCreditsQuran;

  /// No description provided for @imageCreditsViewSource.
  ///
  /// In en, this message translates to:
  /// **'View original source'**
  String get imageCreditsViewSource;

  /// No description provided for @imageCreditsLinkError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link. Please try again.'**
  String get imageCreditsLinkError;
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
      <String>['ar', 'de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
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
