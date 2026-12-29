import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'government_service_detail_screen.dart';

/// Allows users to select two or more government documents and compare their
/// purpose, requirements, validity, accepted formats, usage, and official
/// portals side-by-side in a clean, scrollable table.
class DocumentComparisonScreen extends StatefulWidget {
  const DocumentComparisonScreen({
    super.key,
    this.initialIds = const ['aadhaar', 'pan'],
  });

  final List<String> initialIds;

  @override
  State<DocumentComparisonScreen> createState() =>
      _DocumentComparisonScreenState();
}

class _DocumentComparisonScreenState extends State<DocumentComparisonScreen> {
  late List<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = [
      for (final id in widget.initialIds)
        if (GovernmentServiceCatalog.findById(id) != null) id,
    ];
  }

  List<GovernmentService> get _selectedServices => [
        for (final id in _selectedIds)
          ?GovernmentServiceCatalog.findById(id),
      ];

  void _toggleService(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _applyPreset(List<String> ids) {
    setState(() {
      _selectedIds = List<String>.from(ids);
    });
  }

  Future<void> _copyComparisonSummary(List<GovernmentService> services) async {
    final buffer = StringBuffer('Filevia Document Comparison\n');
    buffer.writeln('=' * 27);
    for (final service in services) {
      final guidance = DocumentGuidanceService.fromGovernmentService(service);
      buffer.writeln('\n${service.title} (${service.category})');
      buffer.writeln('Authority: ${service.issuingAuthority}');
      buffer.writeln('Purpose: ${guidance.purpose}');
      buffer.writeln('Validity: ${service.validityInfo}');
      buffer.writeln('Formats: ${guidance.acceptedFormats.join(', ')}');
      buffer.writeln('Requirements: ${service.requiredDocuments.join('; ')}');
      buffer.writeln('Uses: ${service.keyUses.join('; ')}');
      buffer.writeln(
        'Official Links: ${service.officialLinks.map((l) => l.url).join(', ')}',
      );
    }

    await Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Copied comparison for ${services.length} documents',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedServices;
    final canCompare = selected.length >= 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Compare Documents',
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (canCompare)
            IconButton(
              tooltip: 'Copy comparison',
              icon: const Icon(Icons.copy_rounded),
              onPressed: () => _copyComparisonSummary(selected),
            ),
          IconButton(
            tooltip: 'Reset selection',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _applyPreset(const ['aadhaar', 'pan']),
          ),
          const SizedBox(width: AppConstants.spacingXs),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
          child: ResponsiveContainer(
            maxWidth: 1200,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: 'Select Documents to Compare',
                  subtitle:
                      'Pick two or more verified government documents to view differences side-by-side.',
                  trailing: StatusBadge(
                    label: '${selected.length} selected',
                    tone: canCompare ? AppTone.success : AppTone.warning,
                    icon: canCompare
                        ? Icons.check_circle_outline_rounded
                        : Icons.info_outline_rounded,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingSm),
                SurfaceCard(
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppConstants.spacingSm,
                        runSpacing: AppConstants.spacingSm,
                        children: [
                          for (final service
                              in GovernmentServiceCatalog.services)
                            FilterChip(
                              avatar: Icon(service.icon, size: 16),
                              label: Text(service.title),
                              selected: _selectedIds.contains(service.id),
                              onSelected: (_) => _toggleService(service.id),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      const Divider(),
                      const SizedBox(height: AppConstants.spacingSm),
                      Wrap(
                        spacing: AppConstants.spacingSm,
                        runSpacing: AppConstants.spacingXs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Quick sets:',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          ActionChip(
                            label: const Text('Aadhaar vs PAN'),
                            onPressed: () =>
                                _applyPreset(const ['aadhaar', 'pan']),
                          ),
                          ActionChip(
                            label: const Text('Identity Trio'),
                            onPressed: () => _applyPreset(
                              const ['aadhaar', 'passport', 'voter-id'],
                            ),
                          ),
                          ActionChip(
                            label: const Text('Income vs Community'),
                            onPressed: () => _applyPreset(
                              const [
                                'income-certificate',
                                'community-certificate',
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                if (!canCompare)
                  const EmptyStateView(
                    icon: Icons.compare_arrows_rounded,
                    title: 'Select at least 2 documents',
                    message:
                        'Choose two or more government documents above to generate a side-by-side comparison table.',
                  )
                else ...[
                  SectionHeader(
                    title: 'Comparison Table',
                    subtitle:
                        'Scroll horizontally on narrow screens. Tap any document header for full guidance.',
                    trailing: OutlinedButton.icon(
                      onPressed: () => _copyComparisonSummary(selected),
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text('Copy Summary'),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingSm),
                  _ComparisonTable(
                    services: selected,
                    onOpenDetail: (service) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              GovernmentServiceDetailScreen(service: service),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable({
    required this.services,
    required this.onOpenDetail,
  });

  final List<GovernmentService> services;
  final ValueChanged<GovernmentService> onOpenDetail;

  static const double _labelColWidth = 148;
  static const double _docColWidth = 236;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final guidances = [
      for (final s in services)
        DocumentGuidanceService.fromGovernmentService(s),
    ];

    final rows = <_ComparisonRowData>[
      _ComparisonRowData(
        label: 'Category',
        values: [for (final s in services) s.category],
      ),
      _ComparisonRowData(
        label: 'Issuing Authority',
        values: [for (final s in services) s.issuingAuthority],
      ),
      _ComparisonRowData(
        label: 'Purpose',
        values: [for (final g in guidances) g.purpose],
      ),
      _ComparisonRowData(
        label: 'Required Documents',
        values: [
          for (final s in services)
            s.requiredDocuments.map((d) => '• $d').join('\n'),
        ],
      ),
      _ComparisonRowData(
        label: 'Validity',
        values: [for (final s in services) s.validityInfo],
      ),
      _ComparisonRowData(
        label: 'Accepted Formats',
        values: [
          for (final g in guidances)
            g.acceptedFormats.map((f) => '• $f').join('\n'),
        ],
      ),
      _ComparisonRowData(
        label: 'Common Usage',
        values: [
          for (final s in services) s.keyUses.map((u) => '• $u').join('\n'),
        ],
      ),
      _ComparisonRowData(
        label: 'Official Portals',
        values: [
          for (final s in services)
            s.officialLinks.map((l) => l.domain).join('\n'),
        ],
        highlightVerified: true,
      ),
    ];

    final totalWidth = _labelColWidth + (_docColWidth * services.length);

    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: totalWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header row
              Container(
                color: theme.colorScheme.surfaceContainer,
                padding: const EdgeInsets.symmetric(
                  vertical: AppConstants.spacingMd,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: _labelColWidth,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacingMd,
                        ),
                        child: Text(
                          'Attribute',
                          style: textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    for (final service in services)
                      SizedBox(
                        width: _docColWidth,
                        child: InkWell(
                          onTap: () => onOpenDetail(service),
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusSm),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppConstants.spacingMd,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                IconTile(
                                  icon: service.icon,
                                  tone: service.tone,
                                  size: 36,
                                  iconSize: 18,
                                ),
                                const SizedBox(width: AppConstants.spacingSm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        service.title,
                                        style: textTheme.titleSmall?.copyWith(
                                          color: theme.colorScheme.primary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        'View guidance →',
                                        style: textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Data rows
              for (var r = 0; r < rows.length; r++) ...[
                const Divider(),
                Container(
                  color: r.isEven
                      ? theme.colorScheme.surface
                      : theme.colorScheme.surfaceContainerLow,
                  padding: const EdgeInsets.symmetric(
                    vertical: AppConstants.spacingMd,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: _labelColWidth,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.spacingMd,
                          ),
                          child: Text(
                            rows[r].label,
                            style: textTheme.titleSmall,
                          ),
                        ),
                      ),
                      for (final value in rows[r].values)
                        SizedBox(
                          width: _docColWidth,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppConstants.spacingMd,
                            ),
                            child: rows[r].highlightVerified
                                ? Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.verified_outlined,
                                        size: 16,
                                        color: theme.brightness ==
                                                Brightness.dark
                                            ? AppColors.successDark
                                            : AppColors.success,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          value,
                                          style: textTheme.bodySmall?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: theme.brightness ==
                                                    Brightness.dark
                                                ? AppColors.successDark
                                                : AppColors.success,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    value,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ComparisonRowData {
  const _ComparisonRowData({
    required this.label,
    required this.values,
    this.highlightVerified = false,
  });

  final String label;
  final List<String> values;
  final bool highlightVerified;
}
