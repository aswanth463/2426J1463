import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../constants/constants.dart';
import '../services/services.dart';

/// In-app PDF preview screen supporting print/save and share actions across
/// Android and Web via the `printing` package.
class PdfPreviewScreen extends StatelessWidget {
  const PdfPreviewScreen({
    super.key,
    required this.title,
    required this.fileName,
    required this.buildPdf,
  });

  final String title;
  final String fileName;
  final Future<Uint8List> Function() buildPdf;

  Future<void> _sharePdf(BuildContext context) async {
    try {
      final bytes = await buildPdf();
      await Printing.sharePdf(
        bytes: bytes,
        filename: PdfReportService.safePdfFileName(fileName),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Could not share PDF: $error')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final safeName = PdfReportService.safePdfFileName(fileName);

    return Scaffold(
      appBar: AppBar(
        title: Text(title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Share PDF',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _sharePdf(context),
          ),
          const SizedBox(width: AppConstants.spacingXs),
        ],
      ),
      body: PdfPreview(
        pdfFileName: safeName,
        build: (_) => buildPdf(),
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        allowPrinting: true,
        allowSharing: true,
        loadingWidget: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}
