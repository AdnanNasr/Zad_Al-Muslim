import '../../../../core/constants/enums/my_enums.dart';
import '../../../../core/l10n/app_localizations.dart';

List<String> calculationMethodLabels(AppLocalizations l) => [
  l.settingsAutomatic,
  l.settingsMethodMwl,
  l.settingsMethodUmm,
  l.settingsMethodEgypt,
  l.settingsMethodKarachi,
  l.settingsMethodTurkey,
  l.settingsMethodDubai,
  l.settingsMethodMoon,
  l.settingsMethodIsna,
  l.settingsMethodKuwait,
  l.settingsMethodQatar,
  l.settingsMethodSingapore,
  l.settingsMethodTehran,
];
String languageLabel(AppLocalizations l, AppLocale language) =>
    switch (language) {
      AppLocale.ar => l.settingsArabic,
      AppLocale.en => l.settingsEnglish,
      AppLocale.de => l.settingsGerman,
    };
