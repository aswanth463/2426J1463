import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

/// Detailed guidance view for one of the 8 verified government services,
/// including a persistent bookmark toggle when [savedProvider] is provided.
class GovernmentServiceDetailScreen extends StatelessWidget {
  const GovernmentServiceDetailScreen({
    super.key,
    required this.service,
    this.savedProvider,
  });

  final GovernmentService service;
  final SavedDocumentsProvider? savedProvider;

  @override
  Widget build(BuildContext context) {
    final guidance = DocumentGuidanceService.fromGovernmentService(service);
    final provider = savedProvider;

    return Scaffold(
      appBar: AppBar(
        title: Text(service.title, overflow: TextOverflow.ellipsis),
        actions: [
          if (provider != null)
            ListenableBuilder(
              listenable: provider,
              builder: (context, _) {
                final saved = provider.isSaved(
                  service.id,
                  SavedEntryType.guidance,
                );
                return IconButton(
                  tooltip: saved ? 'Remove bookmark' : 'Save guidance',
                  icon: Icon(
                    saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_outline_rounded,
                  ),
                  onPressed: () async {
                    final nowSaved = await provider.toggleSave(
                      targetId: service.id,
                      title: service.title,
                      subtitle: service.issuingAuthority,
                      type: SavedEntryType.guidance,
                      folder: service.category == 'Tax'
                          ? 'Tax'
                          : service.category == 'Identity'
                              ? 'Identity'
                              : 'General',
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            nowSaved
                                ? 'Saved ${service.title} to bookmarks'
                                : 'Removed ${service.title} from bookmarks',
                          ),
                        ),
                      );
                  },
                );
              },
            ),
        ],
      ),
      body: DocumentGuidanceView(guidance: guidance),
    );
  }
}
