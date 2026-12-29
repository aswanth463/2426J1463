import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

/// Detailed guidance view for general document category items without a single
/// central government portal, with optional bookmark toggle.
class CategoryDocumentDetailScreen extends StatelessWidget {
  const CategoryDocumentDetailScreen({
    super.key,
    required this.document,
    this.savedProvider,
  });

  final CategoryDocumentItem document;
  final SavedDocumentsProvider? savedProvider;

  @override
  Widget build(BuildContext context) {
    final guidance = DocumentGuidanceService.fromCategoryDocument(document);
    final provider = savedProvider;

    return Scaffold(
      appBar: AppBar(
        title: Text(document.title, overflow: TextOverflow.ellipsis),
        actions: [
          if (provider != null)
            ListenableBuilder(
              listenable: provider,
              builder: (context, _) {
                final saved = provider.isSaved(
                  document.id,
                  SavedEntryType.document,
                );
                return IconButton(
                  tooltip: saved ? 'Remove bookmark' : 'Save document',
                  icon: Icon(
                    saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_outline_rounded,
                  ),
                  onPressed: () async {
                    final nowSaved = await provider.toggleSave(
                      targetId: document.id,
                      title: document.title,
                      subtitle: document.subtitle,
                      type: SavedEntryType.document,
                      folder: document.categoryTitle == 'Education'
                          ? 'Education'
                          : 'General',
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            nowSaved
                                ? 'Saved ${document.title} to bookmarks'
                                : 'Removed ${document.title} from bookmarks',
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
