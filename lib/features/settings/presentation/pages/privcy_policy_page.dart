import 'package:material_ui/material_ui.dart';
import '../../../../core/constants/env.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../widgets/legal_document_view.dart';

class PrivcyPolicyPage extends StatelessWidget {
  const PrivcyPolicyPage({super.key});
  @override
  Widget build(BuildContext context) => LegalDocumentView(
    title: AppLocalizations.of(context)!.privacy_policy,
    url: Env.privcyPolicyUrl,
  );
}
