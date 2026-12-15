import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:printing/printing.dart';
import 'package:path/path.dart' as path;
import 'package:openpdf_tools/widgets/in_app_file_picker.dart';
import 'package:openpdf_tools/utils/platform_helper.dart';
import 'package:openpdf_tools/utils/platform_file_handler.dart';
import 'package:openpdf_tools/utils/output_path_helper.dart';
import 'package:openpdf_tools/utils/uri_to_file.dart';
import 'package:openpdf_tools/utils/web_file_saver.dart';
import 'package:openpdf_tools/config/premium_theme.dart';
import 'package:openpdf_tools/services/format_conversion_service.dart';
import 'pdf_viewer_screen.dart';

class ConvertToPdfScreen extends StatefulWidget {
  const ConvertToPdfScreen({super.key});
  @override
  State<ConvertToPdfScreen> createState() => _ConvertToPdfScreenState();
}

class _ConvertToPdfScreenState extends State<ConvertToPdfScreen> {
  bool _isProcessing = false;
  String? _selectedFormat;
  File? _selectedFile;
  Map<String, String> _getSupportedFormats() {
    return {
      'Word to PDF': 'docx,doc',
      'PowerPoint to PDF': 'pptx,ppt',
      'Excel to PDF': 'xlsx,xls',
      'Images to PDF': 'jpg,jpeg,png,webp,heic,gif,bmp',
      'HTML to PDF': 'html,htm',
      'Markdown to PDF': 'md,markdown',
      'CSV to PDF': 'csv',
      'JSON/XML/Log to PDF': 'json,xml,log',
      'SVG to PDF': 'svg',
      'TIFF to PDF': 'tiff,tif',
      'Text to PDF': 'txt',
      'RTF to PDF': 'rtf',
      'EPUB to PDF': 'epub',
      'ODT to PDF': 'odt',
      'ODP to PDF': 'odp',
      'ODS to PDF': 'ods',
      'ODG to PDF': 'odg',
    };
  }

