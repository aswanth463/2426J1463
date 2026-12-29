import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

/// Detail page for documents organized inside `DocumentCategoryCatalog` that
/// are not mapped to one of the central `GovernmentServiceCatalog` portals.
class CategoryDocumentDetailScreen extends StatelessWidget {
  const CategoryDocumentDetailScreen({
    super.key,
    required this.document,
  });

  final CategoryDocumentItem document;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(document.title, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
          child: ResponsiveContainer(
            maxWidth: 920,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconTile(
                            icon: document.icon,
                            tone: document.tone,
                            size: 56,
                            iconSize: AppConstants.iconLg,
                          ),
                          const SizedBox(width: AppConstants.spacingMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: AppConstants.spacingSm,
                                  runSpacing: AppConstants.spacingXs,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      document.title,
                                      style: textTheme.headlineSmall,
                                    ),
                                    StatusBadge(
                                      label: document.categoryTitle,
                                      tone: document.tone,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppConstants.spacingXs),
                                Text(
                                  document.issuingAuthority,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      Text(document.summary, style: textTheme.bodyLarge),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                const SectionHeader(
                  title: 'Recommended Format',
                  subtitle: 'Keep records clear and readable for verification.',
                ),
                const SizedBox(height: AppConstants.spacingSm),
                SurfaceCard(
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  child: Row(
                    children: [
                      const IconTile(
                        icon: Icons.picture_as_pdf_outlined,
                        tone: AppTone.info,
                        size: 40,
                        iconSize: 20,
                      ),
                      const SizedBox(width: AppConstants.spacingMd),
                      Expanded(
                        child: Text(
                          document.formatHint,
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                const SectionHeader(
                  title: 'Checklist & Storage Tips',
                  subtitle: 'Practical guidance before uploading or sharing.',
                ),
                const SizedBox(height: AppConstants.spacingSm),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final tip in document.checklistTips)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: AppConstants.spacingSm),
                              Expanded(
                                child: Text(tip, style: textTheme.bodyMedium),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
