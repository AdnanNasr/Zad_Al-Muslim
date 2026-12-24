import 'package:flutter_svg/svg.dart';
import 'package:zad_al_muslim/core/common/widgets/home/home_theme.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_components.dart';
import 'package:zad_al_muslim/features/ramadan/ramadan_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zad_al_muslim/core/common/providers/home_clock_provider.dart';
import 'package:zad_al_muslim/core/common/widgets/home/home_header.dart';
import 'package:zad_al_muslim/core/common/widgets/home/service_tile.dart';
import 'package:zad_al_muslim/core/common/widgets/home/today_duaa.dart';
import 'package:zad_al_muslim/core/constants/routes.dart';
import 'package:zad_al_muslim/core/constants/shared_pref_keys.dart';
import 'package:zad_al_muslim/core/l10n/app_localizations.dart';
import 'package:zad_al_muslim/features/quran/data/models/mark.dart';
import 'package:zad_al_muslim/features/quran/presentation/pages/quran_pages.dart';
import 'package:zad_al_muslim/core/common/widgets/home/next_prayer_card.dart';
import 'package:zad_al_muslim/core/common/widgets/home/quick_adkar_strip.dart';
import 'package:zad_al_muslim/core/common/widgets/home/reading_progress_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(homeClockProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = homeTheme(Theme.of(context));
    return Theme(
      data: theme,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                theme.colorScheme.primaryContainer.withValues(alpha: .5),
                theme.scaffoldBackgroundColor,
              ],
              stops: const [0, .6],
            ),
          ),
          child: SafeArea(
            bottom: false,
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: ListView(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom + 24,
                  ),
                  children: [
                    const HomeHeader(),
                    const NextPrayerCard(),
                    ReadingProgressCard(
                      onTap: (mark) => _openQuran(context, mark),
                    ),
                    const PrimarySectionWidget(),
                    const RamadanHomeDecoration(),
                    const RamadanTodayCard(),
                    const QuickAdkarStrip(),
                    const TodayDuaa(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openQuran(BuildContext context, Mark? position) {
    if (position == null) {
      Navigator.of(context).pushNamed(Routes.selectSurahPage);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuranPages(
          highlightVerse: position.ayahNumber,
          highlightSurah: position.surahNumber,
          pageNumber: position.pageNumber,
        ),
      ),
    );
  }
}

class PrimarySectionWidget extends ConsumerWidget {
  const PrimarySectionWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final localizations = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.homeServices,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            localizations.homeServicesHint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
              final columns = constraints.maxWidth >= 700 && scale < 1.4
                  ? 4
                  : constraints.maxWidth >= 300 && scale < 1.7
                  ? 2
                  : 1;
              final width =
                  (constraints.maxWidth - 12 * (columns - 1)) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ServiceTile(
                    width: width,
                    title: localizations.homeAudio,
                    subtitle: localizations.homeAudioHint,
                    icon: SvgPicture.asset(
                      'assets/svgs/listening.svg',
                      width: 26,
                      height: 26,
                      colorFilter: ColorFilter.mode(
                        colorScheme.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                    accentColor: colorScheme.primary,
                    onTap: () => _openQuranMoratal(context),
                  ),
                  ServiceTile(
                    width: width,
                    title: localizations.adkar_adia,
                    subtitle: localizations.homeAdkarHint,
                    icon: SvgPicture.asset(
                      'assets/svgs/ruqyah-book.svg',
                      width: 26,
                      height: 26,
                      colorFilter: ColorFilter.mode(
                        colorScheme.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                    accentColor: colorScheme.primary,
                    onTap: () => Navigator.of(context).pushNamed('/adkar_page'),
                  ),
                  ServiceTile(
                    width: width,
                    title: localizations.qebla_direction,
                    subtitle: localizations.homeQiblaHint,
                    icon: SvgPicture.asset(
                      'assets/svgs/qibla-arrow.svg',
                      width: 26,
                      height: 26,
                      colorFilter: ColorFilter.mode(
                        colorScheme.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                    accentColor: colorScheme.primary,
                    onTap: () => Navigator.of(context).pushNamed('/qebla_page'),
                  ),
                  ServiceTile(
                    width: width,
                    title: localizations.sunah,
                    subtitle: localizations.homeSunnahHint,
                    icon: SvgPicture.asset(
                      'assets/svgs/hadith.svg',
                      width: 26,
                      height: 26,
                      colorFilter: ColorFilter.mode(
                        colorScheme.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                    accentColor: colorScheme.primary,
                    onTap: () =>
                        Navigator.of(context).pushNamed(Routes.sunnahPage),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

Future<void> _openQuranMoratal(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();

  final int permissionShownCount =
      prefs.getInt(SharedPrefKeys.batteryPermissionKey) ?? 0;

  var status = await Permission.ignoreBatteryOptimizations.status;

  if (!status.isDenied) {
    await prefs.remove(SharedPrefKeys.batteryPermissionKey);
  }

  if (permissionShownCount < 2 && status.isDenied) {
    if (context.mounted) {
      await Permission.ignoreBatteryOptimizations.request();
      await prefs.setInt(
        SharedPrefKeys.batteryPermissionKey,
        permissionShownCount + 1,
      );
    }
  }

  if (!context.mounted) return;
  await Navigator.pushNamed(context, Routes.quranMoratal);
}
