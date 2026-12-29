import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/constants.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import 'pdf_preview_screen.dart';

/// Filevia's flagship Document Naming Helper allowing users to generate clean,
/// organized, filesystem-safe filenames with live preview and clipboard copy.
class DocumentNamingHelperScreen extends StatefulWidget {
  const DocumentNamingHelperScreen({
    super.key,
    this.initialRequest,
    this.historyProvider,
  });

  final DocumentNamingRequest? initialRequest;
  final HistoryProvider? historyProvider;

  @override
  State<DocumentNamingHelperScreen> createState() =>
      _DocumentNamingHelperScreenState();
}

class _DocumentNamingHelperScreenState
    extends State<DocumentNamingHelperScreen> {
  late final TextEditingController _docNameController;
  late final TextEditingController _personNameController;
  late final TextEditingController _yearController;
  late final TextEditingController _purposeController;

  late String _selectedType;
  late NamingStyle _selectedStyle;
  late FileExtensionOption _selectedExtension;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialRequest;
    _docNameController = TextEditingController(text: initial?.documentName ?? '');
    _personNameController =
        TextEditingController(text: initial?.personName ?? '');
    _yearController = TextEditingController(
      text: (initial != null && initial.issueYear.isNotEmpty)
          ? initial.issueYear
          : DateTime.now().year.toString(),
    );
    _purposeController = TextEditingController(text: initial?.purpose ?? '');
    _selectedType = (initial != null &&
            DocumentNamingService.documentTypeOptions
                .contains(initial.documentType))
        ? initial.documentType
        : 'ID Proof';
    _selectedStyle = initial?.style ?? NamingStyle.organized;
    _selectedExtension = initial?.fileExtension ?? FileExtensionOption.pdf;
  }

  @override
  void dispose() {
    _docNameController.dispose();
    _personNameController.dispose();
    _yearController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  DocumentNamingRequest get _currentRequest => DocumentNamingRequest(
        documentName: _docNameController.text,
        personName: _personNameController.text,
        documentType: _selectedType,
        issueYear: _yearController.text,
        purpose: _purposeController.text,
        style: _selectedStyle,
        fileExtension: _selectedExtension,
      );

  Future<void> _copyText(
    String value,
    String message, {
    String? recordFileName,
    String styleLabel = '',
  }) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (recordFileName != null) {
      await widget.historyProvider?.recordGeneratedFilename(
        fileName: recordFileName,
        styleLabel: styleLabel,
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _clearForm() {
    setState(() {
      _docNameController.clear();
      _personNameController.clear();
      _yearController.clear();
      _purposeController.clear();
      _selectedType = 'ID Proof';
      _selectedStyle = NamingStyle.organized;
      _selectedExtension = FileExtensionOption.pdf;
    });
  }

  void _fillSample() {
    setState(() {
      _docNameController.text = 'Aadhaar';
      _personNameController.text = 'Arjun Kumar';
      _selectedType = 'ID Proof';
      _yearController.text = '2026';
      _purposeController.text = 'KYC';
    });
  }

  @override
  Widget build(BuildContext context) {
    final request = _currentRequest;
    final preview = DocumentNamingService.generate(request);
    final alternatives = DocumentNamingService.generateAllStyles(request);
    final yearError = DocumentNamingService.validateYear(_yearController.text);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Document Naming Helper',
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Fill example',
            icon: const Icon(Icons.auto_fix_high_outlined),
            onPressed: _fillSample,
          ),
          IconButton(
            tooltip: 'Clear form',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _clearForm,
          ),
          const SizedBox(width: AppConstants.spacingXs),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingLg),
          child: ResponsiveContainer(
            maxWidth: 1000,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _LivePreviewCard(
                  result: preview,
                  onCopyFileName: () => _copyText(
                    preview.fileName,
                    'Copied filename: ${preview.fileName}',
                    recordFileName: preview.fileName,
                    styleLabel: preview.style.label,
                  ),
                  onCopyFullPath: () => _copyText(
                    preview.fullPath,
                    'Copied path: ${preview.fullPath}',
                    recordFileName: preview.fileName,
                    styleLabel: preview.style.label,
                  ),
                  onExportPdf: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PdfPreviewScreen(
                          title: 'Naming Report PDF',
                          fileName: '${preview.fileName}_Report.pdf',
                          buildPdf: () => PdfReportService.buildNamingReportPdf(
                            request: request,
                            primaryResult: preview,
                            alternatives: alternatives,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppConstants.spacingLg),
                const SectionHeader(
                  title: 'Document Details',
                  subtitle:
                      'Fill in the fields below to generate a consistent filename.',
                ),
                const SizedBox(height: AppConstants.spacingSm),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _docNameController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Document Name',
                          hintText: 'e.g. Aadhaar, Passport, 10th Marksheet',
                          prefixIcon: const Icon(Icons.description_outlined),
                          suffixIcon: _docNameController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear document name',
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _docNameController.clear();
                                    setState(() {});
                                  },
                                ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      Wrap(
                        spacing: AppConstants.spacingXs,
                        runSpacing: AppConstants.spacingXs,
                        children: [
                          for (final preset
                              in DocumentNamingService.documentNamePresets)
                            ActionChip(
                              label: Text(preset),
                              onPressed: () {
                                _docNameController.text = preset;
                                setState(() {});
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final wide =
                              constraints.maxWidth >= AppBreakpoints.mediumMin;
                          final personField = TextField(
                            controller: _personNameController,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Person Name',
                              hintText: 'e.g. Arjun Kumar',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                          );
                          final yearField = TextField(
                            controller: _yearController,
                            onChanged: (_) => setState(() {}),
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            decoration: InputDecoration(
                              labelText: 'Issue Year',
                              hintText: 'e.g. 2026',
                              counterText: '',
                              errorText: yearError,
                              prefixIcon:
                                  const Icon(Icons.calendar_today_outlined),
                            ),
                          );

                          if (!wide) {
                            return Column(
                              children: [
                                personField,
                                const SizedBox(height: AppConstants.spacingMd),
                                yearField,
                              ],
                            );
                          }

                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 2, child: personField),
                              const SizedBox(width: AppConstants.spacingMd),
                              Expanded(child: yearField),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      Text(
                        'Document Type',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      Wrap(
                        spacing: AppConstants.spacingSm,
                        runSpacing: AppConstants.spacingSm,
                        children: [
                          for (final type
                              in DocumentNamingService.documentTypeOptions)
                            ChoiceChip(
                              label: Text(type),
                              selected: _selectedType == type,
                              onSelected: (_) =>
                                  setState(() => _selectedType = type),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      TextField(
                        controller: _purposeController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Purpose',
                          hintText: 'e.g. KYC, Scholarship, Visa, Bank Loan',
                          prefixIcon: const Icon(Icons.flag_outlined),
                          suffixIcon: _purposeController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear purpose',
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _purposeController.clear();
                                    setState(() {});
                                  },
                                ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      Wrap(
                        spacing: AppConstants.spacingXs,
                        runSpacing: AppConstants.spacingXs,
                        children: [
                          for (final preset
                              in DocumentNamingService.purposePresets)
                            ActionChip(
                              label: Text(preset),
                              onPressed: () {
                                _purposeController.text = preset;
                                setState(() {});
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                const SectionHeader(
                  title: 'Format & Extension',
                  subtitle: 'Pick a naming convention and file extension.',
                ),
                const SizedBox(height: AppConstants.spacingSm),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Naming Convention',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      Wrap(
                        spacing: AppConstants.spacingSm,
                        runSpacing: AppConstants.spacingSm,
                        children: [
                          for (final style in NamingStyle.values)
                            ChoiceChip(
                              label: Text(style.label),
                              selected: _selectedStyle == style,
                              onSelected: (_) =>
                                  setState(() => _selectedStyle = style),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingXs),
                      Text(
                        _selectedStyle.description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      Text(
                        'File Extension',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      Wrap(
                        spacing: AppConstants.spacingSm,
                        runSpacing: AppConstants.spacingSm,
                        children: [
                          for (final ext in FileExtensionOption.values)
                            ChoiceChip(
                              label: Text('.${ext.extension}'),
                              selected: _selectedExtension == ext,
                              onSelected: (_) =>
                                  setState(() => _selectedExtension = ext),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                const SectionHeader(
                  title: 'All Format Previews',
                  subtitle:
                      'Compare and copy alternative clean styles instantly.',
                ),
                const SizedBox(height: AppConstants.spacingSm),
                SurfaceCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < alternatives.length; i++) ...[
                        if (i > 0) const Divider(),
                        ListTile(
                          title: Text(
                            alternatives[i].fileName,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                ),
                          ),
                          subtitle: Text(
                            '${alternatives[i].style.label}  •  ${alternatives[i].characterCount} chars',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          trailing: IconButton(
                            tooltip: 'Copy ${alternatives[i].style.label}',
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            onPressed: () => _copyText(
                              alternatives[i].fileName,
                              'Copied ${alternatives[i].style.label} filename',
                            ),
                          ),
                          onTap: () => setState(
                            () => _selectedStyle = alternatives[i].style,
                          ),
                        ),
                      ],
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

class _LivePreviewCard extends StatelessWidget {
  const _LivePreviewCard({
    required this.result,
    required this.onCopyFileName,
    required this.onCopyFullPath,
    required this.onExportPdf,
  });

  final GeneratedFileName result;
  final VoidCallback onCopyFileName;
  final VoidCallback onCopyFullPath;
  final VoidCallback onExportPdf;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF152D47), Color(0xFF0E2034)]
              : const [AppColors.navy, AppColors.navyLight],
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppConstants.spacingSm,
            runSpacing: AppConstants.spacingXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Generated Filename Preview',
                style: textTheme.titleSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: result.isLengthSafe
                      ? AppColors.successContainer.withValues(alpha: 0.2)
                      : AppColors.warningContainer.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: Text(
                  '${result.characterCount} chars • ${result.isLengthSafe ? 'Safe' : 'Long'}',
                  style: textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            ),
            child: SelectableText(
              result.fileName,
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          Row(
            children: [
              Icon(
                Icons.folder_outlined,
                size: 16,
                color: Colors.white.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Suggested folder: ${result.folderPath}',
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (result.warningMessage != null) ...[
            const SizedBox(height: AppConstants.spacingXs),
            Text(
              result.warningMessage!,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.warningContainer,
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spacingMd),
          Wrap(
            spacing: AppConstants.spacingSm,
            runSpacing: AppConstants.spacingSm,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.navy,
                ),
                onPressed: onCopyFileName,
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copy Filename'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                ),
                onPressed: onCopyFullPath,
                icon: const Icon(Icons.folder_copy_outlined, size: 18),
                label: const Text('Copy Full Path'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                ),
                onPressed: onExportPdf,
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text('Export PDF'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
