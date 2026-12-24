import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/env.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../widgets/legal_document_view.dart';

class TermsOfUsePage extends StatelessWidget {
  const TermsOfUsePage({super.key});
  @override
  Widget build(BuildContext context) => LegalDocumentView(
    title: AppLocalizations.of(context)!.terms_of_use,
    url: Env.termsOfuseUrl,
  );
}
