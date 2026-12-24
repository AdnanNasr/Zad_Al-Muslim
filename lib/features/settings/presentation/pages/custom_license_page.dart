import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../widgets/preference_components.dart';

final settingsLicensesProvider =
    FutureProvider<Map<String, List<LicenseEntry>>>((ref) async {
      final packages = <String, List<LicenseEntry>>{};
      await for (final license in LicenseRegistry.licenses) {
        for (final package in license.packages) {
          packages.putIfAbsent(package, () => []).add(license);
        }
      }
      return packages;
    });

class CustomLicensePage extends ConsumerWidget {
  const CustomLicensePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final licenses = ref.watch(settingsLicensesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsLicenses)),
      body: licenses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton.icon(
            onPressed: () => ref.invalidate(settingsLicensesProvider),
            icon: const Icon(Icons.refresh),
            label: Text(l.settingsRetry),
          ),
        ),
        data: (packages) {
          final names = packages.keys.toList()..sort();
          if (names.isEmpty) return Center(child: Text(l.settingsNoLicenses));
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: names.length,
                itemBuilder: (context, index) => PreferenceTile(
                  title: names[index],
                  icon: Icons.code_rounded,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PackageLicenseDetailPage(
                        packageName: names[index],
                        licenses: packages[names[index]]!,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class PackageLicenseDetailPage extends StatelessWidget {
  const PackageLicenseDetailPage({
    super.key,
    required this.packageName,
    required this.licenses,
  });
  final String packageName;
  final List<LicenseEntry> licenses;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(packageName)),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: SelectionArea(
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: licenses.length,
            separatorBuilder: (_, _) => const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(),
            ),
            itemBuilder: (context, index) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final paragraph in licenses[index].paragraphs)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      top: 8,
                      start: paragraph.indent < 0
                          ? 0
                          : (paragraph.indent * 10.0).clamp(0, 40),
                    ),
                    child: Text(
                      paragraph.text,
                      textDirection: TextDirection.ltr,
                      textAlign:
                          paragraph.indent == LicenseParagraph.centeredIndent
                          ? TextAlign.center
                          : TextAlign.start,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(height: 1.6),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
