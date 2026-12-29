import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../widgets/widgets.dart';

/// Displays a chronological ledger of recent Filevia document activity.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedFilter = 'All';

  static const _filters = ['All', 'Saved', 'Viewed', 'Updated'];

  static const _entries = [
    (
      action: 'Saved',
      title: 'Residency Certificate.pdf',
      detail: 'Added to offline vault under Certificates',
      timestamp: 'Today, 10:42 AM',
      icon: Icons.bookmark_added_outlined,
      tone: AppTone.success,
    ),
    (
      action: 'Viewed',
      title: 'Annual Tax Receipt 2026.pdf',
      detail: 'Opened preview from Saved Documents',
      timestamp: 'Yesterday, 4:15 PM',
      icon: Icons.visibility_outlined,
      tone: AppTone.info,
    ),
    (
      action: 'Updated',
      title: 'Property Survey Scan.png',
      detail: 'Metadata category updated to Property',
      timestamp: 'Dec 22, 2026',
      icon: Icons.edit_note_rounded,
      tone: AppTone.warning,
    ),
    (
      action: 'Saved',
      title: 'Identity Backup Archive.zip',
      detail: 'Stored locally for offline access',
      timestamp: 'Dec 18, 2026',
      icon: Icons.cloud_done_outlined,
      tone: AppTone.primary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filtered = _selectedFilter == 'All'
        ? _entries
        : _entries.where((e) => e.action == _selectedFilter).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(
                title: 'Activity History',
                subtitle:
                    'Clear chronological ledger of recent document actions.',
              ),
              const SizedBox(height: AppConstants.spacingMd),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final filter in _filters) ...[
                      ChoiceChip(
                        label: Text(filter),
                        selected: _selectedFilter == filter,
                        onSelected: (_) =>
                            setState(() => _selectedFilter = filter),
                      ),
                      const SizedBox(width: AppConstants.spacingSm),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              if (filtered.isEmpty)
                const EmptyStateView(
                  icon: Icons.history_toggle_off_rounded,
                  title: 'No matching activity',
                  message: 'Switch filters to view earlier document history.',
                )
              else
                Column(
                  children: [
                    for (var i = 0; i < filtered.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppConstants.spacingSm),
                      SurfaceCard(
                        padding: const EdgeInsets.all(AppConstants.spacingMd),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconTile(
                              icon: filtered[i].icon,
                              tone: filtered[i].tone,
                            ),
                            const SizedBox(width: AppConstants.spacingMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          filtered[i].title,
                                          style: textTheme.titleMedium,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: AppConstants.spacingSm,
                                      ),
                                      StatusBadge(
                                        label: filtered[i].action,
                                        tone: filtered[i].tone,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppConstants.spacingXs),
                                  Text(
                                    filtered[i].detail,
                                    style: textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: AppConstants.spacingXs),
                                  Text(
                                    filtered[i].timestamp,
                                    style: textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