  Future<void> pickFile(String format) async {
    try {
      if (PlatformHelper.isAndroid) {
        final hasPermission =
            await PlatformFileHandler.requestStoragePermission();
        if (!hasPermission && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Storage permission denied. Attempting to proceed...',
              ),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
      final supportedFormats = _getSupportedFormats();
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: supportedFormats[format]!.split(','),
        withData: kIsWeb,
      );
      if (result != null && result.files.isNotEmpty) {
        if (kIsWeb) {
          final fileBytes = result.files.first.bytes;
          final fileName = result.files.first.name;
          if (fileBytes != null) {
            setState(() {
              _selectedFormat = format;
              _selectedFile = null;
            });
            await _convertToPdfFromBytes(fileBytes, fileName);
          }
        } else {
          final pickedPath = result.files.first.path;
          if (pickedPath == null || pickedPath.isEmpty) return;
          final realPath = await resolveToRealPath(pickedPath);
          if (!mounted) return;
          setState(() {
            _selectedFormat = format;
            _selectedFile = File(realPath);
          });
          await _convertToPdf();
        }
      }
    } catch (e) {
      if (!mounted) return;
      final choice = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('File picker failed'),
          content: Text('File picker failed: $e\n\nChoose an option:'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('inapp'),
              child: const Text('Use in-app picker'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('enter'),
              child: const Text('Enter path'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop('cancel'),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );
      if (choice == 'inapp') {
        final supportedFormats = _getSupportedFormats();
        if (!mounted) return;
        final selected = await showInAppFilePicker(
          context,
          initialDirectory: Directory.current.path,
          allowedExtensions: supportedFormats[format]!.split(','),
        );
        if (selected != null) {
          setState(() {
            _selectedFormat = format;
            _selectedFile = File(selected);
          });
          await _convertToPdf();
        }
      } else if (choice == 'enter') {
        _showPathDialog(format);
      }
    }
  }

  void _showPathDialog(String format) async {
    final controller = TextEditingController();
    final submit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter file path'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: '/path/to/file'),
          keyboardType: TextInputType.text,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    if (submit == true) {
      final path = controller.text.trim();
      if (path.isEmpty) return;
      final file = File(path);
      if (await file.exists()) {
        setState(() {
          _selectedFormat = format;
          _selectedFile = file;
        });
        await _convertToPdf();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('File not found')));
        }
      }
    }
  }

  Future<void> _convertToPdfFromBytes(
    Uint8List fileBytes,
    String fileName,
  ) async {
    setState(() => _isProcessing = true);
    try {
      final pdfBytes = await FormatConversionService.convertToPdf(
        bytes: fileBytes,
        fileName: fileName,
      );
      final pdfFileName =
          '${fileName.replaceAll(RegExp(r'\.[^.]*$'), '')}.pdf';

      if (kIsWeb) {
        await WebFileSaver.saveFile(
          bytes: pdfBytes,
          fileName: pdfFileName,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('PDF downloaded: $pdfFileName'),
              action: SnackBarAction(
                label: 'View',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PdfViewerScreen(
                        externalBytes: pdfBytes,
                        externalFileName: pdfFileName,
                      ),
                    ),
                  );
                },
              ),
            ),
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PdfViewerScreen(
                externalBytes: pdfBytes,
                externalFileName: pdfFileName,
              ),
            ),
          );
        }
      } else {
        await Printing.sharePdf(
          bytes: pdfBytes,
          filename: pdfFileName,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PDF created successfully')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _convertToPdf() async {
    if (_selectedFile == null || _selectedFormat == null) return;
    setState(() => _isProcessing = true);
    try {
      final fileName = path.basename(_selectedFile!.path);
      final fileBytes = await _selectedFile!.readAsBytes();
      final pdfBytes = await FormatConversionService.convertToPdf(
        bytes: fileBytes,
        fileName: fileName,
      );
      final outputPath = await OutputPathHelper.createWorkingOutputPath(
        fileName: OutputPathHelper.outputFileName(
          sourcePath: _selectedFile!.path,
          suffix: 'converted',
          extension: 'pdf',
        ),
        category: OutputCategory.exports,
      );
      await File(outputPath).writeAsBytes(pdfBytes);
      if (await File(outputPath).exists()) {
        await _showSuccessDialog(outputPath);
      } else {
        throw Exception('PDF conversion failed to create output file');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _showSuccessDialog(String filePath) async {
    final savedFile = await OutputPathHelper.exportGeneratedFile(
      sourcePath: filePath,
      fileName: path.basename(filePath),
      category: OutputCategory.exports,
    );
    final fileSize = await File(savedFile.workingPath).length();
    final sizeInMB = (fileSize / (1024 * 1024)).toStringAsFixed(2);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${savedFile.fileName} ($sizeInMB MB) saved to ${savedFile.displayPath}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PdfViewerScreen(externalFile: File(savedFile.workingPath)),
      ),
    );
  }


  IconData _getIconForFormat(String format) {
    if (format.contains('Word')) return Icons.description;
    if (format.contains('PowerPoint')) return Icons.slideshow;
    if (format.contains('Excel')) return Icons.table_chart;
    if (format.contains('Image')) return Icons.image;
    if (format.contains('SVG')) return Icons.graphic_eq;
    if (format.contains('TIFF')) return Icons.photo;
    if (format.contains('Text')) return Icons.text_fields;
    if (format.contains('RTF')) return Icons.article;
    if (format.contains('EPUB')) return Icons.menu_book;
    if (format.contains('OD')) return Icons.file_present;
    return Icons.insert_drive_file;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Scaffold(
      backgroundColor: PremiumColors.bg(isDark),
      appBar: Navigator.canPop(context)
          ? AppBar(title: const Text('Convert to PDF'))
          : null,
      body: SafeArea(
        child: _isProcessing
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      color: PremiumColors.brandRed,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Converting file to PDF...',
                      style: PremiumTypography.bodyMedium.copyWith(
                        color: PremiumColors.textSecondary(isDark),
                      ),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: PremiumSpacing.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Convert to PDF',
                          style: PremiumTypography.headlineLarge.copyWith(
                            color: PremiumColors.textPrimary(isDark),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Choose a source format to convert locally into a PDF document.',
                          style: PremiumTypography.bodyMedium.copyWith(
                            color: PremiumColors.textSecondary(isDark),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _buildFormatList(isDark, width),
                        const SizedBox(height: 20),
                        _buildTip(isDark),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildFormatList(bool isDark, double width) {
    final supportedFormats = _getSupportedFormats();
    final entries = supportedFormats.entries.toList();
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final cols = width < 400
        ? 2
        : width < 640
        ? 3
        : width < 960
        ? 4
        : 5;
    final cardHeight = (128 * textScale.clamp(1.0, 1.35)).toDouble();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisExtent: cardHeight,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: entries.length,
      itemBuilder: (_, index) =>
          _formatCard(entries[index].key, entries[index].value, isDark),
    );
  }

  Widget _buildTip(bool isDark) {
    final dividerColor = PremiumColors.divider(isDark);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        color: PremiumColors.surface(isDark),
        border: Border.all(color: dividerColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 16,
            color: PremiumColors.semanticSuccess(isDark),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'All supported formats convert locally on your device without uploading files.',
              style: PremiumTypography.bodySmall.copyWith(
                color: PremiumColors.textSecondary(isDark),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _formatCard(String formatName, String extensions, bool isDark) {
    final dividerColor = PremiumColors.divider(isDark);
    final displayExts = extensions
        .split(',')
        .take(2)
        .map((e) => e.trim().toUpperCase())
        .join(', ');

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
      child: InkWell(
        onTap: () => pickFile(formatName),
        borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(PremiumSpacing.radiusLg),
            color: PremiumColors.surface(isDark),
            border: Border.all(color: dividerColor),
            boxShadow: PremiumShadows.subtleCard(isDark),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: PremiumColors.surfaceSecondary(isDark),
                  borderRadius: BorderRadius.circular(PremiumSpacing.radiusSm),
                ),
                child: Icon(
                  _getIconForFormat(formatName),
                  size: 19,
                  color: PremiumColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                formatName,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: PremiumColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                displayExts,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontFeatures: PremiumTypography.tabular,
                  color: PremiumColors.textTertiary(isDark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
