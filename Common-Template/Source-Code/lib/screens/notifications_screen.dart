import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';
import 'checklist_detail_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.notificationProvider,
  });

  final NotificationProvider notificationProvider;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  ReminderKind? _kindFilter;

  NotificationProvider get _provider => widget.notificationProvider;

  AppLocalizations get _l10n =>
      AppLocalizations(_provider.settingsProvider.settings.language);

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _requestPermission() async {
    final granted = await _provider.requestPermission();
    if (granted) {
      await _provider.requestExactAlarms();
    }
    _showMessage(
      _l10n.text(granted ? 'notif_permission_toast' : 'notif_permission_denied_toast'),
    );
  }

  Future<void> _sendTest() async {
    await _provider.sendTestNotification();
    _showMessage(_l10n.text('notif_test_toast'));
  }

  Future<void> _showReminderDialog({DocumentReminder? existing}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ReminderFormDialog(
        existing: existing,
        provider: _provider,
      ),
    );
    if (saved == true && mounted) {
      _showMessage(
        _l10n.text(existing == null ? 'notif_saved_toast' : 'notif_updated_toast'),
      );
    }
  }

  Future<void> _confirmDelete(DocumentReminder reminder) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_l10n.text('notif_delete_reminder')),
        content: Text(reminder.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(_l10n.text('btn_cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(_l10n.text('btn_clear')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _provider.deleteReminder(reminder.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_l10n.text('notif_deleted_toast')),
          action: SnackBarAction(
            label: _l10n.text('btn_undo'),
            onPressed: () {
              _provider.addReminder(
                title: reminder.title,
                notes: reminder.notes,
                dueAt: reminder.dueAt,
                kind: reminder.kind,
              );
            },
          ),
        ),
      );
  }

  IconData _iconFor(ReminderKind kind) => switch (kind) {
        ReminderKind.document => Icons.description_outlined,
        ReminderKind.renewal => Icons.autorenew_rounded,
        ReminderKind.task => Icons.task_alt_rounded,
      };

  AppTone _toneFor(ReminderKind kind) => switch (kind) {
        ReminderKind.document => AppTone.info,
        ReminderKind.renewal => AppTone.warning,
        ReminderKind.task => AppTone.success,
      };

  String _kindLabel(ReminderKind kind) => _l10n.text(switch (kind) {
        ReminderKind.document => 'notif_kind_document',
        ReminderKind.renewal => 'notif_kind_renewal',
        ReminderKind.task => 'notif_kind_task',
      });

  String _formatDue(DateTime dueAt) {
    final material = MaterialLocalizations.of(context);
    return '${material.formatShortDate(dueAt)} · ${material.formatTimeOfDay(TimeOfDay.fromDateTime(dueAt))}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final settings = _provider.settingsProvider.settings;
    final l10n = AppLocalizations(settings.language);

    return ListenableBuilder(
      listenable: Listenable.merge([
        _provider,
        _provider.settingsProvider,
        _provider.checklistProvider,
      ]),
      builder: (context, _) {
        final granted = _provider.permissionGranted;
        final enabled = settings.notificationsEnabled;
        final checklists = _provider.incompleteChecklists;
        final allReminders = _provider.reminders;
        final visibleReminders = _kindFilter == null
            ? allReminders
            : allReminders.where((r) => r.kind == _kindFilter).toList();

        final statusKey = !enabled
            ? 'notif_status_disabled'
            : granted
                ? 'notif_status_granted'
                : 'notif_status_denied';
        final statusTone = !enabled || !granted ? AppTone.warning : AppTone.success;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              l10n.text('title_notifications'),
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                tooltip: l10n.text('notif_test_action'),
                icon: const Icon(Icons.notifications_active_outlined),
                onPressed: _sendTest,
              ),
              IconButton(
                tooltip: l10n.text('btn_reset'),
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () => _provider.refreshPermission(),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showReminderDialog(),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.text('notif_add_reminder')),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                0,
                AppConstants.spacingLg,
                0,
                100,
              ),
              child: ResponsiveContainer(
                maxWidth: 960,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppConstants.spacingLg),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? const [Color(0xFF152D47), Color(0xFF0E2034)]
                              : const [AppColors.navy, AppColors.navyLight],
                        ),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusXl),
                        border: isDark
                            ? Border.all(color: AppColors.darkBorder)
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusMd,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.notifications_none_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: AppConstants.spacingMd),
                              Expanded(
                                child: Text(
                                  l10n.text('title_notifications'),
                                  style: textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingMd),
                          Wrap(
                            spacing: AppConstants.spacingSm,
                            runSpacing: AppConstants.spacingSm,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: granted && enabled
                                      ? AppColors.successContainer
                                      : AppColors.warningContainer,
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusPill,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      granted && enabled
                                          ? Icons.check_circle_outline
                                          : Icons.info_outline,
                                      size: 14,
                                      color: granted && enabled
                                          ? AppColors.success
                                          : AppColors.warning,
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        l10n.text(statusKey),
                                        style: textTheme.labelMedium?.copyWith(
                                          color: granted && enabled
                                              ? AppColors.success
                                              : AppColors.warning,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusPill,
                                  ),
                                ),
                                child: Text(
                                  l10n
                                      .text('notif_scheduled_count')
                                      .replaceAll(
                                        '{count}',
                                        '${_provider.scheduledCount}',
                                      ),
                                  style: textTheme.labelMedium?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          Text(
                            l10n.text(
                              _provider.exactAlarmsAllowed
                                  ? 'notif_status_exact_allowed'
                                  : 'notif_status_exact_inexact',
                            ),
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                          ),
                          if (!granted || !_provider.exactAlarmsAllowed) ...[
                            const SizedBox(height: AppConstants.spacingMd),
                            Wrap(
                              spacing: AppConstants.spacingSm,
                              runSpacing: AppConstants.spacingSm,
                              children: [
                                if (!granted)
                                  FilledButton.icon(
                                    onPressed: _requestPermission,
                                    icon: const Icon(Icons.notifications_active_rounded, size: 18),
                                    label: Text(l10n.text('notif_enable_action')),
                                  ),
                                if (granted && !_provider.exactAlarmsAllowed)
                                  FilledButton.icon(
                                    onPressed: _provider.requestExactAlarms,
                                    icon: const Icon(Icons.alarm_on_rounded, size: 18),
                                    label: Text(l10n.text('notif_exact_action')),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    SurfaceCard(
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: IconTile(
                          icon: Icons.notifications_none_rounded,
                          tone: statusTone,
                          size: 40,
                          iconSize: AppConstants.iconSm,
                        ),
                        title: Text(l10n.text('notif_master_toggle')),
                        subtitle: Text(l10n.text('notif_master_sub')),
                        value: enabled,
                        onChanged: _provider.setNotificationsEnabled,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    SectionHeader(
                      title: l10n.text('notif_checklists_section'),
                      subtitle: l10n.text('notif_checklists_sub'),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    SurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            secondary: IconTile(
                              icon: Icons.checklist_rounded,
                              tone: AppTone.primary,
                              size: 40,
                              iconSize: AppConstants.iconSm,
                            ),
                            title: Text(l10n.text('notif_checklist_toggle')),
                            value: settings.checklistRemindersEnabled,
                            onChanged: _provider.settingsProvider.setChecklistReminders,
                          ),
                          if (checklists.isEmpty) ...[
                            const Divider(height: 1),
                            const SizedBox(height: AppConstants.spacingMd),
                            Text(
                              l10n.text('notif_checklist_empty'),
                              style: textTheme.bodyMedium,
                            ),
                          ] else ...[
                            const Divider(height: 1),
                            for (final checklist in checklists) ...[
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const IconTile(
                                  icon: Icons.assignment_outlined,
                                  tone: AppTone.secondary,
                                  size: 40,
                                  iconSize: AppConstants.iconSm,
                                ),
                                title: Text(
                                  checklist.title,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  '${l10n.text('notif_checklist_items').replaceAll('{count}', '${checklist.totalCount - checklist.completedCount}')} · ${l10n.text('notif_due_tomorrow')}',
                                ),
                                trailing: IconButton(
                                  tooltip: l10n.text('notif_checklist_reminder_test'),
                                  icon: const Icon(Icons.notifications_outlined),
                                  onPressed: () =>
                                      _provider.sendTestNotification(checklist),
                                ),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => ChecklistDetailScreen(
                                        checklistId: checklist.id,
                                        checklistProvider:
                                            _provider.checklistProvider,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    SectionHeader(
                      title: l10n.text('notif_reminders_section'),
                      subtitle: l10n.text('notif_reminders_sub'),
                      trailing: TextButton(
                        onPressed: () => _showReminderDialog(),
                        child: Text(l10n.text('btn_add')),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    Wrap(
                      spacing: AppConstants.spacingSm,
                      children: [
                        FilterChip(
                          label: Text(l10n.text('notif_filter_all')),
                          selected: _kindFilter == null,
                          onSelected: (_) => setState(() => _kindFilter = null),
                        ),
                        for (final kind in ReminderKind.values)
                          FilterChip(
                            label: Text(_kindLabel(kind)),
                            selected: _kindFilter == kind,
                            onSelected: (_) =>
                                setState(() => _kindFilter = kind),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingMd),
                    if (visibleReminders.isEmpty)
                      SurfaceCard(
                        child: EmptyStateView(
                          icon: Icons.alarm_add_rounded,
                          title: l10n.text('notif_no_reminders'),
                          message: l10n.text('notif_no_reminders_sub'),
                          action: FilledButton.icon(
                            onPressed: () => _showReminderDialog(),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n.text('notif_add_reminder')),
                          ),
                        ),
                      )
                    else
                      for (final reminder in visibleReminders)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppConstants.spacingSm,
                          ),
                          child: SurfaceCard(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppConstants.spacingSm,
                                vertical: AppConstants.spacingXs,
                              ),
                              leading: IconTile(
                                icon: _iconFor(reminder.kind),
                                tone: _toneFor(reminder.kind),
                                size: 44,
                                iconSize: AppConstants.iconSm,
                              ),
                              title: Text(
                                reminder.title,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 2),
                                  Text(
                                    '${_kindLabel(reminder.kind)} · ${l10n.text('notif_due_label')} ${_formatDue(reminder.dueAt)}',
                                  ),
                                  if (reminder.notes.trim().isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      reminder.notes.trim(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    children: [
                                      if (!reminder.isEnabled)
                                        StatusBadge(
                                          label: l10n.text('notif_disabled_label'),
                                          tone: AppTone.info,
                                        ),
                                      if (reminder.isOverdue)
                                        StatusBadge(
                                          label: l10n.text('notif_overdue'),
                                          tone: AppTone.error,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              isThreeLine: true,
                              trailing: Wrap(
                                spacing: 0,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Switch(
                                    value: reminder.isEnabled,
                                    onChanged: (value) => _provider
                                        .setReminderEnabled(reminder.id, value),
                                  ),
                                  IconButton(
                                    tooltip: l10n.text('notif_edit_reminder'),
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => _showReminderDialog(
                                      existing: reminder,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: l10n.text('notif_delete_reminder'),
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () =>
                                        _confirmDelete(reminder),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ReminderFormDialog extends StatefulWidget {
  const _ReminderFormDialog({
    required this.existing,
    required this.provider,
  });

  final DocumentReminder? existing;
  final NotificationProvider provider;

  @override
  State<_ReminderFormDialog> createState() => _ReminderFormDialogState();
}

class _ReminderFormDialogState extends State<_ReminderFormDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late ReminderKind _kind;
  late DateTime _dueAt;
  String? _error;

  AppLocalizations get _l10n =>
      AppLocalizations(widget.provider.settingsProvider.settings.language);

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _kind = existing?.kind ?? ReminderKind.document;
    final now = DateTime.now();
    _dueAt = existing?.dueAt.isAfter(now) == true
        ? existing!.dueAt
        : DateTime(now.year, now.month, now.day + 1, 9, 0);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueAt.isAfter(DateTime.now())
          ? _dueAt
          : DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dueAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _dueAt.hour,
        _dueAt.minute,
      );
      _error = null;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueAt),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dueAt = DateTime(
        _dueAt.year,
        _dueAt.month,
        _dueAt.day,
        picked.hour,
        picked.minute,
      );
      _error = null;
    });
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty || title.length > 80) {
      setState(() => _error = _l10n.text('notif_error_title'));
      return;
    }
    if (!_dueAt.isAfter(DateTime.now())) {
      setState(() => _error = _l10n.text('notif_error_date'));
      return;
    }

    final existing = widget.existing;
    final saved = existing == null
        ? await widget.provider.addReminder(
            title: title,
            notes: _notesController.text,
            dueAt: _dueAt,
            kind: _kind,
          ) !=
            null
        : await widget.provider.updateReminder(
            existing.id,
            title: title,
            notes: _notesController.text,
            dueAt: _dueAt,
            kind: _kind,
          );
    if (saved && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final material = MaterialLocalizations.of(context);
    final l10n = _l10n;

    return AlertDialog(
      title: Text(
        l10n.text(
          widget.existing == null ? 'notif_add_reminder' : 'notif_edit_reminder',
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppConstants.spacingXs,
              children: [
                for (final preset in [
                  (label: 'notif_preset_passport', kind: ReminderKind.renewal),
                  (label: 'notif_preset_licence', kind: ReminderKind.renewal),
                  (label: 'notif_preset_kyc', kind: ReminderKind.document),
                ])
                  ActionChip(
                    label: Text(l10n.text(preset.label)),
                    onPressed: () {
                      setState(() {
                        _titleController.text = l10n.text(preset.label);
                        _kind = preset.kind;
                        _error = null;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMd),
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              maxLength: 80,
              decoration: InputDecoration(
                labelText: l10n.text('notif_field_title'),
                hintText: l10n.text('notif_hint_title'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppConstants.spacingSm),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l10n.text('notif_field_notes'),
                hintText: l10n.text('notif_hint_notes'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: AppConstants.spacingMd),
            Text(l10n.text('notif_field_kind'), style: textTheme.titleSmall),
            const SizedBox(height: AppConstants.spacingXs),
            Wrap(
              spacing: AppConstants.spacingXs,
              children: [
                for (final kind in ReminderKind.values)
                  ChoiceChip(
                    label: Text(l10n.text(switch (kind) {
                      ReminderKind.document => 'notif_kind_document',
                      ReminderKind.renewal => 'notif_kind_renewal',
                      ReminderKind.task => 'notif_kind_task',
                    })),
                    selected: _kind == kind,
                    onSelected: (_) => setState(() => _kind = kind),
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMd),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(material.formatShortDate(_dueAt)),
                  ),
                ),
                const SizedBox(width: AppConstants.spacingSm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.access_time_rounded, size: 18),
                    label: Text(
                      material.formatTimeOfDay(TimeOfDay.fromDateTime(_dueAt)),
                    ),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: AppConstants.spacingSm),
              Text(
                _error!,
                style: textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.text('btn_cancel')),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.text('btn_save')),
        ),
      ],
    );
  }
}
