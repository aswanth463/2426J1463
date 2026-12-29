import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';

/// Landing screen showcasing Filevia's responsive government-services UI system.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.themeProvider});

  final ThemeProvider themeProvider;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppConstants.spacingMd,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.verified_user_outlined,
                size: AppConstants.iconSm,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: AppConstants.spacingSm),
            const Text(AppConstants.appName),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: () => themeProvider.toggleBrightness(brightness),
          ),
          const SizedBox(width: AppConstants.spacingSm),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeroBanner(isDark: isDark),
                const SizedBox(height: AppConstants.spacingXl),
                const SectionHeader(
                  title: 'Core Services',
                  subtitle:
                      'Responsive rounded cards with consistent icons and status badges.',
                ),
                const SizedBox(height: AppConstants.spacingMd),
                const _ServiceGrid(),
                const SizedBox(height: AppConstants.spacingXl),
                const SectionHeader(
                  title: 'Design Foundations',
                  subtitle:
                      'Color palette, typography hierarchy, inputs, and actions.',
                ),
                const SizedBox(height: AppConstants.spacingMd),
                const _FoundationsSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isCompact = context.isCompact;

    return Container(
      padding: EdgeInsets.all(
        isCompact ? AppConstants.spacingLg : AppConstants.spacingXl,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF152D47), Color(0xFF0E2034)]
              : const [AppColors.navy, AppColors.navyLight],
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        border: isDark
            ? Border.all(color: AppColors.darkBorder)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppConstants.radiusPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 14,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Text(
                  'Design System v${AppConstants.appVersion}',
                  style: textTheme.labelMedium?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Text(
            AppConstants.appTagline,
            style: (isCompact ? textTheme.headlineSmall : textTheme.displaySmall)
                ?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              'A clean, accessible navy-and-white visual language built for trustworthy public-service workflows across mobile, tablet, and web.',
              style: textTheme.bodyLarge?.copyWith(
                color: Colors.white.withValues(alpha: 0.86),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingLg),
          Wrap(
            spacing: AppConstants.spacingSm,
            runSpacing: AppConstants.spacingSm,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.navy,
                ),
                onPressed: () {},
                icon: const Icon(Icons.folder_open_rounded, size: 18),
                label: const Text('Browse Records'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
                onPressed: () {},
                icon: const Icon(Icons.upload_file_outlined, size: 18),
                label: const Text('Upload Document'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ServiceGrid extends StatelessWidget {
  const _ServiceGrid();

  static const _items = [
    (
      icon: Icons.description_outlined,
      title: 'Document Vault',
      description: 'Organize official certificates, PDFs, and forms in one place.',
      tone: AppTone.primary,
      badge: 'Verified',
      badgeTone: AppTone.success,
      badgeIcon: Icons.check_circle_outline_rounded,
    ),
    (
      icon: Icons.badge_outlined,
      title: 'Identity Records',
      description: 'Keep citizen IDs and supporting proofs neatly categorized.',
      tone: AppTone.info,
      badge: 'Active',
      badgeTone: AppTone.info,
      badgeIcon: Icons.info_outline_rounded,
    ),
    (
      icon: Icons.fact_check_outlined,
      title: 'Pending Reviews',
      description: 'Track submissions awaiting validation or renewal reminders.',
      tone: AppTone.warning,
      badge: 'Pending',
      badgeTone: AppTone.warning,
      badgeIcon: Icons.schedule_rounded,
    ),
    (
      icon: Icons.lock_outline_rounded,
      title: 'Offline Archive',
      description: 'Access saved documents reliably without an internet connection.',
      tone: AppTone.secondary,
      badge: 'Offline',
      badgeTone: AppTone.secondary,
      badgeIcon: Icons.cloud_off_outlined,
    ),
    (
      icon: Icons.history_edu_outlined,
      title: 'Activity Ledger',
      description: 'Review clear timestamps for every upload, edit, and export.',
      tone: AppTone.success,
      badge: 'Ready',
      badgeTone: AppTone.success,
      badgeIcon: Icons.verified_outlined,
    ),
    (
      icon: Icons.report_gmailerrorred_outlined,
      title: 'Action Required',
      description: 'Surface expiring files or missing metadata needing attention.',
      tone: AppTone.error,
      badge: 'Attention',
      badgeTone: AppTone.error,
      badgeIcon: Icons.error_outline_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = AppBreakpoints.gridColumns(constraints.maxWidth);
        final rows = <Widget>[];

        for (var i = 0; i < _items.length; i += columns) {
          final slice = _items.sublist(
            i,
            (i + columns).clamp(0, _items.length),
          );
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var col = 0; col < columns; col++) ...[
                    if (col > 0) const SizedBox(width: AppConstants.spacingMd),
                    Expanded(
                      child: col < slice.length
                          ? ServiceCard(
                              icon: slice[col].icon,
                              title: slice[col].title,
                              description: slice[col].description,
                              tone: slice[col].tone,
                              badgeLabel: slice[col].badge,
                              badgeTone: slice[col].badgeTone,
                              badgeIcon: slice[col].badgeIcon,
                              onTap: () {},
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
          if (i + columns < _items.length) {
            rows.add(const SizedBox(height: AppConstants.spacingMd));
          }
        }

        return Column(children: rows);
      },
    );
  }
}

class _FoundationsSection extends StatelessWidget {
  const _FoundationsSection();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumn = constraints.maxWidth >= AppBreakpoints.expandedMin;
        const paletteCard = _PaletteCard();
        const componentsCard = _ComponentsCard();

        if (!twoColumn) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              paletteCard,
              SizedBox(height: AppConstants.spacingMd),
              componentsCard,
            ],
          );
        }

        return const IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: paletteCard),
              SizedBox(width: AppConstants.spacingMd),
              Expanded(child: componentsCard),
            ],
          ),
        );
      },
    );
  }
}

