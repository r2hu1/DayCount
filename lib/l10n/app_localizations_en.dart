// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DayCount';

  @override
  String get tagline => 'Every date that matters, in one place.';

  @override
  String get onboardingSubcopy =>
      'Count down to what\'s next, or track how long it\'s been. Free widgets, 100% offline, no account.';

  @override
  String get addFirstDate => 'Add your first date';

  @override
  String get exploreWithExamples => 'Explore with examples';

  @override
  String get newDate => 'New date';

  @override
  String get editDate => 'Edit date';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get discard => 'Discard';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesBody => 'You have unsaved changes to this date.';

  @override
  String get filterAll => 'All';

  @override
  String get filterUntil => 'Until';

  @override
  String get filterSince => 'Since';

  @override
  String get filterArchived => 'Archived';

  @override
  String get emptyTitle => 'No dates yet.';

  @override
  String get emptySubtitle =>
      'Add an exam, trip, birthday, or something you want to track since.';

  @override
  String get searchHint => 'Search dates, notes, categories...';

  @override
  String noSearchMatches(String query) {
    return 'No dates match \"$query\"';
  }

  @override
  String get clearSearch => 'Clear search';

  @override
  String get today => 'TODAY';

  @override
  String get tomorrow => 'TOMORROW';

  @override
  String get yesterday => 'YESTERDAY';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'DAYS LEFT',
      one: 'DAY LEFT',
    );
    return '$_temp0';
  }

  @override
  String daysSince(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'DAYS SINCE',
      one: 'DAY SINCE',
    );
    return '$_temp0';
  }

  @override
  String get resetCounter => 'Reset Counter';

  @override
  String get undo => 'Undo';

  @override
  String get widgetBanner =>
      'Want this on your home screen? Add a free widget →';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get widgetGalleryTitle => 'Widgets';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get recentlyDeletedTitle => 'Recently Deleted';

  @override
  String get backupTitle => 'Backup & Data';

  @override
  String get privacyPledge => '100% Offline. No ads. No tracking. No account.';
}
