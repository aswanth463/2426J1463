import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/models.dart';

/// Generates clean, government-services styled PDF reports for Filevia
/// document guidance pages and Document Naming Helper results.
class PdfReportService {
  const PdfReportService._();

  static final PdfColor _navy = PdfColor.fromHex('#0F2942');
  static final PdfColor _navyLight = PdfColor.fromHex('#1A3E63');
  static final PdfColor _surfaceTint = PdfColor.fromHex('#F4F6FA');
  static final PdfColor _border = PdfColor.fromHex('#D7E0EB');
  static final PdfColor _textPrimary = PdfColor.fromHex('#102437');
  static final PdfColor _textSecondary = PdfColor.fromHex('#4B6075');
  static final PdfColor _success = PdfColor.fromHex('#146C43');
  static final PdfColor _successBg = PdfColor.fromHex('#E6F4EC');
  static final PdfColor _warning = PdfColor.fromHex('#9A5B00');
  static final PdfColor _warningBg = PdfColor.fromHex('#FDF3E1');
  static final PdfColor _info = PdfColor.fromHex('#175CD3');
  static final PdfColor _infoBg = PdfColor.fromHex('#EAF2FE');

  /// Builds a clean multi-section A4 PDF report for a [DocumentGuidance] page.
  static Future<Uint8List> buildGuidancePdf(DocumentGuidance guidance) async {
    final doc = pw.Document(
      title: '${guidance.title} - Filevia Guidance',
      author: 'Filevia',
      subject: 'Document Guidance Report',
    );
    final generatedOn = _formatDate(DateTime.now());

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        header: (context) => _buildHeader(
          title: guidance.title,
          subtitle: guidance.issuingAuthority,
          badgeText: guidance.isOfficialSourceVerified
              ? 'VERIFIED OFFICIAL SOURCE'
              : 'GENERAL GUIDANCE',
          dateLabel: generatedOn,
        ),
        footer: (context) => _buildFooter(context),
        build: (context) => [
          pw.SizedBox(height: 16),
          // Transparency notice
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: _surfaceTint,
              border: pw.Border.all(color: _border),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Source & Label Guide',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: _navy,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Verified Info marks official portal URLs and issuing authorities. '
                  'Example Only marks illustrative filenames using a placeholder name ("Arjun Kumar"). '
                  'General Guidance marks recommended preparation and formatting steps.',
                  style: pw.TextStyle(fontSize: 8.5, color: _textSecondary),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          _sectionTitle(
            'Document Purpose',
            badge: guidance.isOfficialSourceVerified
                ? 'Verified Info'
                : 'General Guidance',
            badgeColor: guidance.isOfficialSourceVerified ? _success : _info,
            badgeBg: guidance.isOfficialSourceVerified ? _successBg : _infoBg,
          ),
          pw.SizedBox(height: 6),
          _infoBox(guidance.purpose),
          pw.SizedBox(height: 16),
          _sectionTitle('Required Information'),
          pw.SizedBox(height: 6),
          _bulletList(guidance.requiredInformation),
          pw.SizedBox(height: 16),
          _sectionTitle(
            'Preparation Steps',
            badge: 'General Guidance',
            badgeColor: _info,
            badgeBg: _infoBg,
          ),
          pw.SizedBox(height: 6),
          _numberedList(guidance.preparationSteps),
          pw.SizedBox(height: 16),
          _sectionTitle(
            'Naming Examples',
            badge: 'Example Only',
            badgeColor: _warning,
            badgeBg: _warningBg,
          ),
          pw.SizedBox(height: 6),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: _warningBg,
              border: pw.Border.all(color: _border),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < guidance.namingExamples.length; i++) ...[
                  if (i > 0) pw.SizedBox(height: 5),
                  pw.Text(
                    'Example ${i + 1}: ${guidance.namingExamples[i]}',
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      fontWeight: pw.FontWeight.bold,
                      color: _textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          _sectionTitle(
            'Accepted Formats',
            badge: 'General Guidance',
            badgeColor: _info,
            badgeBg: _infoBg,
          ),
          pw.SizedBox(height: 6),
          _infoBox(
            '${guidance.acceptedFormats.join('  |  ')}\n\n${guidance.formatNote}',
          ),
          pw.SizedBox(height: 16),
          _sectionTitle(
            'Official Application Links',
            badge: guidance.isOfficialSourceVerified
                ? 'Verified Info'
                : 'Not Listed',
            badgeColor:
                guidance.isOfficialSourceVerified ? _success : _textSecondary,
            badgeBg:
                guidance.isOfficialSourceVerified ? _successBg : _surfaceTint,
          ),
          pw.SizedBox(height: 6),
          if (guidance.officialLinks.isNotEmpty)
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: _border, width: 0.7),
              headerStyle: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
                fontSize: 9.5,
              ),
              headerDecoration: pw.BoxDecoration(color: _navy),
              cellStyle: pw.TextStyle(fontSize: 9, color: _textPrimary),
              cellPadding: const pw.EdgeInsets.all(8),
              headers: const ['Portal Name', 'Official URL', 'Status'],
              data: [
                for (final link in guidance.officialLinks)
                  [
                    link.label,
                    link.url,
                    link.isPrimary ? 'Official Portal' : 'Verified',
                  ],
              ],
            )
          else
            _infoBox(
              'Issued directly by ${guidance.issuingAuthority}. '
              'Filevia does not list unverified third-party links for this record.',
            ),
        ],
      ),
    );

    return doc.save();
  }

  /// Builds a clean single/multi-page A4 PDF report for Document Naming Helper
  /// results, including inputs, recommended filename, folder path, and all
  /// formatting alternatives.
  static Future<Uint8List> buildNamingReportPdf({
    required DocumentNamingRequest request,
    required GeneratedFileName primaryResult,
    required List<GeneratedFileName> alternatives,
  }) async {
    final doc = pw.Document(
      title: 'Filevia Naming Report - ${primaryResult.fileName}',
      author: 'Filevia',
      subject: 'Document Naming Helper Report',
    );
    final generatedOn = _formatDate(DateTime.now());

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        header: (context) => _buildHeader(
          title: 'Document Naming Report',
          subtitle: 'Generated by Filevia Document Naming Helper',
          badgeText: primaryResult.isLengthSafe ? 'LENGTH SAFE' : 'LONG NAME',
          dateLabel: generatedOn,
        ),
        footer: (context) => _buildFooter(context),
        build: (context) => [
          pw.SizedBox(height: 18),
          _sectionTitle('Recommended Filename'),
          pw.SizedBox(height: 6),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: _surfaceTint,
              border: pw.Border.all(color: _navy, width: 1.2),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  primaryResult.fileName,
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: _navy,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  'Suggested Folder: ${primaryResult.folderPath}',
                  style: pw.TextStyle(fontSize: 9.5, color: _textSecondary),
                ),
                pw.Text(
                  'Full Path: ${primaryResult.fullPath}',
                  style: pw.TextStyle(fontSize: 9.5, color: _textSecondary),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Style: ${primaryResult.style.label}  |  Length: ${primaryResult.characterCount} characters',
                  style: pw.TextStyle(fontSize: 9, color: _textSecondary),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),
          _sectionTitle('Document Input Details'),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: _border, width: 0.7),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 9.5,
            ),
            headerDecoration: pw.BoxDecoration(color: _navy),
            cellStyle: pw.TextStyle(fontSize: 9.5, color: _textPrimary),
            cellPadding: const pw.EdgeInsets.all(8),
            headers: const ['Field', 'Value'],
            data: [
              ['Document Name', _orDash(request.documentName)],
              ['Person Name', _orDash(request.personName)],
              ['Document Type', _orDash(request.documentType)],
              ['Issue Year', _orDash(request.issueYear)],
              ['Purpose', _orDash(request.purpose)],
              ['Naming Convention', request.style.label],
              ['File Extension', '.${request.fileExtension.extension}'],
            ],
          ),
          pw.SizedBox(height: 18),
          _sectionTitle('All Format Alternatives'),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: _border, width: 0.7),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 9.5,
            ),
            headerDecoration: pw.BoxDecoration(color: _navyLight),
            cellStyle: pw.TextStyle(fontSize: 9, color: _textPrimary),
            cellPadding: const pw.EdgeInsets.all(8),
            headers: const ['Style', 'Generated Filename', 'Chars'],
            data: [
              for (final alt in alternatives)
                [
                  alt.style.label,
                  alt.fileName,
                  '${alt.characterCount}',
                ],
            ],
          ),
          if (primaryResult.warningMessage != null) ...[
            pw.SizedBox(height: 14),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: _warningBg,
                border: pw.Border.all(color: _border),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Text(
                'Note: ${primaryResult.warningMessage}',
                style: pw.TextStyle(fontSize: 9, color: _warning),
              ),
            ),
          ],
          pw.SizedBox(height: 18),
          _sectionTitle(
            'Best Practices',
            badge: 'General Guidance',
            badgeColor: _info,
            badgeBg: _infoBg,
          ),
          pw.SizedBox(height: 6),
          _bulletList(const [
            'Keep filenames under 80 characters for reliable portal uploads across devices.',
            'Avoid special characters such as < > : " / \\ | ? * in filenames.',
            'Store documents inside year-based folders (e.g. Filevia/Identity/2026/) for quick lookup.',
            'Use clear, consistent naming before uploading sensitive records to official portals.',
          ]),
        ],
      ),
    );

    return doc.save();
  }

  /// Sanitizes a title into a safe `.pdf` filename for sharing/saving.
  static String safePdfFileName(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll(RegExp(r'[^a-zA-Z0-9\s_-]+'), '')
        .replaceAll(RegExp(r'[\s-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_');
    final base = cleaned.isEmpty ? 'Filevia_Report' : cleaned;
    return base.toLowerCase().endsWith('.pdf') ? base : '$base.pdf';
  }

  static pw.Widget _buildHeader({
    required String title,
    required String subtitle,
    required String badgeText,
    required String dateLabel,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: _navy,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'FILEVIA  |  DOCUMENT SERVICES REPORT',
                  style: pw.TextStyle(
                    fontSize: 7.5,
                    letterSpacing: 0.8,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  title,
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  subtitle,
                  style: const pw.TextStyle(
                    fontSize: 9.5,
                    color: PdfColors.white,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(width: 12),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: pw.BoxDecoration(
                  color: _navyLight,
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Text(
                  badgeText,
                  style: pw.TextStyle(
                    fontSize: 7.5,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                dateLabel,
                style: const pw.TextStyle(
                  fontSize: 8,
                  color: PdfColors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _border, width: 0.7)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Generated offline by Filevia. Verify official rules on .gov.in portals.',
            style: pw.TextStyle(fontSize: 7.5, color: _textSecondary),
          ),
          pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: pw.TextStyle(fontSize: 7.5, color: _textSecondary),
          ),
        ],
      ),
    );
  }

  static pw.Widget _sectionTitle(
    String title, {
    String? badge,
    PdfColor? badgeColor,
    PdfColor? badgeBg,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            color: _navy,
          ),
        ),
        if (badge != null)
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: pw.BoxDecoration(
              color: badgeBg ?? _surfaceTint,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Text(
              badge,
              style: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
                color: badgeColor ?? _navy,
              ),
            ),
          ),
      ],
    );
  }

  static pw.Widget _infoBox(String text) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: _surfaceTint,
        border: pw.Border.all(color: _border),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 9.5, color: _textPrimary, lineSpacing: 2),
      ),
    );
  }

  static pw.Widget _bulletList(List<String> items) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (final item in items)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 4),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  margin: const pw.EdgeInsets.only(top: 4, right: 8),
                  width: 4.5,
                  height: 4.5,
                  decoration: pw.BoxDecoration(
                    color: _navy,
                    shape: pw.BoxShape.circle,
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(
                    item,
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      color: _textPrimary,
                      lineSpacing: 1.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static pw.Widget _numberedList(List<String> items) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 5),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  width: 16,
                  height: 16,
                  margin: const pw.EdgeInsets.only(right: 8, top: 1),
                  alignment: pw.Alignment.center,
                  decoration: pw.BoxDecoration(
                    color: _navy,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Text(
                    '${i + 1}',
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(
                    items[i],
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      color: _textPrimary,
                      lineSpacing: 1.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _orDash(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? '-' : trimmed;
  }

  static String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