class _PaletteCard extends StatelessWidget {
  const _PaletteCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final swatches = [
      ('Navy Primary', theme.colorScheme.primary),
      ('Civic Slate', theme.colorScheme.secondary),
      ('Seal Gold', theme.colorScheme.tertiary),
      ('Success', isDark ? AppColors.successDark : AppColors.success),
      ('Warning', isDark ? AppColors.warningDark : AppColors.warning),
      ('Error', isDark ? AppColors.errorDark : AppColors.error),
    ];

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Color Palette', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppConstants.spacingXs),
          Text(
            'High-contrast civic tokens with dedicated light and dark values.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Wrap(
            spacing: AppConstants.spacingSm,
            runSpacing: AppConstants.spacingSm,
            children: [
              for (final swatch in swatches)
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingSm),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                    border: Border.all(color: theme.colorScheme.outline),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: swatch.$2,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacingSm),
                      Text(swatch.$1, style: theme.textTheme.labelMedium),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingLg),
          Text('Typography Scale', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppConstants.spacingSm),
          Text('Heading Large — 26px Bold', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppConstants.spacingXs),
          Text('Section Title — 18px SemiBold', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppConstants.spacingXs),
          Text(
            'Body text — 14px Regular with 1.5 line height for comfortable reading.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _ComponentsCard extends StatelessWidget {
  const _ComponentsCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Inputs & Actions', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppConstants.spacingXs),
          Text(
            'Consistent rounded fields, buttons, and semantic status pills.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppConstants.spacingMd),
          const TextField(
            decoration: InputDecoration(
              labelText: 'Search records',
              hintText: 'Reference number or document title',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Wrap(
            spacing: AppConstants.spacingSm,
            runSpacing: AppConstants.spacingSm,
            children: [
              FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.check_rounded, size: 18),
                label: const Text('Primary Action'),
              ),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text('Secondary'),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingLg),
          Text('Status Badges', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppConstants.spacingSm),
          const Wrap(
            spacing: AppConstants.spacingSm,
            runSpacing: AppConstants.spacingSm,
            children: [
              StatusBadge(
                label: 'Verified',
                tone: AppTone.success,
                icon: Icons.check_circle_outline_rounded,
              ),
              StatusBadge(
                label: 'Pending',
                tone: AppTone.warning,
                icon: Icons.schedule_rounded,
              ),
              StatusBadge(
                label: 'Action Required',
                tone: AppTone.error,
                icon: Icons.error_outline_rounded,
              ),
              StatusBadge(
                label: 'Informational',
                tone: AppTone.info,
                icon: Icons.info_outline_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
