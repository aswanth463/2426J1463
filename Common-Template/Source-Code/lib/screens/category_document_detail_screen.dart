import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

/// Detailed guidance view for general document category items without a single
/// central government portal.
class CategoryDocumentDetailScreen extends StatelessWidget {
  const CategoryDocumentDetailScreen({
    super.key,
    required this.document,
  });

  final CategoryDocumentItem document;

  @override
  Widget build(BuildContext context) {
    final guidance = DocumentGuidanceService.fromCategoryDocument(document);

    return Scaffold(
      appBar: AppBar(
        title: Text(document.title, overflow: TextOverflow.ellipsis),
      ),
      body: DocumentGuidanceView(guidance: guidance),
    );
  }
}
